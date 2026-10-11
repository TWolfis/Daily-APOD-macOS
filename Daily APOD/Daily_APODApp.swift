//
//  Daily_APODApp.swift
//  Daily APOD
//
//  Created by Thomas Wolfis on 14/08/2026.
//

import SwiftUI
import SwiftData

@main
struct Daily_APODApp: App {
    @State private var appState = AppState()
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(appState)
        }
        .modelContainer(sharedModelContainer)
        
        MenuBarExtra("Daily APOD", systemImage: "moon.stars.fill") {
            MenuBarApodView()
                .environment(appState)
                .task {
                    await appState.viewModel.fetchTodaysApod(apiKey: appState.apiKey)
                }
        }
        .menuBarExtraStyle(.window)
    }
}
