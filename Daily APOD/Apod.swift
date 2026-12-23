//
//  Apod.swift
//  Daily APOD
//
//  Created by Thomas Wolfis on 14/08/2026.
//

import Foundation

/// NASA "APOD Basic" JSON endpoint. No API key required.
/// Documentation: https://api.nasa.gov/assets/files/apod/APOD-APIs-and-RSS-info.pdf
let APOD_BASE_URL = URL(string: "https://science.nasa.gov/wp-json/wp/v2/apod-basic")!

enum ApodRequest {
    /// The most recently published APOD. Preferred over asking for today's date, because
    /// NASA publishes shortly after midnight US Eastern time.
    case latest
    case date(Date)
    
    var url: URL {
        switch self {
        case .latest:
            return APOD_BASE_URL.appending(queryItems: [URLQueryItem(name: "per_page", value: "1")])
        case .date(let date):
            return APOD_BASE_URL.appending(path: Self.dateCode(for: date))
        }
    }
    
    /// Legacy APOD date code (YYMMDD), e.g. 140918 for 2014-09-18.
    static func dateCode(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyMMdd"
        return formatter.string(from: date)
    }
    
    func makeRequest() async throws -> ApodResponse {
        let (data, response) = try await URLSession.shared.data(from: url)
        
        if let httpResponse = response as? HTTPURLResponse,
           !(200...299).contains(httpResponse.statusCode) {
            if httpResponse.statusCode == 404 {
                throw ApodError.notFound
            }
            if let errorResponse = try? JSONDecoder().decode(ApodErrorResponse.self, from: data) {
                throw ApodError.apiError(errorResponse.message)
            }
            throw ApodError.httpError(statusCode: httpResponse.statusCode)
        }
        
        switch self {
        case .latest:
            guard let latest = try JSONDecoder().decode([ApodResponse].self, from: data).first else {
                throw ApodError.notFound
            }
            return latest
        case .date:
            return try JSONDecoder().decode(ApodResponse.self, from: data)
        }
    }
}

/// An APOD entry, normalized from the APOD Basic JSON.
struct ApodResponse: Decodable {
    let date: String
    let title: String
    let explanation: String
    /// Credit line including its label, e.g. "Image Credit & Copyright: Jane Doe".
    let credit: String?
    /// The APOD's page on science.nasa.gov.
    let pageURL: URL
    /// Full-size image, or the preview frame of a video.
    let fullImageURL: URL?
    /// Where to watch the video or interactive content, if this isn't an image.
    let videoURL: URL?
    let mediaType: String?
    
    var isImage: Bool {
        fullImageURL != nil && videoURL == nil && mediaType != "video" && mediaType != "iframe"
    }
    
    enum CodingKeys: String, CodingKey {
        case date, title, explanation, credit, permalink, hdurl
        case mediaType = "media_type"
        case basicHTML = "basic_html"
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        date = try container.decode(String.self, forKey: .date)
        title = try container.decode(String.self, forKey: .title).plainTextFromHTML
        pageURL = try container.decode(URL.self, forKey: .permalink)
        mediaType = try container.decodeIfPresent(String.self, forKey: .mediaType)
        
        explanation = (try container.decodeIfPresent(String.self, forKey: .explanation) ?? "")
            .plainTextFromHTML
            .replacing(/^Explanation:\s*/, with: "")
        
        let creditText = (try container.decodeIfPresent(String.self, forKey: .credit) ?? "").plainTextFromHTML
        if creditText.isEmpty {
            credit = nil
        } else if creditText.prefix(60).contains(/(Credit|Copyright)[^:]*:/.ignoresCase()) {
            credit = creditText
        } else {
            credit = "Credit: \(creditText)"
        }
        
        // The JSON has no field for the video, and for some entries hdurl is only a generic
        // placeholder. In both cases the real media is in the HTML above the explanation.
        let html = try container.decodeIfPresent(String.self, forKey: .basicHTML) ?? ""
        let media = ApodMedia(basicHTML: html)
        videoURL = media.videoURL
        
        let hdurl = try container.decodeIfPresent(String.self, forKey: .hdurl) ?? ""
        if hdurl.isEmpty || hdurl.contains("/images/misc/news-thumbnail") {
            fullImageURL = media.imageURL ?? media.videoThumbnailURL
        } else {
            fullImageURL = URL(apodSource: hdurl)
        }
    }
    
    /// The image to show: the original, or a version scaled down by NASA's image server.
    func imageURL(hd: Bool) -> URL? {
        // Only JPEGs benefit: PNGs at this size come back larger than the original, and GIFs may be animated.
        guard !hd, let ext = fullImageURL?.pathExtension.lowercased(), ["jpg", "jpeg"].contains(ext) else {
            return fullImageURL
        }
        return scaledImageURL(width: 1920)
    }
    
    /// A small version of the image, for the menu bar.
    var thumbnailURL: URL? {
        fullImageURL?.pathExtension.lowercased() == "gif" ? fullImageURL : scaledImageURL(width: 600)
    }
    
