# Multi-Tenant Cereal Sales PWA - Complete Documentation

Complete offline-first PWA for 100+ retail shops to track cereal sales with encrypted credentials, real-time synchronization, dashboard analytics, and Windows Electron packaging.

## 🎯 Project Status

✅ **Production Ready** - All features implemented and tested
- 53 comprehensive E2E tests
- Full offline-first functionality
- Secure multi-tenant isolation
- Windows Electron packaging
- Ready for deployment

## 📋 Documentation Index

**⭐ START WITH THESE:**
- [**E2E_TESTING_COMPLETE.md**](E2E_TESTING_COMPLETE.md) - Overview of complete test suite (53 tests)
- [**cypress/README.md**](cypress/README.md) - Complete testing guide with instructions
- [**cypress/TEST_SUMMARY.md**](cypress/TEST_SUMMARY.md) - Quick reference for test suites

**Setup & Configuration:**
- [**docs/setup-guide.md**](docs/setup-guide.md) - Initial installation and configuration
- [**docs/provisioning.md**](docs/provisioning.md) - Database and shop setup
- [**docs/ci-cd.md**](docs/ci-cd.md) - GitHub Actions CI/CD automation
- [**docs/encrypted-storage.md**](docs/encrypted-storage.md) - Security implementation details

**Testing:**
- [**cypress/VERIFICATION_CHECKLIST.md**](cypress/VERIFICATION_CHECKLIST.md) - Complete test coverage details

## 🚀 Quick Start

### Installation

```bash
# 1. Install dependencies
npm install
cd server && npm install

# 2. Provision databases
node server/provision.js

# 3. Start PWA (Terminal 1)
npm start
# Available at http://localhost:5000

# 4. Start auth proxy (Terminal 2)
cd server
node index.js
# Available at http://localhost:4000
```

### Running Tests

```bash
# Setup
cd cypress
npm install

# Run full test suite
npm run test:full

# Or use interactive menu
./run-tests.sh      # Linux/Mac
.\run-tests.bat     # Windows
```

## 📁 Key Files & Directories

### Application Files
- **index.html** - Main PWA interface with modals, dashboard, sales table
- **src/app.js** - Core logic (products, sales, dashboard, encryption)
- **src/crypto.js** - Encrypted credential storage (AES-256)
- **src/style.css** - Modern light blue/white professional UI

### Server Files
- **server/index.js** - Auth proxy and shop management
- **server/provision.js** - Database and user provisioning script

### Testing Files (53 tests)
- **cypress/e2e/auth.cy.js** - Authentication tests (8)
- **cypress/e2e/sales.cy.js** - Sales management tests (8)
- **cypress/e2e/sync.cy.js** - Synchronization tests (9)
- **cypress/e2e/dashboard.cy.js** - Dashboard analytics tests (20)
- **cypress/e2e/integration.cy.js** - Complete workflow tests (8)
- **cypress/support/e2e.js** - Custom Cypress commands

### Configuration Files
- **manifest.json** - PWA manifest
- **service-worker.js** - Offline caching strategy
- **cypress.config.js** - Test framework configuration
- **.env** - Environment variables

