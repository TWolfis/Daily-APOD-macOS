# NASA APOD API Quick Reference

The app uses NASA's **APOD Basic JSON** API. It needs no API key.

Official documentation: [APOD Feed and API User Guide (PDF)](https://api.nasa.gov/assets/files/apod/APOD-APIs-and-RSS-info.pdf)

## Requests

Base URL: `https://science.nasa.gov/wp-json/wp/v2/apod-basic`

| Need | Request | Returns |
|------|---------|---------|
| Latest APOD | `?per_page=1` | Array with one entry |
| One date | `/140918` (YYMMDD) | One entry |
| Date range | `?date_from=140901&date_to=140930` | Array, newest first |
| Paging | `?page=1&per_page=5` (maximum 25) | Array |

The app uses the first two. It asks for the latest entry instead of today's date because NASA
publishes just after midnight US Eastern time, so "today" may not exist yet in other time zones.

## Response fields

| Field | Notes |
|-------|-------|
| `date` | YYYY-MM-DD |
| `title`, `explanation`, `credit` | May contain HTML tags and entities |
| `media_type` | `image`, `video`, `iframe`, or null |
| `permalink`, `url` | The APOD's **web page**. Unlike in the old API, `url` is not the image |
| `hdurl` | Full-size image, or a video's preview frame |
| `basic_html` | The whole entry as an HTML document |

## Behavior not covered by NASA's guide

Observed in December 2026:

- There is no field for a video's address. It is in an `<iframe>` or `<video>` tag in `basic_html`.
- Some entries, including most from 1995, have a generic `news-thumbnail.png` as `hdurl`. The real
  image is in `basic_html`.
- `copyright` repeats `credit`, even for public-domain images, so the app shows only the credit line.
- Smaller JPEGs are available by replacing `/content/dam/science/` with
  `/dynamicimage/assets/science/` in the image URL and adding `?w=1920&fit=clip`.

## Errors

| Status | `code` | Meaning |
|--------|--------|---------|
| 404 | `apod_basic_not_found` | Nothing published for that date |
| 400 | `rest_invalid_param` | Invalid date code |
