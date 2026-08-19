# Campus Halal Food Mobile Order and Loyalty App

A cross-platform mobile food ordering application targeting university students across Klang Valley, Malaysia, focusing on small campus halal food stalls.

## Team Members

| Member | Role | Responsibilities |
|--------|------|-------------------|
| **LI RUIQIN** | Team Lead + Full Stack Developer | Schedule management, backend API, database design, payment gateway integration, server logic |
| **YU CHENG** (1002579459) | Interface Designer + Frontend Developer | App wireframes, UI design, visual style, Flutter mobile pages development |
| **ZHANG YANBIN** | QA Tester + Documentation Specialist | System testing, bug tracking, document formatting, presentation slides, demo video |

## Project Structure

```
campus-food-app/
├── backend/                # Node.js + Express + SQLite REST API server
│   ├── server.js           # Express server with 19 API routes
│   ├── database.js         # SQLite database schema & seed data
│   ├── package.json        # Backend dependencies
│   └── campus_food.db      # SQLite database (auto-generated on first run)
├── prototype/              # Web-based interactive prototype (HTML/CSS/JS)
│   └── index.html          # Connected to backend API, with offline fallback
├── flutter/                # Complete Flutter source code
│   ├── pubspec.yaml        # Dependencies (http, shared_preferences, provider)
│   ├── lib/
│   │   ├── main.dart       # App entry point
│   │   ├── models/         # 6 data models (food, stall, order, user, coupon, cart)
│   │   ├── services/       # 7 services (api, auth, firestore, payment, notification, location, firebase)
│   │   ├── providers/      # 3 state providers (auth, cart, order)
│   │   ├── screens/        # 17 screens (student + merchant)
│   │   ├── widgets/        # 6 reusable widgets
│   │   └── utils/          # Constants & theme
├── docs/                   # Documentation
│   ├── requirements.html   # Software Requirements Specification (SRS)
│   ├── report.html         # Final project report
│   ├── firebase-setup-guide.html
│   ├── ide-setup-guide.html
│   └── demo-guide.html
├── slides/                 # Presentation slides (HTML deck)
│   └── index.html          # 15-slide presentation
└── README.md               # This file
```

## Quick Start

### 1. Start the Backend Server
```bash
cd backend
npm install
npm start
```
Server runs at http://localhost:3000. Database auto-initializes with seed data on first run.

Default accounts:
- **Student**: username `student`, password `123456`
- **Merchant**: username `merchant`, password `123456`

### 2. View the Interactive Prototype
Open `prototype/index.html` in any modern browser. The prototype connects to the backend API automatically. If the backend is running, all data is live; if not, it falls back to built-in demo data.

### 3. Run the Flutter App
```bash
cd flutter
flutter pub get
flutter run
```
The Flutter app connects to the backend API at `http://10.0.2.2:3000/api` (Android emulator). For iOS simulator, change the baseUrl in `lib/services/api_service.dart` to `http://localhost:3000/api`.

### 4. View Documentation
- Requirements: Open `docs/requirements.html` in browser
- Project Report: Open `docs/report.html` in browser

### 5. View Presentation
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
| Mobile Frontend | Flutter (Android & iOS) |
| Web Prototype | HTML5 + CSS3 + JavaScript |
| Backend API | Node.js + Express |
| Database | SQLite |
| Authentication | JWT (JSON Web Token) + bcryptjs |
| Payment | FPX + DuitNow QR (Touch n Go, GrabPay) |
| State Management | Provider |

## API Endpoints

### Authentication
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/auth/login` | User login (returns JWT) |
| POST | `/api/auth/register` | User registration |
| GET | `/api/auth/profile` | Get current user (requires Bearer token) |

### Student
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/categories` | All food categories |
| GET | `/api/stalls` | All stalls (optional `?category=`) |
| GET | `/api/stalls/:id` | Single stall details |
| GET | `/api/stalls/:id/foods` | Foods by stall |
| GET | `/api/foods` | All foods (optional `?category=`, `?search=`, `?popular=true`) |
| GET | `/api/foods/:id` | Single food details |
| GET | `/api/coupons` | All coupons |
| POST | `/api/orders` | Create order |
| GET | `/api/orders` | User's orders |
| PATCH | `/api/orders/:id/status` | Update order status |
| GET | `/api/rewards` | User points & redeemable items |

### Merchant
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/merchant/orders` | All orders (optional `?status=`) |
| GET | `/api/merchant/dashboard` | Dashboard stats |
| GET | `/api/merchant/sales` | 7-day sales data |
| GET | `/api/merchant/top-selling` | Top-selling items |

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
