//
//  ApodViewModel.swift
//  Daily APOD
//
//  Created by Thomas Wolfis on 14/08/2026.
//

import SwiftUI

@Observable
class ApodViewModel {
    var apodResponse: ApodResponse?
    var isLoading = false
    var errorMessage: String?
    private var latestFetchedAt: Date?
    
    func fetchTodaysApod() async {
        await fetch(.latest)
        guard errorMessage == nil else { return }
        latestFetchedAt = Date()
        
        // Put the thumbnail in the URL cache, so the menu bar can show it immediately.
        if let url = apodResponse?.thumbnailURL {
            _ = try? await URLSession.shared.data(from: url)
        }
    }
    
    /// Fetches today's APOD unless that is already happening or was done in the last hour.
    /// Called at launch and whenever a window opens, so a long-running app stays up to date.
    func refreshTodaysApodIfNeeded() async {
        guard Self.needsRefresh(isLoading: isLoading, latestFetchedAt: latestFetchedAt) else { return }
        await fetchTodaysApod()
    }
    
    static func needsRefresh(isLoading: Bool, latestFetchedAt: Date?, now: Date = Date()) -> Bool {
        guard !isLoading else { return false }
        guard let latestFetchedAt else { return true }
        return now.timeIntervalSince(latestFetchedAt) > 60 * 60
    }
    
    func fetchApod(for date: Date) async {
        await fetch(.date(date))
    }
    
    private func fetch(_ request: ApodRequest) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            apodResponse = try await request.makeRequest()
        } catch {
            errorMessage = "Failed to fetch APOD: \(error.localizedDescription)"
            print(errorMessage ?? "Unknown error")
        }
    }
}
