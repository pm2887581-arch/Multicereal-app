# Cereal Sales Management System

A comprehensive, enterprise-grade management system for agricultural commodity (cereal) sales, designed for 100+ retail and wholesale shops across multiple locations.

## 🎯 Features

### Farmer Management
- Farmer registration with verified bank details
- Purchase history tracking
- Performance analytics (volume, earnings, payment status)
- Weight capture and quality grading
- Automatic farmer earnings calculation

### Purchase Management (Farmer Intake)
- Multi-item purchase creation
- Automatic quality grading
- Real-time inventory updates via database triggers
- Automatic payment creation after weighing
- Purchase status tracking (pending → completed)

### Inventory Management
- Real-time stock tracking across multiple locations
- Automatic inventory deduction on sale
- Low-stock alerts
- Inventory movement audit trail
- Spoilage tracking
- Reorder level management

### POS (Point of Sale)
- Retail and wholesale sales recording
- Multi-item transactions
- Receipt generation
- Sales history with customer tracking
- Real-time inventory sync

### Payments & M-Pesa Integration
- Instant farmer payout processing
- M-Pesa STK push integration
- Payment status tracking (pending, processing, completed, failed)
- Payment reconciliation
- Transaction history and audit logs

### Analytics & Reporting
- Daily sales summaries
- Farmer performance metrics
- Stock status reports
- Revenue analytics
- Inventory movement reports
- PDF export (planned)

### Multi-Tenant Architecture
- 100+ independent shops
- Subscription-based access control (Starter, Professional, Enterprise)
- Shop-level data isolation via PostgreSQL RLS
- Per-shop staff management and roles

### Security & Compliance
- JWT-based authentication
- Email + OTP login
- Role-based access control (Owner, Manager, Cashier, Viewer)
- Database-level row-level security
- Comprehensive audit logging
- Encrypted sensitive data

## 🗄️ Database Schema

### Core Entities
- **shops** - Multi-tenant shop management
- **auth_users** - User authentication
- **profiles** - User roles and permissions
- **farmers** - Farmer information and details
- **products** - Cereal products
- **product_variants** - Grade/packaging/pricing variants

### Transaction Tables
- **purchases** - Farmer intake purchases
- **purchase_items** - Individual items in purchases
- **sales** - Retail/wholesale sales
- **sale_items** - Individual items in sales
- **inventory** - Stock levels
- **inventory_movements** - Stock movement audit trail

### Integrations
- **payments** - Payment records
- **mpesa_transactions** - M-Pesa transaction details
- **sms_logs** - SMS notification logs
- **audit_logs** - System audit trail

### Analytics
- **daily_sales_summary** - Materialized view for daily sales
- **farmer_performance** - Materialized view for farmer metrics
- **stock_status_summary** - Materialized view for inventory status

## 🚀 Quick Start

### Prerequisites
- Node.js 14+
- PostgreSQL 12+
- M-Pesa API credentials (optional)
- Twilio or similar SMS provider (optional)

### Installation

1. **Clone and install dependencies:**
```bash
cd pwa-prototype
npm install
```

2. **Configure environment:**
```bash
cp server/.env.example server/.env
# Edit server/.env with your settings
```

3. **Initialize database:**
```bash
node scripts/init-db.js
```

4. **Start the server:**
```bash
npm start
```

Server runs on `http://localhost:5000`

## 📚 API Documentation

### Authentication
```
POST   /api/auth/register          - Register new user
POST   /api/auth/login             - Email/password login
POST   /api/auth/request-otp       - Request OTP
POST   /api/auth/verify-otp        - Verify OTP and get token
POST   /api/auth/verify-token      - Verify JWT token
```

### Shops
```
POST   /api/shops                  - Create new shop
GET    /api/shops/:shopId          - Get shop details
GET    /api/shops/:shopId/staff    - List shop staff
POST   /api/shops/:shopId/subscription - Update subscription
```

### Farmers
```
POST   /api/farmers/register       - Register farmer
GET    /api/farmers                - List farmers
GET    /api/farmers/:farmerId      - Get farmer details
GET    /api/farmers/:farmerId/history - Purchase history
POST   /api/farmers/:farmerId/verify - Verify farmer
```

### Purchases (Farmer Intake)
```
POST   /api/purchases              - Create purchase
GET    /api/purchases              - List purchases
GET    /api/purchases/:purchaseId  - Get purchase details
POST   /api/purchases/:purchaseId/complete - Mark as completed
```

### Products
```
POST   /api/products               - Create product
GET    /api/products               - List products
POST   /api/products/:productId/variants - Create variant
GET    /api/products/:productId/variants - List variants
```

### Inventory
```
GET    /api/inventory              - Get current stock
GET    /api/inventory/movements    - Audit trail
GET    /api/inventory/alerts/low-stock - Low stock alerts
```

### Sales
```
POST   /api/sales                  - Record sale
GET    /api/sales                  - List sales
```

### Payments
```
POST   /api/payments/mpesa/pay     - Initiate M-Pesa payment
POST   /api/payments/mpesa/callback - M-Pesa webhook
GET    /api/payments               - Payment history
GET    /api/payments/:paymentId    - Payment details
```