    /// Falls back to the original for images that NASA's image server doesn't host.
    private func scaledImageURL(width: Int) -> URL? {
        let originals = "https://assets.science.nasa.gov/content/dam/science/"
        guard let original = fullImageURL?.absoluteString, original.hasPrefix(originals) else {
            return fullImageURL
        }
        let scaled = "https://assets.science.nasa.gov/dynamicimage/assets/science/" + original.dropFirst(originals.count)
        return URL(string: scaled + "?w=\(width)&fit=clip")
    }
    
    func downloadImage(hd: Bool) async throws -> Data {
        guard let url = imageURL(hd: hd) else {
            throw ApodError.noImageAvailable
        }
        let (data, response) = try await URLSession.shared.data(from: url)
        if let httpResponse = response as? HTTPURLResponse,
           !(200...299).contains(httpResponse.statusCode) {
            throw ApodError.httpError(statusCode: httpResponse.statusCode)
        }
        return data
    }
}

/// Media links extracted from an entry's `basic_html`.
private struct ApodMedia {
    var imageURL: URL?
    var videoURL: URL?
    var videoThumbnailURL: URL?
    
    init(basicHTML: String) {
        // Links inside the explanation aren't the featured media, so stop there.
        let body = basicHTML.firstRange(of: /<body/.ignoresCase()).map { basicHTML[$0.lowerBound...] } ?? basicHTML[...]
        let header = body.firstRange(of: /<b>\s*Explanation/.ignoresCase()).map { body[..<$0.lowerBound] } ?? body
        
        if let match = header.firstMatch(of: /<img\b[^>]*?\ssrc="([^"]+)"/.ignoresCase()) {
            imageURL = URL(apodSource: String(match.1))
        }
        if let match = header.firstMatch(of: /<(?:iframe|video|source)\b[^>]*?\ssrc="([^"]+)"/.ignoresCase()) {
            videoURL = URL(apodSource: String(match.1))
        }
        
        // YouTube embed pages don't reliably play outside an iframe; link to the normal page.
        if let video = videoURL?.absoluteString,
           let match = video.firstMatch(of: /youtube(?:-nocookie)?\.com\/embed\/([\w-]{11})/) {
            videoURL = URL(string: "https://www.youtube.com/watch?v=\(match.1)")
            videoThumbnailURL = URL(string: "https://img.youtube.com/vi/\(match.1)/hqdefault.jpg")
        }
    }
}

private extension URL {
    /// Parses a URL from APOD HTML: decodes entities and makes protocol-relative and http URLs https.
    init?(apodSource: String) {
        var source = apodSource.decodingHTMLEntities.trimmingCharacters(in: .whitespacesAndNewlines)
        if source.hasPrefix("//") {
            source = "https:" + source
        } else if source.hasPrefix("http://") {
            source = "https://" + source.dropFirst("http://".count)
        }
        self.init(string: source)
    }
}

extension String {
    /// Converts the simple HTML used in APOD fields to plain text.
    var plainTextFromHTML: String {
        self.replacing(/\s+/, with: " ")
            .replacing(/<br\s*\/?>|<\/p>/.ignoresCase(), with: "\n")
            .replacing(/<[^>]+>/, with: "")
            .decodingHTMLEntities
            .replacing(/[ \u{00A0}]+/, with: " ")
            .replacing(/\ ?\n\ ?/, with: "\n")
            .replacing(/\n{3,}/, with: "\n\n")
            .replacing(/\ ([,.;])(?=\s|$)/) { "\($0.1)" }
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    var decodingHTMLEntities: String {
        let named = ["amp": "&", "lt": "<", "gt": ">", "quot": "\"", "apos": "'", "nbsp": " ",
                     "ndash": "–", "mdash": "—", "hellip": "…", "lsquo": "‘", "rsquo": "’",
                     "ldquo": "“", "rdquo": "”", "deg": "°", "copy": "©"]
        return replacing(/&(?:#(\d+)|#[xX]([0-9a-fA-F]+)|(\w+));/) { match in
            if let name = match.3 {
                return named[String(name)] ?? String(match.0)
            }
            let code = match.1.flatMap { UInt32($0) } ?? match.2.flatMap { UInt32($0, radix: 16) }
            guard let scalar = code.flatMap(Unicode.Scalar.init) else { return String(match.0) }
            return String(Character(scalar))
        }
    }
}

/// Error response from the APOD Basic API
struct ApodErrorResponse: Decodable {
    let code: String
    let message: String
}

/// Custom errors for APOD operations
enum ApodError: LocalizedError {
    case apiError(String)
    case httpError(statusCode: Int)
    case notFound
    case noImageAvailable
    
    var errorDescription: String? {
        switch self {
        case .apiError(let message):
            return "API Error: \(message)"
        case .httpError(let statusCode):
            return "HTTP Error: \(statusCode)"
        case .notFound:
            return "No APOD has been published for this date"
        case .noImageAvailable:
            return "No image available for this APOD entry"
        }
    }
}
