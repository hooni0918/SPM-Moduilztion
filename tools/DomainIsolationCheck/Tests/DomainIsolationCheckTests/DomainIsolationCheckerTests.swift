// DomainIsolationCheckerTests.swift
//
// Swift Testing 기반 happy + failure 쌍 테스트.
// happy: 클린 Domain 소스 트리에서 위반이 0건임을 검증.
// failure: Data / Networking import 가 포함된 fixture 에서 위반이
//          정확히 검출되고 verdict 가 FORBIDDEN_IMPORT_FOUND 로 변하는지 검증.

import Foundation
import Testing
@testable import DomainIsolationCheck

private func fixtureRoot(_ name: String) -> URL {
    // Bundle.module 은 resources: [.copy("Fixtures")] 로 복사된 디렉터리를 가리킨다.
    let base = Bundle.module.resourceURL!.appendingPathComponent("Fixtures", isDirectory: true)
    return base.appendingPathComponent(name, isDirectory: true)
}

@Suite("DomainIsolationChecker")
struct DomainIsolationCheckerTests {

    // MARK: - Happy paths

    @Test("clean fixture 에서는 위반이 0건이고 verdict 가 OK 이다")
    func cleanFixtureReportsNoViolations() throws {
        let checker = DomainIsolationChecker()
        let report = try checker.scan(root: fixtureRoot("clean"))
        #expect(report.violations.isEmpty)
        #expect(report.isClean)
        #expect(report.scannedFileCount >= 2)
        #expect(report.renderText().contains("VERDICT: DOMAIN_ISOLATION_OK"))
    }

    @Test("clean fixture 에서 식별자에 Networking/Data 단어가 들어가도 오탐하지 않는다")
    func cleanFixtureDoesNotFalsePositiveOnIdentifiers() throws {
        let checker = DomainIsolationChecker()
        let report = try checker.scan(root: fixtureRoot("clean"))
        let forbiddenModulesInLines = report.violations.map(\.module)
        #expect(!forbiddenModulesInLines.contains("Networking"))
        #expect(!forbiddenModulesInLines.contains("Data"))
    }

    // MARK: - Failure paths

    @Test("Data import 위반 fixture 에서 위반 1건과 FORBIDDEN verdict 가 보고된다")
    func violatingDataFixtureIsDetected() throws {
        let checker = DomainIsolationChecker()
        let report = try checker.scan(root: fixtureRoot("violating_data"))
        #expect(!report.isClean)
        #expect(report.violations.contains { $0.module == "Data" })
        #expect(report.renderText().contains("VERDICT: FORBIDDEN_IMPORT_FOUND"))
    }

    @Test("Networking import 위반 fixture 는 들여쓰기된 import 도 검출한다")
    func violatingNetworkingFixtureDetectsIndentedImport() throws {
        let checker = DomainIsolationChecker()
        let report = try checker.scan(root: fixtureRoot("violating_networking"))
        #expect(!report.isClean)
        let networkingViolations = report.violations.filter { $0.module == "Networking" }
        #expect(networkingViolations.count == 1)
        // 들여쓰기된 라인을 잡았는지 트림된 line 본문 확인
        #expect(networkingViolations.first?.line == "import Networking")
    }

    @Test("존재하지 않는 루트는 rootNotFound 에러를 던진다")
    func missingRootThrows() {
        let checker = DomainIsolationChecker()
        let missing = URL(fileURLWithPath: "/tmp/__domain_isolation_check_missing_path__xyz")
        #expect(throws: DomainIsolationCheckerError.self) {
            _ = try checker.scan(root: missing)
        }
    }
}
