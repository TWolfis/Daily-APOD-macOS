//
//  AppState.swift
//  Daily APOD
//
//  Created by Thomas Wolfis on 14/08/2026.
//

import SwiftUI
import AppKit

@Observable
class AppState {
    var viewModel = ApodViewModel()
    var apiKey: String {
        didSet {
            UserDefaults.standard.set(apiKey, forKey: "api_key")
        }
    }
    var useHD: Bool {
        didSet {
            UserDefaults.standard.set(useHD, forKey: "use_hd")
        }
    }
    
    init() {
        // Load from UserDefaults
        self.apiKey = UserDefaults.standard.string(forKey: "api_key") ?? "DEMO-KEY"
        self.useHD = UserDefaults.standard.bool(forKey: "use_hd_exists") ? UserDefaults.standard.bool(forKey: "use_hd") : true
        
        // Set the flag to know useHD has been set
        if !UserDefaults.standard.bool(forKey: "use_hd_exists") {
            UserDefaults.standard.set(true, forKey: "use_hd_exists")
            UserDefaults.standard.set(true, forKey: "use_hd")
        }
    }
    
    // MARK: - Shared Wallpaper Setting Function
    
    @MainActor
    func setDesktopWallpaper(_ apodResponse: ApodResponse) async throws {
        guard apodResponse.mediaType == "image" else {
            throw WallpaperError.notAnImage
        }
        
        // Download the image
        let imageData = try await apodResponse.downloadApod(hd: useHD)
        
        // Save to temporary file
        let tempDirectory = FileManager.default.temporaryDirectory
        let fileName = "apod_\(apodResponse.date).jpg"
        let fileURL = tempDirectory.appendingPathComponent(fileName)
        
        try imageData.write(to: fileURL)
        
        // Set as wallpaper for all screens
        let workspace = NSWorkspace.shared
        for screen in NSScreen.screens {
            try workspace.setDesktopImageURL(fileURL, for: screen, options: [:])
        }
    }
}

enum WallpaperError: LocalizedError {
    case notAnImage
    case noImageLoaded
    
    var errorDescription: String? {
        switch self {
        case .notAnImage:
            return "Cannot set wallpaper from a video"
        case .noImageLoaded:
            return "No image loaded"
        }
    }
}
