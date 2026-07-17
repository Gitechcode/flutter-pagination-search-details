# Flutter Connection to API

A Flutter storefront app for **STEM**, **IoT**, and **Hacking Tools** products, demonstrating REST API
integration, category filtering, live search, and product detail navigation.

## Features

- Product listing fetched from a free, no-auth REST API
- Category tabs: **All**, **STEM**, **IoT**, **Hacking Tools**
- Live client-side search by product name/description
- Product detail screen (images, price, rating, tags, reviews)
- Pull-to-refresh
- Dark blue Material theme

## Tech Stack

- Flutter / Dart
- [`http`](https://pub.dev/packages/http) package for networking
- Data source: [Free-Ecommerce-Products-Api](https://github.com/Kolzsticks/Free-Ecommerce-Products-Api)

## Project Structure

```
lib/
  main.dart                    # App entry point, theme
  models/product/               # Product data models
  screens/
    product_screen.dart         # Product list, category filter, search
    product_detail_screen.dart  # Product detail view
```

## Getting Started

1. Install [Flutter](https://docs.flutter.dev/get-started/install) (SDK `^3.11.5` or newer)
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Run on a connected device/emulator:
   ```bash
   flutter run
   ```

## Testing

```bash
flutter test
```