### Reports
```
POST   /api/reports/refresh        - Refresh materialized views
GET    /api/reports/sales/daily    - Daily sales report
GET    /api/reports/farmers/performance - Farmer metrics
GET    /api/reports/inventory/stock-status - Stock report
GET    /api/reports/revenue/summary - Revenue analytics
GET    /api/reports/purchases/summary - Purchase summary
```

## 🔧 Configuration

### Environment Variables

```env
# Server
NODE_ENV=production
PORT=5000
JWT_SECRET=your-secret-key

# Database
DATABASE_URL=postgresql://user:pass@localhost/cereal_sales

# CORS
CORS_ORIGINS=https://yourapp.com,https://admin.yourapp.com

# Admin (initial setup)
ADMIN_EMAIL=admin@cerealpos.com
ADMIN_PASSWORD=Admin@123456

# M-Pesa (Safaricom)
MPESA_ENABLED=true
MPESA_CONSUMER_KEY=your-key
MPESA_CONSUMER_SECRET=your-secret
MPESA_PASSKEY=your-passkey
MPESA_SHORTCODE=123456
MPESA_CALLBACK_URL=https://api.yourapp.com/api/payments/mpesa/callback

# SMS Provider (Twilio)
SMS_PROVIDER=twilio
TWILIO_ACCOUNT_SID=your-sid
TWILIO_AUTH_TOKEN=your-token
TWILIO_PHONE_NUMBER=+1234567890

# AWS (for file uploads)
AWS_REGION=us-east-1
AWS_ACCESS_KEY_ID=your-key
AWS_SECRET_ACCESS_KEY=your-secret
AWS_S3_BUCKET=your-bucket

# Subscription Plans
STARTER_PRICE=2999
STARTER_SHOPS=1
STARTER_USERS=2
PROFESSIONAL_PRICE=9999
PROFESSIONAL_SHOPS=5
PROFESSIONAL_USERS=10
ENTERPRISE_PRICE=contact_sales
ENTERPRISE_SHOPS=unlimited
ENTERPRISE_USERS=unlimited
```

## 📱 Workflow Examples

### Farmer Intake (Purchase)
1. Farmer arrives with cereal
2. Weigh and record weight
3. Inspect and assign quality grade
4. System calculates payment (weight × grade price)
5. Create payment record
6. Process M-Pesa payment to farmer
7. Update inventory automatically
8. Generate receipt

### Retail Sale
1. Customer selects items
2. Record each item with variant (grade/packaging)
3. System calculates total
4. Process payment (cash/M-Pesa/credit)
5. Inventory auto-updates
6. Generate receipt

### Inventory Check
1. View current stock for all variants
2. Check low-stock alerts
3. Review movement history
4. Plan restocking

## 🔒 Security

- **Authentication**: JWT tokens with 24h expiration
- **OTP**: 6-digit codes, 10-minute expiration
- **Database**: PostgreSQL Row-Level Security (RLS) prevents cross-shop data access
- **Audit**: All changes logged with user, timestamp, and action
- **Encryption**: Sensitive data (bank details) encrypted at rest
- **Rate Limiting**: API rate limits per user/shop

## 🚢 Deployment

### Docker
```dockerfile
FROM node:16-alpine
WORKDIR /app
COPY . .
RUN npm install --production
EXPOSE 5000
CMD ["npm", "start"]
```

### Environment-Specific Deployments
- **Development**: `http://localhost:5000`
- **Staging**: `https://api-staging.yourapp.com`
- **Production**: `https://api.yourapp.com`

### Database Migrations
Automated via `init-db.js` script on deployment.

## 📊 Performance Considerations

- Materialized views refresh every 5 minutes
- Inventory auto-updated via database triggers (no app logic needed)
- Connection pooling (max 20 connections)
- Indexed queries on frequently used fields (shop_id, farmer_id, created_at)
- RLS policies prevent unnecessary data retrieval

## 🛠️ Development

### Project Structure
```
pwa-prototype/
├── database/
│   ├── schema.sql          # PostgreSQL schema
│   └── migrations/
│       └── 001_initial_schema.sql
├── server/
│   ├── app.js              # Main API server
│   ├── .env.example        # Environment template
│   └── routes/
│       ├── auth.js         # Authentication
│       ├── shops.js        # Shop management
│       ├── farmers.js      # Farmer intake
│       ├── purchases.js    # Purchase workflow
│       ├── products.js     # Product management
│       ├── inventory.js    # Inventory tracking
│       ├── sales.js        # POS sales
│       ├── payments.js     # M-Pesa payments
│       └── reports.js      # Analytics
├── scripts/
│   └── init-db.js          # Database initialization
├── tests/                  # E2E tests (Cypress)
└── package.json
```

### Testing

```bash
# Run E2E tests
npm run test:e2e

# Run API tests
npm run test:api

# Check coverage
npm run test:coverage
```

## 🤝 Contributing

1. Create feature branch
2. Make changes
3. Run tests
4. Submit pull request

## 📄 License

Proprietary - Multi Cereal Sales

## 📞 Support

- Email: support@cerealpos.com
- Phone: +254 (7xx) xxx xxxx
- Docs: https://docs.cerealpos.com

---

**Version**: 2.0.0 (Enterprise Edition)  
**Last Updated**: 2024  
**Status**: Production Ready
