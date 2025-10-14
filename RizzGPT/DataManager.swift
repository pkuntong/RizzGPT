//
//  DataManager.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/12/25.
//

import Foundation
import CoreData

class DataManager {
    static let shared = DataManager()

    private init() {}

    // MARK: - Core Data Stack

    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "RizzGPT")
        container.loadPersistentStores { description, error in
            if let error = error {
                fatalError("Unable to load persistent stores: \(error)")
            }
        }
        return container
    }()

    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }

    func saveContext() {
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nsError = error as NSError
                fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
            }
        }
    }

    // MARK: - User Profile

    func saveUserProfile(name: String, age: Int, bio: String, photos: [Data]) {
        let profile = UserProfileEntity(context: context)
        profile.id = UUID()
        profile.name = name
        profile.age = Int16(age)
        profile.bio = bio
        profile.photos = photos
        profile.createdAt = Date()
        profile.updatedAt = Date()

        saveContext()
    }

    func getUserProfile() -> UserProfileEntity? {
        let request: NSFetchRequest<UserProfileEntity> = UserProfileEntity.fetchRequest()
        request.fetchLimit = 1

        do {
            let results = try context.fetch(request)
            return results.first
        } catch {
            print("Error fetching user profile: \(error)")
            return nil
        }
    }

    func updateUserProfile(profile: UserProfileEntity, name: String?, bio: String?, photos: [Data]?) {
        if let name = name { profile.name = name }
        if let bio = bio { profile.bio = bio }
        if let photos = photos { profile.photos = photos }
        profile.updatedAt = Date()

        saveContext()
    }

    // MARK: - Conversation Starters

    func saveConversationStarter(text: String, explanation: String, category: String, successRate: Double, isFavorite: Bool = false) {
        let starter = ConversationStarterEntity(context: context)
        starter.id = UUID()
        starter.text = text
        starter.explanation = explanation
        starter.category = category
        starter.successRate = successRate
        starter.isFavorite = isFavorite
        starter.createdAt = Date()

        saveContext()
    }

    func getFavoriteConversationStarters() -> [ConversationStarterEntity] {
        let request: NSFetchRequest<ConversationStarterEntity> = ConversationStarterEntity.fetchRequest()
        request.predicate = NSPredicate(format: "isFavorite == %@", NSNumber(value: true))
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]

        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching favorite starters: \(error)")
            return []
        }
    }

    func getAllConversationStarters() -> [ConversationStarterEntity] {
        let request: NSFetchRequest<ConversationStarterEntity> = ConversationStarterEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]

        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching starters: \(error)")
            return []
        }
    }

    func toggleFavorite(starter: ConversationStarterEntity) {
        starter.isFavorite.toggle()
        saveContext()
    }

    func deleteConversationStarter(starter: ConversationStarterEntity) {
        context.delete(starter)
        saveContext()
    }

    // MARK: - Chat Responses

    func saveChatResponse(text: String, tone: String, context: String, successProbability: Double, conversationContext: String) {
        let response = ChatResponseEntity(context: self.context)
        response.id = UUID()
        response.text = text
        response.tone = tone
        response.context = context
        response.successProbability = successProbability
        response.conversationContext = conversationContext
        response.createdAt = Date()
        response.wasUsed = false

        saveContext()
    }

    func getChatResponses() -> [ChatResponseEntity] {
        let request: NSFetchRequest<ChatResponseEntity> = ChatResponseEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        request.fetchLimit = 50

        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching chat responses: \(error)")
            return []
        }
    }

    func markResponseAsUsed(response: ChatResponseEntity) {
        response.wasUsed = true
        response.usedAt = Date()
        saveContext()
    }

    // MARK: - Dating Tips

    func saveDatingTip(title: String, content: String, category: String, isBookmarked: Bool = false) {
        let tip = DatingTipEntity(context: context)
        tip.id = UUID()
        tip.title = title
        tip.content = content
        tip.category = category
        tip.isBookmarked = isBookmarked
        tip.createdAt = Date()

        saveContext()
    }

    func getBookmarkedTips() -> [DatingTipEntity] {
        let request: NSFetchRequest<DatingTipEntity> = DatingTipEntity.fetchRequest()
        request.predicate = NSPredicate(format: "isBookmarked == %@", NSNumber(value: true))
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]

        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching bookmarked tips: \(error)")
            return []
        }
    }

    func getTipsByCategory(category: String) -> [DatingTipEntity] {
        let request: NSFetchRequest<DatingTipEntity> = DatingTipEntity.fetchRequest()
        request.predicate = NSPredicate(format: "category == %@", category)
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]

        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching tips by category: \(error)")
            return []
        }
    }

    func toggleBookmark(tip: DatingTipEntity) {
        tip.isBookmarked.toggle()
        saveContext()
    }

    // MARK: - Success Metrics

    func recordMatch() {
        let metric = SuccessMetricEntity(context: context)
        metric.id = UUID()
        metric.type = "match"
        metric.date = Date()
        metric.value = 1

        saveContext()
    }

    func recordConversationStarted() {
        let metric = SuccessMetricEntity(context: context)
        metric.id = UUID()
        metric.type = "conversation_started"
        metric.date = Date()
        metric.value = 1

        saveContext()
    }

    func recordDateScheduled() {
        let metric = SuccessMetricEntity(context: context)
        metric.id = UUID()
        metric.type = "date_scheduled"
        metric.date = Date()
        metric.value = 1

        saveContext()
    }

    func recordProfileUpdate() {
        let metric = SuccessMetricEntity(context: context)
        metric.id = UUID()
        metric.type = "profile_update"
        metric.date = Date()
        metric.value = 1

        saveContext()
    }

    func getMetrics(type: String, since: Date) -> [SuccessMetricEntity] {
        let request: NSFetchRequest<SuccessMetricEntity> = SuccessMetricEntity.fetchRequest()
        request.predicate = NSPredicate(format: "type == %@ AND date >= %@", type, since as NSDate)
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]

        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching metrics: \(error)")
            return []
        }
    }

    func getAllMetrics(since: Date) -> [SuccessMetricEntity] {
        let request: NSFetchRequest<SuccessMetricEntity> = SuccessMetricEntity.fetchRequest()
        request.predicate = NSPredicate(format: "date >= %@", since as NSDate)
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]

        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching all metrics: \(error)")
            return []
        }
    }

    // MARK: - User Preferences

    func savePreference(key: String, value: String) {
        let request: NSFetchRequest<UserPreferenceEntity> = UserPreferenceEntity.fetchRequest()
        request.predicate = NSPredicate(format: "key == %@", key)

        do {
            let results = try context.fetch(request)
            let preference = results.first ?? UserPreferenceEntity(context: context)

            preference.key = key
            preference.value = value
            preference.updatedAt = Date()

            saveContext()
        } catch {
            print("Error saving preference: \(error)")
        }
    }

    func getPreference(key: String) -> String? {
        let request: NSFetchRequest<UserPreferenceEntity> = UserPreferenceEntity.fetchRequest()
        request.predicate = NSPredicate(format: "key == %@", key)
        request.fetchLimit = 1

        do {
            let results = try context.fetch(request)
            return results.first?.value
        } catch {
            print("Error fetching preference: \(error)")
            return nil
        }
    }

    // MARK: - Cleanup

    func deleteOldData(olderThan days: Int) {
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -days, to: Date())!

        // Delete old chat responses
        let responseRequest: NSFetchRequest<ChatResponseEntity> = ChatResponseEntity.fetchRequest()
        responseRequest.predicate = NSPredicate(format: "createdAt < %@ AND wasUsed == %@", cutoffDate as NSDate, NSNumber(value: false))

        do {
            let oldResponses = try context.fetch(responseRequest)
            oldResponses.forEach { context.delete($0) }
            saveContext()
        } catch {
            print("Error deleting old responses: \(error)")
        }
    }
}

