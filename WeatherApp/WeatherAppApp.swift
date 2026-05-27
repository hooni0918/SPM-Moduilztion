//
//  WeatherAppApp.swift
//  WeatherApp
//
//  Created by 이지훈 on 5/27/26.
//

import SwiftUI

@main
struct WeatherAppApp: App {
    // Composition Root — 앱 생명주기의 가장 바깥에서 모든 의존성을 생성
    @State private var dependencies = AppDependencies()

    var body: some Scene {
        WindowGroup {
            ContentView(dependencies: dependencies)
        }
    }
}
