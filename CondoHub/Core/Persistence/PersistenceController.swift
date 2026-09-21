//
//  PersistenceController.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftData
import Foundation

class PersistenceController {
    static let shared = PersistenceController()
    
    let container: ModelContainer
    
    init(inMemory: Bool = false) {
        let schema = Schema([
            User.self,
            Apartment.self,
            HouseholdMember.self,
            Pet.self,
            Vehicle.self,
            Visitor.self,
            Delivery.self,
            MaintenanceRequest.self,
            Payment.self,
            Reservation.self,
            Announcement.self,
            Document.self,
            AppNotification.self,
            CommunityPost.self,
            Message.self
        ])
        
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        
        do {
            container = try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }
    
    func saveContext() {
        let context = container.mainContext
        
        do {
            try context.save()
        } catch {
            print("Failed to save context: \(error)")
        }
    }
}
