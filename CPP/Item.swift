//
//  Item.swift
//  CPP
//
//  Created by Viktor Mijatović on 8/28/25.
//

import Foundation
import Combine

// iOS 15 compatible Item model
@MainActor
final class Item: ObservableObject, Identifiable {
    let id = UUID()
    @Published var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
