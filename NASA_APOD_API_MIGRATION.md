> **Outdated.** This describes the old `api.nasa.gov/planetary/apod` API, which the app no longer uses.
> See [APOD_API_REFERENCE.md](APOD_API_REFERENCE.md) for the current one.

# NASA APOD API Migration Guide

## Overview

Your Daily APOD app has been successfully refactored to use the **official NASA APOD API** as documented in the [official NASA APOD API documentation](https://api.nasa.gov/assets/files/apod/APOD-APIs-and-RSS-info.pdf). This ensures better reliability, official support, and access to all features provided by NASA.

## What Changed

### API Endpoint
- **Old:** `https://science.nasa.gov/wp-json/wp/v2/apod-basic/[DATE]`
- **New:** `https://api.nasa.gov/planetary/apod?api_key=[KEY]&date=[DATE]`

**This is the official and only supported NASA APOD API endpoint** as documented by NASA.

### Key Improvements

1. **Official API Support**: Now using NASA's officially supported and documented API
2. **Better Error Handling**: Enhanced error messages from NASA's API responses
3. **Additional Fields**: Support for new optional fields:
   - `copyright`: Attribution for copyrighted images
   - `thumbnailUrl`: Thumbnail images for video content
   - `hdurl`: Now properly optional (not all entries have HD versions)

4. **Improved Video Handling**: Better support for video APOD entries with thumbnails

## API Features

### Authentication
The NASA APOD API requires an API key. You can use:
- **DEMO_KEY**: Limited to 30 requests per hour per IP address
- **Personal API Key**: Get a free key at [api.nasa.gov](https://api.nasa.gov) for 1000 requests per hour

### Available Parameters

The official API supports these query parameters:

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `api_key` | string | DEMO_KEY | Your NASA API key |
| `date` | string | today | Date in YYYY-MM-DD format |
| `start_date` | string | - | Start of date range (optional) |
| `end_date` | string | today | End of date range (optional) |
| `count` | int | - | Number of random images (optional) |
| `thumbs` | bool | false | Include video thumbnails |

### Response Fields

| Field | Type | Description |
|-------|------|-------------|
| `date` | string | Date of the APOD |
| `title` | string | Title of the image/video |
| `explanation` | string | Detailed description |
| `url` | string | URL to standard resolution media |
| `hdurl` | string? | URL to high-resolution image (optional) |
| `media_type` | string | "image" or "video" |
| `service_version` | string | API version |
| `copyright` | string? | Copyright holder (optional) |
| `thumbnail_url` | string? | Video thumbnail URL (optional) |

## Code Changes

### Apod.swift

**URL Construction**: The API now uses proper URL query parameters instead of embedding the date in the path:

```swift
// Old approach
let newdate = date.replacingOccurrences(of: "-", with: "")
let url = URL(string: "\(APOD_BASE_URL)\(newdate)")!

// New approach
var components = URLComponents(string: APOD_BASE_URL)!
components.queryItems = [
    URLQueryItem(name: "api_key", value: api_key),
    URLQueryItem(name: "date", value: date)
]
guard let url = components.url else { throw URLError(.badURL) }
```

**Error Handling**: Added proper error handling for NASA API responses:

```swift
if let httpResponse = response as? HTTPURLResponse {
    guard (200...299).contains(httpResponse.statusCode) else {
        if let errorResponse = try? JSONDecoder().decode(ApodErrorResponse.self, from: data) {
            throw ApodError.apiError(errorResponse.msg)
        }
        throw ApodError.httpError(statusCode: httpResponse.statusCode)
    }
}
```

**Optional Fields**: Updated `ApodResponse` to handle optional fields:

```swift
struct ApodResponse: Codable {
    let date: String
    let explanation: String
    let hdurl: String?           // Now optional
    let mediaType: String
    let serviceVersion: String
    let title: String
    let url: String
    let copyright: String?       // New field
    let thumbnailUrl: String?    // New field
    // ...
}
```

### ApodView.swift

**Copyright Display**: Added copyright attribution when available:

```swift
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
```

**HD URL Handling**: Properly handles optional HD URLs:

```swift
let imageURL = showingHD && apodResponse.hdurl != nil ? apodResponse.hdurl! : apodResponse.url
```

**Video Thumbnails**: Displays thumbnails for video content:

```swift
if let thumbnailUrl = apodResponse.thumbnailUrl {
    AsyncImage(url: URL(string: thumbnailUrl)) { image in
        image
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(maxWidth: 400)
            .clipShape(RoundedRectangle(cornerRadius: 12))
    } placeholder: {
        // Placeholder view
    }
}
```

## Getting Your API Key

1. Visit [https://api.nasa.gov](https://api.nasa.gov)
2. Fill out the simple registration form
3. Check your email for the API key
4. Add it to the app through Settings

### Rate Limits

- **DEMO_KEY**: 30 requests per hour per IP
- **Personal Key**: 1,000 requests per hour

## Testing the Changes

1. **With DEMO_KEY** (default):
   ```swift
   await appState.viewModel.fetchTodaysApod(apiKey: "DEMO_KEY")
   ```

2. **With your personal key**:
   - Open Settings in the app
   - Paste your API key
   - The app will automatically use it for all requests

## Error Scenarios

The refactored code handles these errors:

1. **Invalid API Key**: 
   - Error message: "API Error: Invalid API key"
   
2. **Rate Limit Exceeded**:
   - Error message: "API Error: Rate limit exceeded"

3. **Invalid Date**:
   - Error message: "API Error: Date must be between Jun 16, 1995 and [today]"

4. **Network Issues**:
   - Standard URLSession errors with descriptive messages

## Future Enhancement Possibilities

The official API supports additional features you could implement:

1. **Date Range Queries**: Fetch multiple APODs between two dates
   ```swift
   components.queryItems = [
       URLQueryItem(name: "api_key", value: api_key),
       URLQueryItem(name: "start_date", value: "2024-01-01"),
       URLQueryItem(name: "end_date", value: "2024-01-31")
   ]
   ```

2. **Random Images**: Get a random set of APODs
   ```swift
   components.queryItems = [
       URLQueryItem(name: "api_key", value: api_key),
       URLQueryItem(name: "count", value: "10")
   ]
   ```

3. **Video Thumbnails**: Enable thumbnail generation for videos
   ```swift
   URLQueryItem(name: "thumbs", value: "true")
   ```

## Resources

- [Official NASA APOD API Documentation (PDF)](https://api.nasa.gov/assets/files/apod/APOD-APIs-and-RSS-info.pdf)
- [NASA API Portal](https://api.nasa.gov)
- [APOD Website](https://apod.nasa.gov/apod/)
- [API GitHub Repository](https://github.com/nasa/apod-api)

## Official Documentation Reference

According to NASA's official APOD API documentation:

**Endpoint:** `https://api.nasa.gov/planetary/apod`

**Required Parameters:**
- `api_key` - Your NASA API key (default: DEMO_KEY)

**Optional Parameters:**
- `date` - Specific date (YYYY-MM-DD format)
- `start_date` - Start of date range
- `end_date` - End of date range  
- `count` - Number of random images
- `thumbs` - Return thumbnail URLs for videos (true/false)

## Support

If you encounter any issues with the NASA API:
1. Check your API key is valid
2. Verify you haven't exceeded rate limits
3. Review the error messages in the app
4. Visit [api.nasa.gov](https://api.nasa.gov) for API status
5. Consult the [official PDF documentation](https://api.nasa.gov/assets/files/apod/APOD-APIs-and-RSS-info.pdf)

---

**Note**: The DEMO_KEY is suitable for testing and development, but for production use or frequent requests, register for your own free API key.