// MARK: - Core Data Entity Extensions

// These would normally be in a .xcdatamodeld file, but for this implementation
// we'll define the entity classes manually

@objc(UserProfileEntity)
class UserProfileEntity: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var name: String
    @NSManaged var age: Int16
    @NSManaged var bio: String
    @NSManaged var photos: [Data]
    @NSManaged var createdAt: Date
    @NSManaged var updatedAt: Date
}

extension UserProfileEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<UserProfileEntity> {
        return NSFetchRequest<UserProfileEntity>(entityName: "UserProfileEntity")
    }
}

@objc(ConversationStarterEntity)
class ConversationStarterEntity: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var text: String
    @NSManaged var explanation: String
    @NSManaged var category: String
    @NSManaged var successRate: Double
    @NSManaged var isFavorite: Bool
    @NSManaged var createdAt: Date
}

extension ConversationStarterEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<ConversationStarterEntity> {
        return NSFetchRequest<ConversationStarterEntity>(entityName: "ConversationStarterEntity")
    }
}

@objc(ChatResponseEntity)
class ChatResponseEntity: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var text: String
    @NSManaged var tone: String
    @NSManaged var context: String
    @NSManaged var successProbability: Double
    @NSManaged var conversationContext: String
    @NSManaged var createdAt: Date
    @NSManaged var wasUsed: Bool
    @NSManaged var usedAt: Date?
}

extension ChatResponseEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<ChatResponseEntity> {
        return NSFetchRequest<ChatResponseEntity>(entityName: "ChatResponseEntity")
    }
}

@objc(DatingTipEntity)
class DatingTipEntity: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var title: String
    @NSManaged var content: String
    @NSManaged var category: String
    @NSManaged var isBookmarked: Bool
    @NSManaged var createdAt: Date
}

extension DatingTipEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<DatingTipEntity> {
        return NSFetchRequest<DatingTipEntity>(entityName: "DatingTipEntity")
    }
}

@objc(SuccessMetricEntity)
class SuccessMetricEntity: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var type: String
    @NSManaged var date: Date
    @NSManaged var value: Double
}

extension SuccessMetricEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<SuccessMetricEntity> {
        return NSFetchRequest<SuccessMetricEntity>(entityName: "SuccessMetricEntity")
    }
}

@objc(UserPreferenceEntity)
class UserPreferenceEntity: NSManagedObject {
    @NSManaged var key: String
    @NSManaged var value: String
    @NSManaged var updatedAt: Date
}

extension UserPreferenceEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<UserPreferenceEntity> {
        return NSFetchRequest<UserPreferenceEntity>(entityName: "UserPreferenceEntity")
    }
}
