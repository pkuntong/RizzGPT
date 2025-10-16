//
//  RizzGPTApp.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/12/25.
//

import SwiftUI

@main
struct RizzGPTApp: App {
    @StateObject private var authService = AuthService.shared
    @StateObject private var databaseService = DatabaseService.shared
    @StateObject private var realtimeService = RealtimeService.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authService)
                .environmentObject(databaseService)
                .environmentObject(realtimeService)
        }
    }
}
