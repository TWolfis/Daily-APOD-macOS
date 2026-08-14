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
    @State private var viewModel = ApodViewModel()
    @State private var selectedDate = Date()
    @AppStorage("api_key") private var apiKey: String = "DEMO_KEY"
    @AppStorage("use_hd") private var useHD: Bool = true
    @State private var showingSettings = false
    @State private var showingDatePicker = false
    @State private var isSettingWallpaper = false
    @State private var wallpaperError: String?
    
    var body: some View {
        NavigationStack {
            VStack {
                if viewModel.isLoading {
                    ProgressView("Loading today's APOD...")
                        .padding()
                } else if let errorMessage = viewModel.errorMessage {
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.largeTitle)
                            .foregroundStyle(.orange)
                        
                        Text(errorMessage)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.secondary)
                        
                        Button("Retry") {
                            Task {
                                await viewModel.fetchTodaysApod(apiKey: apiKey)
                            }
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding()
                } else if let apodResponse = viewModel.apodResponse {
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
                                await viewModel.fetchTodaysApod(apiKey: apiKey)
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
                    .disabled(viewModel.apodResponse == nil || isSettingWallpaper)
                }
            }
            
            .sheet(isPresented: $showingSettings) {
                SettingsView(apiKey: $apiKey, useHD: $useHD)
            }
            .popover(isPresented: $showingDatePicker) {
                DatePickerPopover(
                    selectedDate: $selectedDate,
                    onDateSelected: { date in
                        Task {
                            await viewModel.fetchApod(for: date, apiKey: apiKey)
                        }
                        showingDatePicker = false
                    },
                    onRandom: {
                        let today = Date()
                        let calendar = Calendar.current
                        let randomdate = DateComponents(
                            year: Int.random(in: 1995 ... calendar.component(.year, from: today)),
                            month: Int.random(in: 1 ... 12),
                            day: Int.random(in: 1 ..< 31)
                        )
                        
                        let date = calendar.date(from: randomdate)!
                        Task {
                            await viewModel.fetchApod(for: date, apiKey: apiKey)
                        }
                        showingDatePicker = false
                    },
                    onToday: {
                        selectedDate = Date()
                        Task {
                            await viewModel.fetchTodaysApod(apiKey: apiKey)
                        }
                        showingDatePicker = false
                    }
                )
            }
            .task {
                await viewModel.fetchTodaysApod(apiKey: apiKey)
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
    
    // MARK: - Wallpaper Functions
    
    private func setDesktopWallpaper() async {
        guard let apodResponse = viewModel.apodResponse else {
            wallpaperError = "No image loaded"
            return
        }
        
        // Only set wallpaper for images, not videos
        guard apodResponse.mediaType == "image" else {
            wallpaperError = "Cannot set wallpaper from a video"
            return
        }
        
        isSettingWallpaper = true
        defer { isSettingWallpaper = false }
        
        do {
            // Download the image
            let imageData = try await apodResponse.downloadApod(hd: useHD)
            
            // Save to temporary file
            let tempDirectory = FileManager.default.temporaryDirectory
            let fileName = "apod_\(apodResponse.date).jpg"
            let fileURL = tempDirectory.appendingPathComponent(fileName)
            
            try imageData.write(to: fileURL)
            
            // Set as wallpaper on main thread
            await MainActor.run {
                do {
                    let workspace = NSWorkspace.shared
                    
                    // Set wallpaper for all screens
                    for screen in NSScreen.screens {
                        try workspace.setDesktopImageURL(fileURL, for: screen, options: [:])
                    }
                } catch {
                    wallpaperError = "Failed to set wallpaper: \(error.localizedDescription)"
                }
            }
        } catch {
            wallpaperError = "Failed to download image: \(error.localizedDescription)"
        }
    }
}
#Preview {
    ContentView()
}

