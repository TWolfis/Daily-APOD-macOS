//
//  Apod.swift
//  Daily APOD
//
//  Created by Thomas Wolfis on 14/08/2026.
//

import Foundation

/// Official NASA APOD API base URL
/// Documentation: https://api.nasa.gov/assets/files/apod/APOD-APIs-and-RSS-info.pdf
let APOD_BASE_URL = "https://api.nasa.gov/planetary/apod"

struct ApodRequest : Codable {
    
    var api_key: String = "DEMO_KEY"
    private var _date: String
    var thumbs: Bool = false  // Include thumbnail URL for videos
    
    var date: String {
        get {
            return _date
        }
        set (value) {
            let APOD_DATEFORMATTER = DateFormatter()
            APOD_DATEFORMATTER.dateFormat = "yyyy-MM-dd"
            
            // Check if value parses the format
            guard let d = APOD_DATEFORMATTER.date(from: value) else {
                fatalError("Invalid date format")
            }
            
            // if d is earlier than FIRST APOD fail
            let FIRST_APOD_DATE = "1995-06-16"
            guard d > APOD_DATEFORMATTER.date(from: FIRST_APOD_DATE)! else {
                fatalError("Date cannot be before \(FIRST_APOD_DATE)")
            }
            
            // Check if date is after today
            let TODAY_DATE = APOD_DATEFORMATTER.string(from: Date())
            guard d <= APOD_DATEFORMATTER.date(from: TODAY_DATE)! else {
                fatalError("Date cannot be after \(TODAY_DATE)")
            }
            _date = value
        }
    }
    
    init(api_key: String, date: String, thumbs: Bool = true) {
        self.api_key = api_key
        self._date = ""  // Initialize with temporary value
        self.thumbs = thumbs
        self.date = date  // Now use the setter for validation
    }
    
    func makeRequest() async throws -> ApodResponse {
        // Build URL components with query parameters
        var components = URLComponents(string: APOD_BASE_URL)!
        
        var queryItems = [
            URLQueryItem(name: "api_key", value: api_key),
            URLQueryItem(name: "date", value: date)
        ]
        
        // Add thumbs parameter if enabled (for video thumbnails)
        if thumbs {
            queryItems.append(URLQueryItem(name: "thumbs", value: "true"))
        }
        
        components.queryItems = queryItems
        
        guard let url = components.url else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        // Check for HTTP errors
        if let httpResponse = response as? HTTPURLResponse {
            guard (200...299).contains(httpResponse.statusCode) else {
                // Try to decode error response from NASA API
                if let errorResponse = try? JSONDecoder().decode(ApodErrorResponse.self, from: data) {
                    throw ApodError.apiError(errorResponse.msg)
                }
                throw ApodError.httpError(statusCode: httpResponse.statusCode)
            }
        }
        
        let decodedResponse = try JSONDecoder().decode(ApodResponse.self, from: data)
        
        return decodedResponse
    }
}

/// NASA APOD API Response
/// According to NASA's official API documentation
struct ApodResponse: Codable {
    let date: String
    let explanation: String
    let hdurl: String?           // Optional - not present for videos
    let mediaType: String
    let serviceVersion: String
    let title: String
    let url: String
    let copyright: String?       // Optional - present when image is copyrighted
    let thumbnailUrl: String?    // Optional - for video media types
    
    enum CodingKeys: String, CodingKey {
        case date
        case explanation
        case hdurl
        case mediaType = "media_type"
        case serviceVersion = "service_version"
        case title
        case url
        case copyright
        case thumbnailUrl = "thumbnail_url"
    }
        
    func downloadApod(hd: Bool = false) async throws -> Data {
        // For videos, use thumbnail if available
        if mediaType == "video" {
            guard let thumbnailUrl = thumbnailUrl, let url = URL(string: thumbnailUrl) else {
                throw ApodError.noImageAvailable
            }
            let (data, _) = try await URLSession.shared.data(from: url)
            return data
        }
        
        // For images, prefer HD if requested and available
        let imageURL: String
        if hd, let hdurl = hdurl {
            imageURL = hdurl
        } else {
            imageURL = url
        }
        
        guard let url = URL(string: imageURL) else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        return data
    }
}

/// Error response from NASA APOD API
struct ApodErrorResponse: Codable {
    let error: ErrorDetail?
    let msg: String
    
    struct ErrorDetail: Codable {
        let code: String
        let message: String
    }
}

/// Custom errors for APOD operations
enum ApodError: LocalizedError {
    case apiError(String)
    case httpError(statusCode: Int)
    case noImageAvailable
    
    var errorDescription: String? {
        switch self {
        case .apiError(let message):
            return "API Error: \(message)"
        case .httpError(let statusCode):
            return "HTTP Error: \(statusCode)"
        case .noImageAvailable:
            return "No image available for this APOD entry"
        }
    }
}
