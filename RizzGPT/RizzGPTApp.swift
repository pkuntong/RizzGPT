//
//  RizzGPTApp.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/12/25.
//

import SwiftUI

@main
struct RizzGPTApp: App {
    // Use singletons directly for services
    private let authService = AuthService.shared
    private let databaseService = DatabaseService.shared
    private let realtimeService = RealtimeService.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authService)
                .environmentObject(databaseService)
                .environmentObject(realtimeService)
        }
    }
}
