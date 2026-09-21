//
//  Message.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftData

@Model
final class Message {
    var id: UUID
    var text: String
    var isFromUser: Bool
    var timestamp: Date
    var imageUrl: String?
    var documentUrl: String?
    
    init(id: UUID = UUID(), text: String, isFromUser: Bool, timestamp: Date = Date(), imageUrl: String? = nil, documentUrl: String? = nil) {
        self.id = id
        self.text = text
        self.isFromUser = isFromUser
        self.timestamp = timestamp
        self.imageUrl = imageUrl
        self.documentUrl = documentUrl
    }
}
