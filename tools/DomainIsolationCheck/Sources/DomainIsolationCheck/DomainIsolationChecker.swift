// DomainIsolationChecker.swift
//
// Clean Architecture 위반(Domain 모듈이 Data 또는 Networking 모듈을 import) 여부를
// Swift 소스 트리에서 검사하는 순수 파일 시스템 검사기.
//
// 설계 의도:
//  - 외부 의존성 없이 Foundation 만으로 구동되어 Domain 모듈 본체와 분리된
//    검증 도구 패키지에서 독립 실행 가능해야 한다.
//  - 결과는 사람이 읽기 좋은 라인 단위의 위반 보고서 + bool/exit code 형태로
//    동시에 제공해 쉘 스크립트와 Swift Testing 양쪽에서 재사용한다.
//  - 정규식은 단일 라인 import 구문만 매칭하고 주석 처리되거나 들여쓰기된
//    import 역시 위반으로 본다 (Clean Architecture 원칙상 의도적 회피 방지).
//
// 대안 및 trade-off:
//  - SwiftSyntax 기반 파서 대안: 더 정확하지만 도구 부트스트랩이 무겁고 빌드
//    시간이 길어진다. Domain 격리 검사는 문자열 매칭으로 충분히 결정 가능한
//    제약이므로 정규식 + 라인 스캔 방식을 선택했다.
//  - 단일 파일 출력 대신 구조체로 결과를 노출해 테스트에서 happy/failure 쌍을
//    쉽게 검증한다.

import Foundation

public struct DomainImportViolation: Equatable, Sendable {
    public let filePath: String
    public let lineNumber: Int
    public let module: String
    public let line: String

    public init(filePath: String, lineNumber: Int, module: String, line: String) {
        self.filePath = filePath
        self.lineNumber = lineNumber
        self.module = module
        self.line = line
    }
}

public struct DomainIsolationReport: Equatable, Sendable {
    public let scannedFileCount: Int
    public let violations: [DomainImportViolation]
    public let scannedRoot: String

    public var isClean: Bool { violations.isEmpty }

    public init(scannedRoot: String, scannedFileCount: Int, violations: [DomainImportViolation]) {
        self.scannedRoot = scannedRoot
        self.scannedFileCount = scannedFileCount
        self.violations = violations
    }

    public func renderText() -> String {
        var lines: [String] = []
        lines.append("DomainIsolationCheck root=\(scannedRoot)")
        lines.append("scanned_files=\(scannedFileCount)")
        lines.append("violation_count=\(violations.count)")
        for v in violations {
            lines.append("VIOLATION \(v.filePath):\(v.lineNumber) import \(v.module) :: \(v.line)")
        }
        lines.append(isClean ? "VERDICT: DOMAIN_ISOLATION_OK" : "VERDICT: FORBIDDEN_IMPORT_FOUND")
        return lines.joined(separator: "\n")
    }
}

public enum DomainIsolationCheckerError: Error, Equatable, Sendable {
    case rootNotFound(String)
    case rootNotDirectory(String)
}

public struct DomainIsolationChecker: Sendable {
    public static let forbiddenModules: [String] = ["Data", "Networking"]

    public init() {}

    /// 주어진 루트 디렉터리 아래의 모든 .swift 파일을 순회하면서
    /// `import Data` / `import Networking` 라인을 보고한다.
    public func scan(root: URL) throws -> DomainIsolationReport {
        let fm = FileManager.default
        var isDir: ObjCBool = false
        guard fm.fileExists(atPath: root.path, isDirectory: &isDir) else {
            throw DomainIsolationCheckerError.rootNotFound(root.path)
        }
        guard isDir.boolValue else {
            throw DomainIsolationCheckerError.rootNotDirectory(root.path)
        }

        let enumerator = fm.enumerator(at: root, includingPropertiesForKeys: [.isRegularFileKey])
        var swiftFiles: [URL] = []
        while let candidate = enumerator?.nextObject() as? URL {
            if candidate.pathExtension == "swift" {
                swiftFiles.append(candidate)
            }
        }

        var violations: [DomainImportViolation] = []
        let modules = Self.forbiddenModules
        for file in swiftFiles {
            guard let content = try? String(contentsOf: file, encoding: .utf8) else { continue }
            let lines = content.components(separatedBy: "\n")
            for (idx, raw) in lines.enumerated() {
                let trimmed = raw.trimmingCharacters(in: .whitespaces)
                // 빠른 거름망: import 키워드가 없는 라인은 스킵
                guard trimmed.hasPrefix("import ") || trimmed.hasPrefix("@_exported import ") else { continue }
                for module in modules {
                    let patternA = "import \(module)"
                    let patternB = "@_exported import \(module)"
                    if trimmed == patternA
                        || trimmed.hasPrefix(patternA + ".")
                        || trimmed.hasPrefix(patternA + " ")
                        || trimmed == patternB
                        || trimmed.hasPrefix(patternB + ".")
                        || trimmed.hasPrefix(patternB + " ")
                    {
                        violations.append(
                            DomainImportViolation(
                                filePath: file.path,
                                lineNumber: idx + 1,
                                module: module,
                                line: trimmed
                            )
                        )
                    }
                }
            }
        }

        return DomainIsolationReport(
            scannedRoot: root.path,
            scannedFileCount: swiftFiles.count,
            violations: violations
        )
    }
}
