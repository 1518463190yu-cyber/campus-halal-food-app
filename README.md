# Campus Halal Food Mobile Order and Loyalty App

A cross-platform mobile food ordering application targeting university students across Klang Valley, Malaysia, focusing on small campus halal food stalls.

## Team Members

| Member | Role | Responsibilities |
|--------|------|-------------------|
| **LI RUIQIN** | Team Lead + Full Stack Developer | Schedule management, Firebase configuration, database construction, payment gateway API integration, server logic |
| **YU CHENG** (1002579459) | Interface Designer + Frontend Developer | App wireframes, Figma UI interface, visual style, Flutter mobile pages development |
| **ZHANG YANBIN** | QA Tester + Documentation Specialist | System testing, bug tracking, document formatting, presentation slides, demo video |

## Project Structure

```
campus-food-app/
├── prototype/              # Web-based interactive prototype (HTML/CSS/JS)
│   └── index.html          # Open in browser to demo the app
├── flutter/                # Complete Flutter source code (42 files)
│   ├── pubspec.yaml        # Dependencies configuration
│   ├── lib/
│   │   ├── main.dart       # App entry point
│   │   ├── firebase_options.dart  # Firebase platform config
│   │   ├── models/         # 6 data models (food, stall, order, user, coupon, cart)
│   │   ├── services/       # 6 services (firebase, auth, firestore, payment, notification, location)
│   │   ├── providers/      # 3 state providers (auth, cart, order)
│   │   ├── screens/        # 17 screens (student + merchant)
│   │   ├── widgets/        # 6 reusable widgets
│   │   └── utils/          # Constants & theme
├── docs/                   # Documentation
│   ├── requirements.html   # Software Requirements Specification (SRS)
│   └── report.html         # Final project report
├── slides/                 # Presentation slides (HTML deck)
│   └── index.html          # 15-slide presentation
└── README.md              # This file
```

## Quick Start

### 1. View the Interactive Prototype
Open `prototype/index.html` in any modern browser. The prototype simulates both the student and merchant app experiences with full interactivity.

### 2. Run the Flutter App
```bash
cd flutter
flutter pub get
flutter run
```

### 3. View Documentation
- Requirements: Open `docs/requirements.html` in browser
- Project Report: Open `docs/report.html` in browser

### 4. View Presentation
Open `slides/index.html` in browser. Use arrow keys to navigate, `F` for fullscreen.

## Core Features

### Student App
- **Food Catalog**: Browse campus halal food stalls, category filtering, keyword search
- **Mobile Payment**: FPX bank transfer, Touch n Go QR, GrabPay e-wallet
- **Order Tracking**: Real-time order status, push notifications, pickup code generation
- **Loyalty Program**: Membership tiers (Bronze/Platinum), points earning & redemption
- **Location Coupons**: Auto-display nearby campus stall offers based on GPS
- **Social Sharing**: Share meal deals via WhatsApp & Instagram

### Merchant App
- **Dashboard**: Today's orders, revenue overview, pending count
- **Order Management**: Accept, prepare, ready status flow with real-time updates
- **Sales Statistics**: Daily/weekly/monthly charts, top-selling items, peak hours

## Technology Stack

| Component | Technology |
|-----------|-----------|
| Frontend | Flutter (Android & iOS) |
| Backend | Firebase Cloud Services |
| Database | Cloud Firestore (real-time) |
| Authentication | Firebase Auth |
| Push Notification | Firebase Cloud Messaging (FCM) |
| Payment | FPX + DuitNow QR (Touch n Go, GrabPay) |
| Location | Google Maps API |
| State Management | Provider |

## Color Theme
- **Primary**: `#0B8457` (Halal Green)
- **Accent**: `#F5A623` (Warm Orange)
- **Background**: `#F5F6F8` (Light Gray)

## Project Timeline

| Week | Phase | Deliverable |
|------|-------|-------------|
| Week 9 | Planning & UI/UX Design | Requirement document + UI prototype |
| Week 10 | Core Development | Operable APP demo + payment test |
| Week 11 | Testing & Optimization | Beta test version + bug report |
| Week 12 | Final Revision & Demo | Final APP + report + presentation |

## Target Market
- **Location**: Klang Valley, Malaysia (Kuala Lumpur & Selangor)
- **Students**: University undergraduates aged 18-25
- **Merchants**: Small-scale campus halal food stall operators
- **Campuses**: UM, UKM, UPM, USM, UiTM, Sunway, Taylor's, APU
