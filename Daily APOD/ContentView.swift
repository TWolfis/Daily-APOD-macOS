//
//  ContentView.swift
//  Daily APOD
//
//  Created by Thomas Wolfis on 14/08/2026.
//

import SwiftUI
import SwiftData
import AppKit

struct ContentView: View {
    @Environment(AppState.self) private var appState
    @State private var selectedDate = Date()
    @State private var showingSettings = false
    @State private var showingDatePicker = false
    @State private var isSettingWallpaper = false
    @State private var wallpaperError: String?
    
    var body: some View {
        NavigationStack {
            VStack {
                if appState.viewModel.isLoading {
                    ProgressView("Loading today's APOD...")
                        .padding()
                } else if let errorMessage = appState.viewModel.errorMessage {
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.largeTitle)
                            .foregroundStyle(.orange)
                        
                        Text(errorMessage)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.secondary)
                        
                        Button("Retry") {
                            Task {
                                await appState.viewModel.fetchTodaysApod(apiKey: appState.apiKey)
                            }
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding()
                } else if let apodResponse = appState.viewModel.apodResponse {
                    ApodView(apodResponse: apodResponse)
                } else {
                    VStack(spacing: 16) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 60))
                            .foregroundStyle(.blue)
                        
                        Text("Welcome to Daily APOD")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("Discover NASA's Astronomy Picture of the Day")
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                        
                        Button("Load Today's APOD") {
                            Task {
                                await appState.viewModel.fetchTodaysApod(apiKey: appState.apiKey)
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .padding(.top)
                    }
                    .padding()
                }
            }
            .navigationTitle("Daily APOD")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingDatePicker = true
                    } label: {
                        Label("Select Date", systemImage: "calendar")
                    }
                }
                
                ToolbarItem(placement: .automatic) {
                    Button {
                        showingSettings = true
                    } label: {
                        Label("Settings", systemImage: "gear")
                    }
                }
                
                ToolbarItem(placement: .automatic){
                    Button {
                        Task {
                            await setDesktopWallpaper()
                        }
                    } label: {
                        if isSettingWallpaper {
                            ProgressView()
                                .controlSize(.small)
                        } else {
                            Label("Set Wallpaper", systemImage: "photo")
                        }
                    }
                    .disabled(appState.viewModel.apodResponse == nil || isSettingWallpaper)
                }
            }
            
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .popover(isPresented: $showingDatePicker) {
                DatePickerPopover(
                    selectedDate: $selectedDate,
                    onDateSelected: { date in
                        Task {
                            await appState.viewModel.fetchApod(for: date, apiKey: appState.apiKey)
                        }
                        showingDatePicker = false
                    },
                    onRandom: {
                        let date = randomDate()
                        Task {
                            await appState.viewModel.fetchApod(for: date, apiKey: appState.apiKey)
                        }
                        showingDatePicker = false
                    },
                    onToday: {
                        selectedDate = Date()
                        Task {
                            await appState.viewModel.fetchTodaysApod(apiKey: appState.apiKey)
                        }
                        showingDatePicker = false
                    }
                )
            }
            .task {
                await appState.viewModel.fetchTodaysApod(apiKey: appState.apiKey)
            }
            .alert("Wallpaper Error", isPresented: .constant(wallpaperError != nil)) {
                Button("OK") {
                    wallpaperError = nil
                }
            } message: {
                if let error = wallpaperError {
                    Text(error)
                }
            }
        }
    }
   
    // Generate a Random date
    private func randomDate() -> Date {
        let calendar = Calendar.current
        let min = calendar.date(from: DateComponents(year: 1995, month: 1, day: 1))!
        let max = Date()
        let randomDate = Date.init(timeInterval: .random(in: 0..<max.timeIntervalSince(min)), since: min)
        return randomDate
    }
    
    // MARK: - Wallpaper Functions
    private func setDesktopWallpaper() async {
        guard let apodResponse = appState.viewModel.apodResponse else {
            wallpaperError = "No image loaded"
            return
        }
        
        isSettingWallpaper = true
        defer { isSettingWallpaper = false }
        
        do {
            try await appState.setDesktopWallpaper(apodResponse)
        } catch {
            wallpaperError = error.localizedDescription
        }
    }
}
#Preview {
    ContentView()
        .environment(AppState())
}

