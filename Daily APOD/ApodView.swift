//
//  ApodView.swift
//  Daily APOD
//
//  Created by Thomas Wolfis on 14/08/2026.
//

import SwiftUI

struct ApodView: View {
    let apodResponse: ApodResponse
    @Environment(AppState.self) private var appState
    
    var body: some View {
        HSplitView {
            // Left side - Title, date and text
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Title
                    Text(apodResponse.title)
                        .font(.title)
                        .fontWeight(.bold)
                        .padding(.horizontal)
                    
                    // Date
                    Text(apodResponse.date)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)
                    
                    // Credit if available
                    if let credit = apodResponse.credit {
                        Text(credit)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal)
                    }
                    
                    // Explanation
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Explanation")
                            .font(.headline)
                        
                        Text(apodResponse.explanation)
                            .font(.body)
                    }
                    .padding(.horizontal)
                    .padding(.vertical)
                }
            }
            .frame(minWidth: 200, idealWidth: 300, maxWidth: 500)
            
            // Right side - Image or Video
            ScrollView {
                VStack {
                    // Image or Video
                    if apodResponse.isImage {
                        AsyncImage(url: apodResponse.imageURL(hd: appState.useHD)) { phase in
                            switch phase {
                            case .empty:
                                ZStack {
                                    Rectangle()
                                        .fill(Color.secondary.opacity(0.2))
                                    
                                    ProgressView()
                                }
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                    .clipped()
                            case .failure:
                                ZStack {
                                    Rectangle()
                                        .fill(Color.secondary.opacity(0.2))
                                    
                                    VStack {
                                        Image(systemName: "photo")
                                            .font(.largeTitle)
                                            .foregroundStyle(.secondary)
                                        Text("Failed to load image")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                            @unknown default:
                                EmptyView()
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        
                    } else {
                        // Video placeholder with thumbnail if available
                        VStack(spacing: 20) {
                            if let thumbnailURL = apodResponse.imageURL(hd: false) {
                                AsyncImage(url: thumbnailURL) { image in
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .frame(maxWidth: 400)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                } placeholder: {
                                    Rectangle()
                                        .fill(Color.secondary.opacity(0.2))
                                        .frame(width: 400, height: 300)
                                        .overlay {
                                            ProgressView()
                                        }
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                            }
                            
                            Link(destination: apodResponse.videoURL ?? apodResponse.pageURL) {
                                HStack {
                                    Image(systemName: apodResponse.videoURL != nil ? "play.rectangle.fill" : "safari")
                                    Text(apodResponse.videoURL != nil ? "Watch Video" : "View on NASA Science")
                                    Spacer()
                                    Image(systemName: "arrow.up.right")
                                }
                                .padding()
                                .background(Color.accentColor.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(minWidth: 400, idealWidth: 700)
        }
        .navigationTitle("APOD")
    }
}

#Preview {
    let json = """
    {
        "date": "2026-08-14",
        "title": "Sample Astronomy Picture",
        "permalink": "https://science.nasa.gov/apod/",
        "media_type": "image",
        "explanation": "This is a sample explanation of an amazing astronomical phenomenon captured by NASA.",
        "credit": "John Doe Photography",
        "hdurl": "https://assets.science.nasa.gov/content/dam/science/cds/apod/apod/2014/september/cocoonIC5146pelliccia.jpg"
    }
    """
    NavigationStack {
        ApodView(apodResponse: try! JSONDecoder().decode(ApodResponse.self, from: Data(json.utf8)))
    }
    .environment(AppState())
}
