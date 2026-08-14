//
//  Apod.swift
//  Daily APOD
//
//  Created by Thomas Wolfis on 14/08/2026.
//

import Foundation

let APOD_BASE_URL = "https://api.nasa.gov/planetary/apod"

struct ApodRequest : Codable {
    
    var api_key: String = "DEMO_KEY"
    private var _date: String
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
    
    init(api_key: String, date: String) {
        self.api_key = api_key
        self._date = ""  // Initialize with temporary value
        self.date = date  // Now use the setter for validation
    }
    
    func makeRequest() async throws -> ApodResponse {
        var request = URLRequest(url: URL(string: "\(APOD_BASE_URL)?api_key=\(api_key)&date=\(date)")!)
        request.httpMethod = "GET"
        
        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(ApodResponse.self, from: data)
        
        return response
    }
}

// Make Request function
struct ApodResponse: Codable {
    let date: String
    let explanation: String
    let hdurl: String
    let mediaType: String
    let serviceVersion: String
    let title: String
    let url: String
    
    enum CodingKeys: String, CodingKey {
        case date
        case explanation
        case hdurl
        case mediaType = "media_type"
        case serviceVersion = "service_version"
        case title
        case url
    }
        
    func downloadApod(hd: Bool = false) async throws -> Data {
        let imageURL = hd ? hdurl : url
        guard let url = URL(string: imageURL) else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        return data
    }
}
