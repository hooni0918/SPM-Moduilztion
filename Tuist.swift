import ProjectDescription

// Tuist 4 프로젝트 설정.
// SPM의 Package.swift들을 대체해 동일한 모듈 그래프를 Tuist로 생성한다.
let tuist = Tuist(
    project: .tuist(
        compatibleXcodeVersions: .all,
        generationOptions: .options(
            // SwiftUI Preview / 빌드 안정성을 위해 mainThreadChecker 등 기본값 유지
            enforceExplicitDependencies: true
        )
    )
)
