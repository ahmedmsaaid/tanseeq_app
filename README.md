# Tanseeq — University Admission Predictor

A Flutter app that helps Egyptian high-school graduates see which faculties they can realistically get into. Enter a score and section, and the app predicts acceptance using previous years' minimum admission scores.

**Live demo:** https://tanseeq-app-jet.vercel.app
**API:** [tanseeqBackEnd](https://github.com/ahmedmsaaid/tanseeqBackEnd)

## Features

- **Predict:** acceptance chances per faculty for a given score and section (science, maths, literary)
- **Explore:** browse faculties by university, city and category, with details and career paths
- **Compare:** put faculties side by side
- Works on mobile and as a web build

## Structure

```
lib/
├── core/        # API endpoints, theme, prediction helper, local fallback data
└── features/
    ├── home/
    ├── prediction/
    ├── explore/
    ├── compare/
    └── developer/
```

Deliberately small: `http` for networking and plain Flutter state, no state-management package. The interesting part is the full-stack loop — the API it talks to is mine as well.

## Running it

```bash
flutter pub get
flutter run -d chrome
```
