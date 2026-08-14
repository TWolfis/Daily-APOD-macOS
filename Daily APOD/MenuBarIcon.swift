//
//  MenuBarIcon.swift
//  Daily APOD
//
//  Created by Thomas Wolfis on 14/08/2026.
//

import SwiftUI

struct RocketIcon: View {
    var body: some View {
        Image(systemName: "sparkles")
            .symbolRenderingMode(.hierarchical)
    }
}

// Alternative: If you want to use SF Symbols 5.0+ rocket icon
struct RocketIconAlternative: View {
    var body: some View {
        // macOS 14+ has paperplane.fill which looks like a rocket
        Image(systemName: "paperplane.fill")
            .symbolRenderingMode(.hierarchical)
    }
}
