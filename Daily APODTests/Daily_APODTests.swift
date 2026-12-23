//
//  Daily_APODTests.swift
//  Daily APODTests
//
//  Created by Thomas Wolfis on 14/08/2026.
//

import Foundation
import Testing
@testable import Daily_APOD

@MainActor
struct Daily_APODTests {
    private let assets = "https://assets.science.nasa.gov/content/dam/science"

    private func decode(
        mediaType: String? = "image",
        explanation: String = "",
        credit: String = "",
        hdurl: String,
        media: String = ""
    ) throws -> ApodResponse {
        let json: [String: Any] = [
            "date": "2014-09-18",
            "title": "Stars &amp; Dust",
            "permalink": "https://science.nasa.gov/image-article/example/",
            "media_type": mediaType ?? NSNull(),
            "explanation": explanation,
            "credit": credit,
            "hdurl": hdurl,
            "basic_html": "<html><body><center>\(media)</center><b> Explanation: </b><img src=\"https://example.com/wrong.jpg\"></body></html>",
        ]
        return try JSONDecoder().decode(ApodResponse.self, from: JSONSerialization.data(withJSONObject: json))
    }

    @Test func requestURLs() throws {
        let date = try #require(Calendar(identifier: .gregorian).date(from: DateComponents(year: 2014, month: 9, day: 18)))
        #expect(ApodRequest.date(date).url.absoluteString == "https://science.nasa.gov/wp-json/wp/v2/apod-basic/140918")
        #expect(ApodRequest.latest.url.absoluteString == "https://science.nasa.gov/wp-json/wp/v2/apod-basic?per_page=1")
    }

    @Test func imageEntry() throws {
        let apod = try decode(
            explanation: "<strong>Explanation:</strong> See <a href=\"x\">M31</a> , it&#039;s big.<br /><br />More.",
            credit: "<b>Image Credit &amp; <a href=\"x\">Copyright</a>:</b> <a href=\"y\">Jane Doe</a>",
            hdurl: "\(assets)/cds/a.jpg"
        )
        #expect(apod.isImage)
        #expect(apod.title == "Stars & Dust")
        #expect(apod.explanation == "See M31, it's big.\n\nMore.")
        #expect(apod.credit == "Image Credit & Copyright: Jane Doe")
        #expect(apod.imageURL(hd: true)?.absoluteString == "\(assets)/cds/a.jpg")
        #expect(apod.imageURL(hd: false)?.absoluteString == "https://assets.science.nasa.gov/dynamicimage/assets/science/cds/a.jpg?w=1920&fit=clip")
    }

    @Test func onlyJPEGsAreScaled() throws {
        let png = try decode(hdurl: "\(assets)/cds/a.png")
        #expect(png.imageURL(hd: false) == png.fullImageURL)
    }

    @Test func thumbnails() throws {
        let scaled = "https://assets.science.nasa.gov/dynamicimage/assets/science/cds"
        #expect(try decode(hdurl: "\(assets)/cds/a.png").thumbnailURL?.absoluteString == "\(scaled)/a.png?w=600&fit=clip")
        #expect(try decode(hdurl: "\(assets)/cds/a.gif").thumbnailURL?.absoluteString == "\(assets)/cds/a.gif")
        #expect(try decode(hdurl: "https://example.com/a.jpg").thumbnailURL?.absoluteString == "https://example.com/a.jpg")
    }

    @Test func unlabelledCreditGetsLabel() throws {
        #expect(try decode(credit: "Jane Doe", hdurl: "").credit == "Credit: Jane Doe")
        #expect(try decode(credit: "", hdurl: "").credit == nil)
    }

    @Test func placeholderIsReplacedByImageFromHTML() throws {
        let apod = try decode(
            hdurl: "\(assets)/astro/images/misc/news-thumbnail.png",
            media: "<IMG SRC=\"\(assets)/cds/real.gif\" alt=\"\">"
        )
        #expect(apod.isImage)
        #expect(apod.imageURL(hd: false)?.absoluteString == "\(assets)/cds/real.gif")
    }

    @Test func youTubeVideo() throws {
        let apod = try decode(
            mediaType: "video",
            hdurl: "\(assets)/astro/images/misc/news-thumbnail.png",
            media: "<iframe width=\"960\" src=\"//www.youtube.com/embed/UIKmSQqp8wY?rel=0\"></iframe>"
        )
        #expect(!apod.isImage)
        #expect(apod.videoURL?.absoluteString == "https://www.youtube.com/watch?v=UIKmSQqp8wY")
        #expect(apod.fullImageURL?.absoluteString == "https://img.youtube.com/vi/UIKmSQqp8wY/hqdefault.jpg")
    }

    @Test func hostedVideo() throws {
        let apod = try decode(
            mediaType: "video",
            hdurl: "\(assets)/cds/frame.jpg",
            media: "<video controls title=\"\"><source src=\"\(assets)/cds/clip.mp4\" type=\"video/mp4\"></video>"
        )
        #expect(apod.videoURL?.absoluteString == "\(assets)/cds/clip.mp4")
        #expect(apod.fullImageURL?.absoluteString == "\(assets)/cds/frame.jpg")
    }

    @Test func refreshesOnlyWhenNeeded() {
        let now = Date()
        func needed(_ loading: Bool, _ age: TimeInterval?) -> Bool {
            ApodViewModel.needsRefresh(isLoading: loading, latestFetchedAt: age.map { now.addingTimeInterval(-$0) }, now: now)
        }
        #expect(needed(false, nil))
        #expect(!needed(true, nil))
        #expect(!needed(false, 60))
        #expect(needed(false, 2 * 60 * 60))
    }

    @Test func entryWithoutMedia() throws {
        let apod = try decode(mediaType: nil, hdurl: "\(assets)/astro/images/misc/news-thumbnail.png")
        #expect(!apod.isImage)
        #expect(apod.fullImageURL == nil)
        #expect(apod.videoURL == nil)
    }
}
