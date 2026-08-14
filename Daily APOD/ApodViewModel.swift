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
    
    
    func fetchTodaysApod(apiKey: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd"
            let todayString = dateFormatter.string(from: Date())
            
            let request = ApodRequest(api_key: apiKey, date: todayString)
            apodResponse = try await request.makeRequest()
        } catch {
            errorMessage = "Failed to fetch APOD: \(error.localizedDescription)"
            print(errorMessage ?? "Unknown error")
        }
    }
    
    func fetchApod(for date: Date, apiKey: String ) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd"
            let dateString = dateFormatter.string(from: date)
            
            let request = ApodRequest(api_key: apiKey, date: dateString)
            apodResponse = try await request.makeRequest()
        } catch {
            errorMessage = "Failed to fetch APOD: \(error.localizedDescription)"
            print(errorMessage ?? "Unknown error")
        }
    }
}
