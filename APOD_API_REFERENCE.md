# NASA APOD API Quick Reference

**Official Documentation:** [NASA APOD API PDF](https://api.nasa.gov/assets/files/apod/APOD-APIs-and-RSS-info.pdf)

## Base URL
```
https://api.nasa.gov/planetary/apod
```

**This is the official NASA APOD API endpoint as documented by NASA.**

## Example Requests

### Get Today's APOD
```
GET https://api.nasa.gov/planetary/apod?api_key=DEMO_KEY
```

### Get APOD for Specific Date
```
GET https://api.nasa.gov/planetary/apod?api_key=DEMO_KEY&date=2024-01-15
```

### Get Date Range (Multiple APODs)
```
GET https://api.nasa.gov/planetary/apod?api_key=DEMO_KEY&start_date=2024-01-01&end_date=2024-01-07
```

### Get Random APODs
```
GET https://api.nasa.gov/planetary/apod?api_key=DEMO_KEY&count=5
```

### Get Video APOD with Thumbnail
```
GET https://api.nasa.gov/planetary/apod?api_key=DEMO_KEY&thumbs=true
```

## Example Response (Image)

```json
{
  "copyright": "Jeff Dai",
  "date": "2024-01-15",
  "explanation": "Have you ever seen a halo around the Moon? Such 22 degree rings...",
  "hdurl": "https://apod.nasa.gov/apod/image/2401/MoonHalo_Dai_2000.jpg",
  "media_type": "image",
  "service_version": "v1",
  "title": "A Lunar Halo over Italy",
  "url": "https://apod.nasa.gov/apod/image/2401/MoonHalo_Dai_960.jpg"
}
```

## Example Response (Video)

```json
{
  "date": "2024-01-10",
  "explanation": "Why would the sky glow like a giant repeating rainbow?...",
  "media_type": "video",
  "service_version": "v1",
  "title": "Aurora Shimmer Over Icelandic Divide",
  "thumbnail_url": "https://img.youtube.com/vi/VIDEO_ID/0.jpg",
  "url": "https://www.youtube.com/embed/VIDEO_ID?rel=0"
}
```

## Response Fields

| Field | Always Present | Type | Description |
|-------|----------------|------|-------------|
| `date` | ✅ | string | YYYY-MM-DD format |
| `title` | ✅ | string | Title of the APOD |
| `explanation` | ✅ | string | Description/explanation text |
| `url` | ✅ | string | URL to media (image or video) |
| `media_type` | ✅ | string | Either "image" or "video" |
| `service_version` | ✅ | string | API version (e.g., "v1") |
| `copyright` | ❌ | string | Present only for copyrighted images |
| `hdurl` | ❌ | string | Present only for images with HD version |
| `thumbnail_url` | ❌ | string | Present for videos when `thumbs=true` |

## API Limits

| Key Type | Requests per Hour |
|----------|-------------------|
| DEMO_KEY | 30 per IP address |
| Registered Key | 1,000 |

## Error Responses

### Invalid API Key
```json
{
  "error": {
    "code": "API_KEY_INVALID",
    "message": "An invalid api_key was supplied. Get one at https://api.nasa.gov"
  },
  "msg": "Invalid API key"
}
```

### Rate Limit Exceeded
```json
{
  "error": {
    "code": "OVER_RATE_LIMIT",
    "message": "You have exceeded your rate limit. Try again later or contact us..."
  },
  "msg": "Rate limit exceeded"
}
```

### Invalid Date
```json
{
  "msg": "Date must be between Jun 16, 1995 and Jan 15, 2024.",
  "service_version": "v1"
}
```

## Swift Implementation Example

```swift
func fetchAPOD(date: String, apiKey: String) async throws -> ApodResponse {
    var components = URLComponents(string: "https://api.nasa.gov/planetary/apod")!
    components.queryItems = [
        URLQueryItem(name: "api_key", value: apiKey),
        URLQueryItem(name: "date", value: date)
    ]
    
    guard let url = components.url else {
        throw URLError(.badURL)
    }
    
    let (data, response) = try await URLSession.shared.data(from: url)
    
    if let httpResponse = response as? HTTPURLResponse,
       !(200...299).contains(httpResponse.statusCode) {
        // Handle error
        throw ApodError.httpError(statusCode: httpResponse.statusCode)
    }
    
    return try JSONDecoder().decode(ApodResponse.self, from: data)
}
```

## Tips

1. **Always check `media_type`** before assuming `hdurl` exists
2. **Cache responses** to minimize API calls
3. **Handle optional fields** properly in Swift with optional unwrapping
4. **Use date validation** - APOD started on June 16, 1995
5. **Register for your own key** for production apps

## Get Your API Key

Visit: [https://api.nasa.gov](https://api.nasa.gov)

Fill out a simple form with:
- First Name
- Last Name  
- Email Address

You'll receive your API key instantly via email!
