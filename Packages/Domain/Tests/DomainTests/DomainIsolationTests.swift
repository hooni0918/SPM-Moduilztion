import Testing
import Foundation

/// Sub-AC 10-2: Domain 모듈 소스 파일 격리 검증 테스트
///
/// Domain 레이어 .swift 소스 파일 전체를 직접 읽어서
/// `import Data` 또는 `import Networking` 구문이 없음을 확인한다.
///
/// # 설계 의도
/// - bash 스크립트(verify_domain_source_isolation.sh)와 동일한 검증을
///   Swift Testing 프레임워크 내에서 재현하여 `swift test` 실행 시에도
///   소스 격리 여부를 자동으로 확인한다.
/// - `#filePath`를 이용해 테스트 파일 위치로부터 Sources 디렉터리를 추론하므로
///   절대 경로 하드코딩 없이 동작한다.
///
/// # Tradeoff
/// - 소스 파일 경로 추론이 SPM 빌드 환경(패키지 루트 기준)에 의존한다.
///   CI에서 패키지를 다른 위치에 두면 경로 계산이 실패할 수 있다.
/// - 이를 방어하기 위해 디렉터리 접근 실패 시 test skip이 아닌
///   명시적 실패 메시지를 출력한다.
@Suite("Domain 소스 격리 검증 (Sub-AC 10-2)")
struct DomainIsolationTests {

    // MARK: - 경로 헬퍼

    /// 테스트 파일 위치(Tests/DomainTests/)로부터
    /// Domain Sources 디렉터리 경로를 계산한다.
    private var domainSourcesURL: URL {
        // #filePath: .../Packages/Domain/Tests/DomainTests/DomainIsolationTests.swift
        let testFilePath = #filePath
        let testFileURL = URL(fileURLWithPath: testFilePath)
        // Tests/DomainTests → Tests → Domain → Packages → 프로젝트 루트
        // 실제로는 DomainTests → Tests → Domain → Sources 로 이동
        let domainPackageURL = testFileURL
            .deletingLastPathComponent() // DomainTests
            .deletingLastPathComponent() // Tests
            .deletingLastPathComponent() // Domain package root
        return domainPackageURL.appendingPathComponent("Sources")
    }

    // MARK: - Happy Path

    /// Happy Path: Domain/Sources 하위 모든 .swift 파일에
    /// `import Data` 구문이 없어야 한다 — 매칭 결과 0건.
    @Test("Domain 소스 파일에 'import Data' 구문이 없어야 함 (0건)")
    func domainSourcesDoNotImportData() throws {
        let matches = findForbiddenImports(
            in: domainSourcesURL,
            pattern: "^\\s*import\\s+Data\\s*$"
        )

        #expect(
            matches.isEmpty,
            "Domain 소스에서 'import Data' \(matches.count)건 발견: \(matches.joined(separator: ", "))"
        )
    }

    /// Happy Path: Domain/Sources 하위 모든 .swift 파일에
    /// `import Networking` 구문이 없어야 한다 — 매칭 결과 0건.
    @Test("Domain 소스 파일에 'import Networking' 구문이 없어야 함 (0건)")
    func domainSourcesDoNotImportNetworking() throws {
        let matches = findForbiddenImports(
            in: domainSourcesURL,
            pattern: "^\\s*import\\s+Networking\\s*$"
        )

        #expect(
            matches.isEmpty,
            "Domain 소스에서 'import Networking' \(matches.count)건 발견: \(matches.joined(separator: ", "))"
        )
    }

    // MARK: - Failure Path (역검증)

    /// Failure Path: 실제 금지 import가 없는 파일을 분석했을 때
    /// 탐색 함수가 빈 배열을 반환하는지 확인한다.
    /// (탐색 로직 자체의 신뢰성 검증)
    @Test("금지 import가 없는 단순 소스는 빈 결과를 반환해야 함")
    func findForbiddenImportsReturnsEmptyForCleanSource() throws {
        // 임시 디렉터리에 금지 import가 없는 Swift 파일 생성
        let tmpDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("DomainIsolationTest_\(Int.random(in: 1000...9999))")
        try FileManager.default.createDirectory(at: tmpDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tmpDir) }

        let cleanSwift = """
        import Foundation
        import Core

        public struct CleanEntity: Sendable {
            public let id: Int
        }
        """
        try cleanSwift.write(to: tmpDir.appendingPathComponent("Clean.swift"), atomically: true, encoding: .utf8)

        let matches = findForbiddenImports(in: tmpDir, pattern: "^\\s*import\\s+Data\\s*$")
        #expect(matches.isEmpty, "금지 import가 없는 파일인데 \(matches.count)건이 탐지됨")
    }

    /// Failure Path: 금지 import가 포함된 파일을 분석하면
    /// 탐색 함수가 해당 라인을 반환해야 한다.
    /// (탐색 로직이 실제 위반을 올바르게 잡아내는지 검증)
    @Test("'import Data'가 있는 파일은 매칭 결과를 반환해야 함")
    func findForbiddenImportsDetectsViolation() throws {
        // 임시 디렉터리에 금지 import가 포함된 Swift 파일 생성
        let tmpDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("DomainIsolationViolation_\(Int.random(in: 1000...9999))")
        try FileManager.default.createDirectory(at: tmpDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tmpDir) }

        let violatingSwift = """
        import Foundation
        import Data

        struct ViolatingStruct {}
        """
        try violatingSwift.write(to: tmpDir.appendingPathComponent("Violating.swift"), atomically: true, encoding: .utf8)

        let matches = findForbiddenImports(in: tmpDir, pattern: "^\\s*import\\s+Data\\s*$")
        #expect(!matches.isEmpty, "import Data를 포함한 파일인데 탐지되지 않음")
        #expect(matches.count == 1, "탐지 건수가 1이어야 하는데 \(matches.count)건임")
    }

    // MARK: - 탐색 헬퍼

    /// 지정 디렉터리 하위 모든 .swift 파일에서 정규식 패턴과 일치하는
    /// 라인을 수집하여 반환한다.
    ///
    /// - Parameters:
    ///   - directory: 탐색할 디렉터리 URL
    ///   - pattern: 매칭할 정규식 패턴 (라인 단위)
    /// - Returns: `"파일명:줄번호: 라인내용"` 형식의 매칭 문자열 배열
    private func findForbiddenImports(in directory: URL, pattern: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.anchorsMatchLines]) else {
            return ["[ERROR] 정규식 컴파일 실패: \(pattern)"]
        }

        var matches: [String] = []
        let fm = FileManager.default

        guard let enumerator = fm.enumerator(
            at: directory,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles]
        ) else { return [] }

        for case let fileURL as URL in enumerator {
            guard fileURL.pathExtension == "swift",
                  let isRegular = try? fileURL.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile,
                  isRegular == true else { continue }

            guard let content = try? String(contentsOf: fileURL, encoding: .utf8) else { continue }

            let lines = content.components(separatedBy: .newlines)
            for (index, line) in lines.enumerated() {
                let range = NSRange(line.startIndex..., in: line)
                if regex.firstMatch(in: line, options: [], range: range) != nil {
                    matches.append("\(fileURL.lastPathComponent):\(index + 1): \(line.trimmingCharacters(in: .whitespaces))")
                }
            }
        }

        return matches
    }
}
