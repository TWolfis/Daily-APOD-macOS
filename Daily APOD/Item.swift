//
//  Item.swift
//  Daily APOD
//
//  Created by Thomas Wolfis on 14/08/2026.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
