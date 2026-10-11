//
//  ApodView.swift
//  Daily APOD
//
//  Created by Thomas Wolfis on 14/08/2026.
//

import SwiftUI

struct ApodView: View {
    let apodResponse: ApodResponse
    @State private var showingHD = true
    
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
                    
                    // Copyright if available
                    if let copyright = apodResponse.copyright {
                        HStack {
                            Image(systemName: "c.circle")
                                .foregroundStyle(.secondary)
                            Text(copyright)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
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
                    if apodResponse.mediaType == "image" {
                        // Determine which URL to use
                        let imageURL = showingHD && apodResponse.hdurl != nil ? apodResponse.hdurl! : apodResponse.url
                        
                        AsyncImage(url: URL(string: imageURL)) { phase in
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
                            if let thumbnailUrl = apodResponse.thumbnailUrl {
                                AsyncImage(url: URL(string: thumbnailUrl)) { image in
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
                            
                            Link(destination: URL(string: apodResponse.url)!) {
                                HStack {
                                    Image(systemName: "play.rectangle.fill")
                                    Text("Watch Video")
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
    NavigationStack {
        ApodView(apodResponse: ApodResponse(
            date: "2026-08-14",
            explanation: "This is a sample explanation of an amazing astronomical phenomenon captured by NASA. The image shows stunning details of our universe.",
            hdurl: "https://apod.nasa.gov/apod/image/sample_hd.jpg",
            mediaType: "image",
            serviceVersion: "v1",
            title: "Sample Astronomy Picture",
            url: "https://apod.nasa.gov/apod/image/sample.jpg",
            copyright: "John Doe Photography",
            thumbnailUrl: nil
        ))
    }
}
