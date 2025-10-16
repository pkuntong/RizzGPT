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

    func subscribeToRealtimeUpdates() async {
        // TODO: Realtime subscriptions disabled - API changed in Supabase 2.34.0
        // Will be re-implemented with new realtime API
        // For now, app uses manual refresh instead of live updates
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

    // MARK: - Individual Subscriptions
    // TODO: All subscription methods disabled - API changed in Supabase 2.34.0

    /*
    private func subscribeToConversations(userId: UUID) async {
        do {
            let channel = await client.channel("conversations:\(userId.uuidString)")

            let changes = await channel.postgresChange(
                InsertAction.self,
                schema: "public",
                table: "conversations",
                filter: "user_id=eq.\(userId.uuidString)"
            )

            await channel.subscribe()

            for await change in changes {
                switch change {
                case .insert(let action):
                    await handleConversationInsert(action.record)
                case .update(let action):
                    await handleConversationUpdate(action.record)
                case .delete(let action):
                    await handleConversationDelete(action.oldRecord)
                }
            }
        } catch {
            print("Failed to subscribe to conversations: \(error)")
        }
    }

    private func subscribeToConversationStarters(userId: UUID) async {
        do {
            let channel = await client.channel("conversation_starters:\(userId.uuidString)")

            let changes = await channel.postgresChange(
                InsertAction.self,
                schema: "public",
                table: "conversation_starters",
                filter: "user_id=eq.\(userId.uuidString)"
            )

            await channel.subscribe()

            for await change in changes {
                switch change {
                case .insert(let action):
                    await handleStarterInsert(action.record)
                case .update(let action):
                    await handleStarterUpdate(action.record)
                case .delete(let action):
                    await handleStarterDelete(action.oldRecord)
                }
            }
        } catch {
            print("Failed to subscribe to conversation starters: \(error)")
        }
    }

    private func subscribeToResponses(userId: UUID) async {
        do {
            let channel = await client.channel("chat_responses:\(userId.uuidString)")

            let changes = await channel.postgresChange(
                InsertAction.self,
                schema: "public",
                table: "chat_responses",
                filter: "user_id=eq.\(userId.uuidString)"
            )

            await channel.subscribe()

            for await change in changes {
                switch change {
                case .insert(let action):
                    await handleResponseInsert(action.record)
                case .update(let action):
                    await handleResponseUpdate(action.record)
                case .delete(let action):
                    await handleResponseDelete(action.oldRecord)
                }
            }
        } catch {
            print("Failed to subscribe to chat responses: \(error)")
        }
    }

    private func subscribeToDatingStrategy(userId: UUID) async {
        do {
            let channel = await client.channel("dating_strategies:\(userId.uuidString)")

            let changes = await channel.postgresChange(
                InsertAction.self,
                schema: "public",
                table: "dating_strategies",
                filter: "user_id=eq.\(userId.uuidString)"
            )

            await channel.subscribe()

            for await change in changes {
                switch change {
                case .insert(let action):
                    await handleStrategyInsert(action.record)
                case .update(let action):
                    await handleStrategyUpdate(action.record)
                case .delete:
                    await handleStrategyDelete()
                }
            }
        } catch {
            print("Failed to subscribe to dating strategy: \(error)")
        }
    }

    // MARK: - Change Handlers

    private func handleConversationInsert(_ record: [String: AnyJSON]) async {
        // Refresh conversations list
        try? await databaseService.fetchConversations()
    }

    private func handleConversationUpdate(_ record: [String: AnyJSON]) async {
        // Refresh conversations list
        try? await databaseService.fetchConversations()
    }

    private func handleConversationDelete(_ record: [String: AnyJSON]) async {
        guard let idString = record["id"]?.stringValue,
              let id = UUID(uuidString: idString) else { return }

        databaseService.conversations.removeAll { $0.id == id }
    }

    private func handleStarterInsert(_ record: [String: AnyJSON]) async {
        // Refresh starters list
        try? await databaseService.fetchConversationStarters()
    }

    private func handleStarterUpdate(_ record: [String: AnyJSON]) async {
        // Refresh starters list
        try? await databaseService.fetchConversationStarters()
    }

    private func handleStarterDelete(_ record: [String: AnyJSON]) async {
        guard let idString = record["id"]?.stringValue,
              let id = UUID(uuidString: idString) else { return }

        databaseService.conversationStarters.removeAll { $0.id == id }
    }

    private func handleResponseInsert(_ record: [String: AnyJSON]) async {
        // Refresh responses list
        try? await databaseService.fetchChatResponses()
    }

    private func handleResponseUpdate(_ record: [String: AnyJSON]) async {
        // Refresh responses list
        try? await databaseService.fetchChatResponses()
    }

    private func handleResponseDelete(_ record: [String: AnyJSON]) async {
        guard let idString = record["id"]?.stringValue,
              let id = UUID(uuidString: idString) else { return }

        databaseService.chatResponses.removeAll { $0.id == id }
    }

    private func handleStrategyInsert(_ record: [String: AnyJSON]) async {
        // Refresh strategy
        try? await databaseService.fetchDatingStrategy()
    }

    private func handleStrategyUpdate(_ record: [String: AnyJSON]) async {
        // Refresh strategy
        try? await databaseService.fetchDatingStrategy()
    }

    private func handleStrategyDelete() async {
        databaseService.datingStrategy = nil
    }
    */
}
