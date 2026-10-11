//
//  MenuBarApodView.swift
//  Daily APOD
//
//  Created by Thomas Wolfis on 14/08/2026.
//

import SwiftUI
import AppKit

struct MenuBarApodView: View {
    @Environment(AppState.self) private var appState
    @State private var isSettingWallpaper = false
    @State private var wallpaperError: String?
    @State private var showSuccess = false
    
    var body: some View {
        @Bindable var appState = appState
        
        VStack(alignment: .leading, spacing: 12) {
            if appState.viewModel.isLoading {
                HStack {
                    ProgressView()
                        .controlSize(.small)
                    Text("Loading APOD...")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .padding()
            } else if let apodResponse = appState.viewModel.apodResponse {
                VStack(alignment: .leading, spacing: 12) {
                    // Title
                    Text(apodResponse.title)
                        .font(.headline)
                        .lineLimit(2)
                    
                    // Date
                    HStack {
                        Image(systemName: "calendar")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(formattedDate(apodResponse.date))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    // Explanation (scrollable)
                    ScrollView {
                        Text(apodResponse.explanation)
                            .font(.caption)
                            .foregroundStyle(.primary)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(height: 150)
                    
                    Divider()
                    
                    // Action buttons
                    HStack(spacing: 8) {
                        if apodResponse.mediaType == "image" {
                            Button {
                                Task {
                                    await setDesktopWallpaper(apodResponse)
                                }
                            } label: {
                                if isSettingWallpaper {
                                    ProgressView()
                                        .controlSize(.small)
                                } else {
                                    Label("Set Wallpaper", systemImage: "photo.fill")
                                        .font(.caption)
                                }
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(isSettingWallpaper)
                        } else {
                            Label("Video APOD", systemImage: "video.fill")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Toggle("HD-URL", isOn: $appState.useHD)
                        Spacer()
                        
                        Button("Quit") {
                            NSApplication.shared.terminate(nil)
                        }
                        .buttonStyle(.bordered)
                        .keyboardShortcut("q", modifiers: .command)
                    }
                }
                .padding()
            } else if let errorMessage = appState.viewModel.errorMessage {
                VStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.title2)
                        .foregroundStyle(.orange)
                    
                    Text(errorMessage)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
            }
        }
        .frame(width: 300)
        .alert("Success", isPresented: $showSuccess) {
            Button("OK") {
                showSuccess = false
            }
        } message: {
            Text("Wallpaper set successfully!")
        }
        .alert("Error", isPresented: .constant(wallpaperError != nil)) {
            Button("OK") {
                wallpaperError = nil
            }
        } message: {
            if let error = wallpaperError {
                Text(error)
            }
        }
    }
    
    private func formattedDate(_ dateString: String) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd"
        
        let outputFormatter = DateFormatter()
        outputFormatter.dateStyle = .medium
        
        if let date = inputFormatter.date(from: dateString) {
            return outputFormatter.string(from: date)
        }
        return dateString
    }
    
    private func setDesktopWallpaper(_ apodResponse: ApodResponse) async {
        isSettingWallpaper = true
        defer { isSettingWallpaper = false }
        
        do {
            try await appState.setDesktopWallpaper(apodResponse)
            showSuccess = true
        } catch {
            wallpaperError = error.localizedDescription
        }
    }
}

#Preview {
    MenuBarApodView()
        .environment(AppState())
}