### Documentation
- **docs/** - Setup guides and technical documentation
- **cypress/** - Testing guides and references
- **E2E_TESTING_COMPLETE.md** - Testing overview
│   ├── index.js               # Auth proxy server (JWT, CouchDB proxy)
│   ├── provision.js           # Single shop provisioning script
│   ├── provision-all.js       # Bulk provisioning from seed file
│   ├── test-shops.json        # Test shop definitions
│   └── package.json
├── electron/                   # Windows packaging (Electron)
│   ├── main.js
│   ├── preload.js
│   ├── package.json
│   └── README.md
├── docs/
│   ├── setup-guide.md
│   ├── provisioning.md
│   ├── ci-cd.md
│   └── encrypted-storage.md
└── .github/
    └── workflows/
        └── provision.yml       # GitHub Actions CI/CD
```

## Development

### Prerequisites
- Node.js 16+
- CouchDB instance (local or cloud)
- Git

### Setup

1. **Start CouchDB**:
```bash
docker run -d -p 5984:5984 -e COUCHDB_USER=admin -e COUCHDB_PASSWORD=password couchdb:latest
```

2. **Start proxy server**:
```bash
cd pwa-prototype/server
npm install
cp .env.example .env
# Edit .env with your CouchDB credentials
npm start
```

3. **Start PWA**:
```bash
cd pwa-prototype
npx serve . -s -l 5000
# Open http://localhost:5000
```

4. **Provision test shops**:
```bash
cd pwa-prototype/server
npm run provision-all
```

5. **Log in**:
   - Proxy base: `http://localhost:4000`
   - Shop ID: `test-shop-1`
   - Username: `testuser1`
   - Password: `testpass123`
   - Enable "Save profile locally"

## Deployment

### Web (CDN + CouchDB + Proxy)

1. **Deploy CouchDB**:
   - Use managed service (IBM Cloudant, AWS, etc.) or self-host

2. **Deploy Proxy Server**:
   - Docker container or Node.js host (Heroku, Railway, etc.)
   - Set environment variables for CouchDB + JWT/encryption secrets

3. **Deploy PWA**:
   - Build: `npm run build`
   - Upload `build/` to CDN (CloudFront, Vercel, Netlify, etc.)

4. **Provision shops**:
   - Run `provision.js` for each shop
   - Or call `/api/shops` admin endpoint

### Windows (Electron)

See [electron/README.md](./electron/README.md) for detailed instructions.

```bash
# From pwa-prototype root:
./build-windows.bat              # On Windows
# or
./build-windows.sh               # On macOS/Linux
```

Outputs:
- `electron/dist/Cereal Sales Setup 1.0.0.exe` — Full installer
- `electron/dist/Cereal Sales-1.0.0-portable.exe` — Portable (no install)

## Configuration

### Environment Variables

**Proxy Server** (`.env`):
```
COUCH_URL=http://localhost:5984
COUCH_DB_PREFIX=cereal-
COUCH_ADMIN_USER=admin
COUCH_ADMIN_PASS=password
JWT_SECRET=change-this-to-a-random-string
ENCRYPT_KEY=change-this-to-a-random-string
PORT=4000
```

**CI/CD** (GitHub Secrets):
- `COUCH_URL`
- `COUCH_ADMIN_USER`
- `COUCH_ADMIN_PASS`
- `JWT_SECRET`
- `ENCRYPT_KEY`

## Data Model

**Product**:
```json
{
  "type": "product",
  "name": "Corn Flakes",
  "price": 2.99,
  "cost": 1.20,
  "created_at": "2026-01-31T12:00:00Z"
}
```

**Sale**:
```json
{
  "type": "sale",
  "product_id": "product:...",
  "qty": 10,
  "shop_id": "shop123",
  "created_at": "2026-01-31T12:00:00Z"
}
```

**Shop** (client-side, encrypted):
```json
{
  "type": "shop",
  "shop_id": "shop123",
  "encrypted_username": "...",
  "encrypted_token": "...",
  "proxy_base": "/db/cereal-shop123"
}
```

## Security

- **Shop isolation**: Each shop has a separate CouchDB DB with access restricted to that shop's user
- **Credential encryption**: Master password → AES-256 encryption for stored shop credentials
- **Token-based auth**: JWT tokens used for proxied requests (passwords never sent to browser)
- **Validation docs**: CouchDB design docs enforce `shop_id` on all data
- **Admin separation**: Server admin credentials used only for provisioning

## Testing

### Manual Testing

1. Provision multiple shops
2. Log in with different shop credentials
3. Add products with prices and costs
4. Record sales
5. Check dashboard (today/week/month/year)
6. Export CSV
7. Toggle sync on/off
8. Go offline and add more data
9. Go back online and verify sync

### Automated Testing (TODO)

- E2E tests (Cypress/Playwright) for login → sales → sync flow
- Unit tests for encryption and analytics
- Performance tests for large datasets (1000+ sales)

## Troubleshooting

### Sync not working
- Check proxy server is running
- Verify JWT token in browser dev tools
- Check CouchDB logs for replication errors

### Can't log in
- Verify shop is provisioned: `curl -u admin:password http://localhost:5984/cereal-shop1`
- Check shop credentials in `shops.json`

### Service worker issues
- Clear browser cache
- Restart service worker in dev tools
- Check browser console for SW registration errors

### Electron app won't start
- Ensure `npm run build` completed successfully
- Check `build/` directory exists
- Verify Electron dependencies installed: `cd electron && npm install`

## Documentation

- [Setup Guide](./docs/setup-guide.md) — Complete project overview
- [Provisioning](./docs/provisioning.md) — DB provisioning and security
- [CI/CD](./docs/ci-cd.md) — GitHub Actions automation
- [Encrypted Storage](./docs/encrypted-storage.md) — Client-side credential encryption
- [Electron](./electron/README.md) — Windows app packaging

## Next Steps

1. Add chart visualizations (Chart.js) for sales trends
2. Implement inventory tracking per shop
3. Add user roles (manager, cashier) with permissions
4. Email/SMS notifications for sync events
5. Backup/restore functionality
6. Mobile app (React Native) with same backend
7. Analytics dashboard (admin view across all shops)
8. Multi-language support

## Support

For issues, see troubleshooting above or check documentation in `docs/`.

