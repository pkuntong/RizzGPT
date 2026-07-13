//
//  RealtimeService.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/13/25.
//

import Foundation
import Supabase
import Combine

@MainActor
class RealtimeService: ObservableObject {
    nonisolated static let shared = RealtimeService()

    private let client = SupabaseConfig.client
    private var authService: AuthService { AuthService.shared }
    private var databaseService: DatabaseService { DatabaseService.shared }

    // Realtime subscriptions
    private var conversationsSubscription: Task<Void, Never>?
    private var startersSubscription: Task<Void, Never>?
    private var responsesSubscription: Task<Void, Never>?
    private var strategySubscription: Task<Void, Never>?

    @Published var isConnected = false
    private var cancellables = Set<AnyCancellable>()

    nonisolated private init() {
        Task { @MainActor in
            setupAuthObserver()
        }
    }

    private func setupAuthObserver() {
        authService.$currentUser
            .sink { [weak self] user in
                Task { @MainActor [weak self] in
                    if user != nil {
                        await self?.subscribeToRealtimeUpdates()
                    } else {
                        await self?.unsubscribeAll()
                    }
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Subscription Management

    /// Realtime subscriptions are currently disabled — the Supabase 2.34.0
    /// realtime API changed and the app refreshes data manually instead.
    /// When re-implementing, subscribe to postgres changes on the
    /// conversations / conversation_starters / chat_responses /
    /// dating_strategies tables filtered by user_id and refresh the matching
    /// DatabaseService collections.
    func subscribeToRealtimeUpdates() async {
        isConnected = false
    }

    func unsubscribeAll() async {
        conversationsSubscription?.cancel()
        startersSubscription?.cancel()
        responsesSubscription?.cancel()
        strategySubscription?.cancel()

        conversationsSubscription = nil
        startersSubscription = nil
        responsesSubscription = nil
        strategySubscription = nil

        isConnected = false
    }

}
