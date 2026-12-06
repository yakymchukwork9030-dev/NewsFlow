#  # NewsFlow

NewsFlow is a native iOS application for discovering, reading, searching, and saving news articles using NewsAPI.

The project demonstrates modern iOS development practices, MVVM architecture, dependency injection, asynchronous networking, and local data persistence.

## Features

- Latest news headlines
- News search with debounce
- Filtering by seven news categories
- Saving and removing favorite articles
- Persistent favorites using SwiftData
- Pull-to-refresh on all three screens
- Remote pagination for headlines, search, and categories
- Local UI pagination for favorite articles
- In-app article reading
- Loading, empty, and error states
- Duplicate article prevention
- Light and Dark Mode support

## Screenshots

<p align="center">
  <img src="Screenshots/home.png" width="220">
  <img src="Screenshots/search.png" width="220">
  <img src="Screenshots/categories.png" width="220">
</p>

<p align="center">
  <img src="Screenshots/favorites.png" width="220">
  <img src="Screenshots/article.png" width="220">
</p>

## Tech Stack

| Technology | Purpose |
|---|---|
| Swift | Programming language |
| SwiftUI | User interface |
| MVVM | Application architecture |
| Observation | State management |
| URLSession | Networking |
| Async/Await | Asynchronous operations |
| SwiftData | Local data persistence |
| SafariServices | In-app article reading |
| Dependency Injection | Dependency management |
| REST API | Remote data source |
| Git | Version control |

## Architecture

The application follows the MVVM architectural pattern with separated networking, presentation, and persistence layers.

Protocol-based dependency injection reduces coupling between components and allows network services to be replaced with mock implementations for future unit testing.

## Networking

The networking layer uses URLSession and Swift Concurrency.

Key features:

- Centralized endpoint configuration
- JSON decoding using Codable
- Lossy decoding for malformed articles
- HTTP error handling
- Task cancellation
- Protection against outdated network responses
- Pagination and duplicate prevention

## Data Persistence

Favorite articles are stored locally using SwiftData.

Saved articles remain available after restarting the application and can be viewed without an internet connection. Reading original articles requires internet access.

## Requirements

- iOS 17.0 or later
- Xcode 16 or later
- NewsAPI API key

## Installation

1. Clone the repository.
2. Open NewsFlow.xcodeproj in Xcode.
3. Obtain a free API key from https://newsapi.org.
4. Create a Secrets.xcconfig file inside the Configuration directory.
5. Add your API key:

```xcconfig
NEWS_API_KEY = YOUR_API_KEY
```

6. Select an iOS simulator or physical device.
7. Build and run the application.

The API key configuration file is excluded from version control.

## API

NewsAPI — https://newsapi.org

The application uses the following endpoints:

- /v2/top-headlines
- /v2/everything

## Future Improvements

- Unit and integration tests
- Database-level pagination
- Improved image caching
- Extended offline support
- Further accessibility improvements

## Author

Maksym Yakymchuk

