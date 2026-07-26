# QMA - Grocery Management App

**QMA** (Grocery Management App) is a Flutter mobile app with a PocketBase backend. It helps you track grocery purchases across different shops, monitor spending against monthly limits, and maintain organized payment records.

## Features

- **Dashboard**: Monthly spending overview, shop count, items purchased, and shops exceeding limits
- **Recent Activity**: Timeline of recent item purchases and payments across all shops
- **Shop Management**: Add/edit/delete shops with configurable monthly spending limits
- **Items Tracking**: Record grocery items with name, price, quantity, category, and purchase date
- **Payment Tracking**: Log payments with amount, method (Cash/Card/Transfer), and date
- **Filtering & Sorting**: Filter by category/payment method; sort by date, name, amount, etc.
- **Monthly Limit Monitoring**: Visual indicators when approaching or exceeding limits
- **Authentication**: Email/password auth via PocketBase
- **Dark Mode**: Supports system theme

## Tech Stack

- **Frontend**: Flutter 3.22+ (Dart 3.4+)
- **Backend**: PocketBase 0.18+ (self-hosted on Railway)
- **State Management**: Provider
- **Package**: `com.devbourheem.QMA`

## Project Structure

```
Q/
│   ├                      # App entry point
│   ├── auth_gate.dart                 # Auth gate / routing
.dart                 # Global state (ChangeNotifier)
│   ├── config.dart                    # App configuration/
│   │   ├── shop.dart                  # Shop model
│   │   ├── item.dart                  # GroceryItem model
│   │   └── payment.dart               # Payment model
│   ├── services/
│   │   └── pocketbase_service.dart    # PocketBase API service
│   ├── screens/
│   │   ├── auth_screen.dart           # Login/Register screen
│   │   ├── home_screen.dart           # Dashboard with stats
│   │   ├── shops_screen.dart          # Shops list
│   │   ├── shop_detail_screen.dart    # Shop detail with tabs
│   │   ├── add_edit_shop_screen.dart  # Add/Edit shop form
│   │   ├── add_item_screen.dart       # Add/Edit item form
│   │   └── add_payment_screen.dart    # Add/Edit payment form
├── pocketbase/
│   ├── collections.json               # Schema definition
│   └── setup.sh                       # Setup script for Railway
├── .env                               # Local config
├── .env.example                       # Config template
└── railway.json                       # Railway deployment (for PocketBase)
```

## Setup: PocketBase Backend

### Option 1: Railway (Recommended)

1. Create a Railway account at [railway.app](https://railway.app)
2. Start a new project → Deploy from GitHub → Use [pocketbase/pocketbase](https://github.com/pocketbase/pocketbase) template
3. Or deploy manually:
   ```bash
   # In Railway dashboard, create New Project → Empty Starter
   # Add a volume mount at /pb_data
   # Set start command: ./pocketbase serve --http=0.0.0.0:8080
   ```
4. Open PocketBase Admin UI at `https://your-app.up.railway.app/_/`
5. Create your admin account
6. Go to Collections → Create collections manually with this schema:

### Option 2: Local Development

1. Download PocketBase from [pocketbase.io](https://pocketbase.io)
2. Run:
   ```bash
   ./pocketbase serve
   ```
3. Open http://127.0.0.1:8090/_/ to create your admin account
4. Create the collections (see schema below)

### PocketBase Collections Schema

#### `shops`
| Field | Type | Required |
|-------|------|----------|
| name | text (plain) | yes |
| monthly_limit | number (≥0) | yes |
| description | text (plain) | no |

#### `items`
| Field | Type | Required |
|-------|------|----------|
| shop | relation → shops | yes |
| name | text (plain) | yes |
| price | number (≥0) | yes |
| quantity | number (≥0, default 1) | no |
| category | text (plain) | no |
| purchased_date | date | yes |
| notes | text (plain) | no |

#### `payments`
| Field | Type | Required |
|-------|------|----------|
| shop | relation → shops | yes |
| amount | number (>0) | yes |
| payment_method | select (Cash, Card, Transfer, Other) | yes |
| payment_date | date | yes |
| note | text (plain) | no |

**API Rules**: All collections should have `@request.auth.id != ''` for list/view/create/update/delete.

## Setup: Flutter App

1. Clone the repo:
   ```bash
   git clone <your-repo-url>
   cd QMA
   ```

2. Configure PocketBase URL:
   Edit `.env` and set your PocketBase URL:
   ```
   POCKETBASE_URL=https://your-app.up.railway.app
   ```

3. Install dependencies:
   ```bash
   flutter pub get
   ```

4. Run:
   ```bash
   flutter run
   ```

5. Build for production:
   ```bash
   flutter build apk --dart-define=POCKETBASE_URL=https://your-app.up.railway.app
   # or for iOS:
   flutter build ios --dart-define=POCKETBASE_URL=https://your-app.up.railway.app
   ```

## Railway Deployment (PocketBase)

The `railway.json` file configures PocketBase deployment:

```json
{
  "deploy": {
    "startCommand": "./pocketbase serve --http=0.0.0.0:8080",
    "healthcheckPath": "/api/health"
  }
}
```

### Environment Variables on Railway
- No special env vars needed for PocketBase itself
- For the Flutter app: pass `POCKETBASE_URL` via `--dart-define`

## Usage

1. **Sign Up/In**: Create an account
2. **Add Shops**: Tap FAB → Add Shop → set name and monthly limit
3. **Tap a Shop**: Opens detail with two tabs:
   - **Items tab**: Add items with name, price, quantity, category
   - **Payments tab**: Log payments with amount and method
4. **Dashboard**: Shows total spent this month, shops over limit, recent activities
5. **Filter/Sort**: Use dropdowns and sort buttons on each list
6. **Edit/Delete**: Use icons on each list tile

## License

MIT
