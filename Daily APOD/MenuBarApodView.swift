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
                    
                    // Thumbnail
                    AsyncImage(url: apodResponse.thumbnailURL) { phase in
                        if let image = phase.image {
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .accessibilityLabel(apodResponse.title)
                        } else {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.secondary.opacity(0.2))
                                .overlay {
                                    if phase.error != nil || apodResponse.thumbnailURL == nil {
                                        Image(systemName: "photo")
                                            .font(.largeTitle)
                                            .foregroundStyle(.secondary)
                                    } else {
                                        ProgressView()
                                    }
                                }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 180)
                    
                    Divider()
                    
                    // Action buttons
                    HStack(spacing: 8) {
                        if apodResponse.isImage {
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
                        Toggle("HD", isOn: $appState.useHD)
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
