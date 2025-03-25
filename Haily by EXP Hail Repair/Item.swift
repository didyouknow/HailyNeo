//
//  Item.swift
//  Haily by EXP Hail Repair
//
//  Created by Garry Moyer on 3/24/25.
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
