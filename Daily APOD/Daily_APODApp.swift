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
    @State private var menuBarViewModel = ApodViewModel()
    @AppStorage("api_key") private var apiKey: String = "DEMO_KEY"
    @AppStorage("use_hd") private var useHD: Bool = true
    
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
        }
        .modelContainer(sharedModelContainer)
        
        MenuBarExtra("Daily APOD", systemImage: "moon.stars.fill") {
            MenuBarApodView(viewModel: $menuBarViewModel, useHD: $useHD)
                .task {
                    await menuBarViewModel.fetchTodaysApod(apiKey: apiKey)
                }
        }
        .menuBarExtraStyle(.window)
    }
}
