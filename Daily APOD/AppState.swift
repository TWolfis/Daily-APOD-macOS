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
    var useHD: Bool {
        didSet {
            UserDefaults.standard.set(useHD, forKey: "use_hd")
        }
    }
    
    init() {
        // Load from UserDefaults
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
        guard apodResponse.isImage else {
            throw WallpaperError.notAnImage
        }
        
        // Download the image
        let imageData = try await apodResponse.downloadImage(hd: useHD)
        
        // Save to temporary file
        let tempDirectory = FileManager.default.temporaryDirectory
        let fileExtension = apodResponse.fullImageURL?.pathExtension ?? "jpg"
        let fileName = "apod_\(apodResponse.date)\(useHD ? "_hd" : "").\(fileExtension)"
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
