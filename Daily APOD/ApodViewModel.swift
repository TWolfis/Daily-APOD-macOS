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
    
    func fetchTodaysApod() async {
        await fetch(.latest)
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
