# Little Tools

A lightweight Flutter web app with a few everyday developer utilities:

- Encode and decode UTF-8 text with Base64.
- Encode and decode URL components.
- Parse a URL or query string into its parts and query parameters.
- Generate QR codes from text or URLs, with error-correction level, colors, and PNG download.
- Convert between JSON and YAML.
- Convert between JSON and TOML.
- Convert Unix timestamps (seconds or milliseconds) to dates and dates to timestamps.
- Calculate the number of calendar days between dates or seconds between times.
- Calculate the percent change between two numbers.

All conversions run locally in your browser.

## Run locally

```sh
flutter run -d chrome
```

## Build for the web

```sh
flutter build web
```

## Deploy to GitHub Pages

Push to `main` to build and deploy the app. In the repository settings, set
**Pages** → **Build and deployment** → **Source** to **GitHub Actions**.
