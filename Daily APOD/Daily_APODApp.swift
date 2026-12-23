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
    @State private var appState: AppState
    
    init() {
        // The default cache is too small to keep most APOD images.
        URLCache.shared = URLCache(memoryCapacity: 50_000_000, diskCapacity: 200_000_000)
        
        let appState = AppState()
        _appState = State(initialValue: appState)
        
        // Load at launch, even when the main window is closed.
        Task {
            await appState.viewModel.refreshTodaysApodIfNeeded()
        }
    }
    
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
                    await appState.viewModel.refreshTodaysApodIfNeeded()
                }
        }
        .menuBarExtraStyle(.window)
    }
}
