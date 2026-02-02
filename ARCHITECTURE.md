# Architecture Documentation

## System Overview

The Cereal Sales Management System is a full-stack web application designed for managing agricultural commodity (cereal) sales across multiple locations with 100+ independent shops.

### Key Architectural Principles

1. **Multi-Tenant Isolation**: Complete data isolation between shops using PostgreSQL Row-Level Security (RLS)
2. **Stateless API**: RESTful API with JWT authentication, no session state
3. **Database-Driven Logic**: Triggers and views in database for consistency
4. **Scalability**: Horizontal scaling support through connection pooling and load balancing
5. **Security First**: Encrypted data, audit trails, role-based access control

## Technology Stack

### Backend
- **Runtime**: Node.js 14+
- **Framework**: Express.js
- **Database**: PostgreSQL 12+
- **Authentication**: JWT (JSON Web Tokens) + OTP
- **Session Management**: Stateless (JWT)

### Frontend (To Be Redesigned)
- **Framework**: React.js
- **State Management**: Redux or Context API
- **UI Library**: Material-UI or Tailwind CSS
- **Offline Support**: ServiceWorker + IndexedDB
- **Build Tool**: Webpack or Vite

### Integrations
- **Payments**: Safaricom M-Pesa API
- **SMS**: Twilio or Africa's Talking
- **File Storage**: AWS S3 (optional)
- **Analytics**: Custom materialized views

## Database Architecture

### Schema Layers

#### 1. Tenant & User Management
```
shops                    - Multi-tenant container
├── id (UUID)          - Unique identifier
├── owner_id           - Owner reference
└── subscription_plan  - Starter/Professional/Enterprise

auth_users             - Authentication
├── id (UUID)
├── email (unique per system)
├── password (bcrypt hash)
└── role (admin/user)

profiles               - User profiles (shop-specific)
├── id (UUID)
├── auth_user_id      - FK to auth_users
├── shop_id           - FK to shops (RLS enabled)
├── role (owner/manager/cashier/viewer)
└── permissions (JSONB)
```

#### 2. Agricultural Data
```
farmers                - Farmer master data
├── id (UUID)
├── shop_id           - FK to shops
├── phone (unique per shop)
├── bank_account      - Encrypted
├── verified_at       - Null until verified

products             - Cereal products
├── id (UUID)
├── shop_id
├── category
├── unit_of_measure

product_variants     - Grades & pricing
├── id (UUID)
├── product_id
├── grade/packaging
├── buying_price
└── selling_price
```

#### 3. Transaction Tables
```
purchases            - Farmer intake
├── id (UUID)
├── purchase_number   - Shop-unique ID
├── farmer_id
├── total_amount      - Auto-calculated
├── status (pending/completed)
└── created_at

purchase_items       - Individual items
├── id (UUID)
├── purchase_id
├── product_variant_id
└── quantity

sales                - Retail/wholesale
├── id (UUID)
├── sale_number       - Shop-unique ID
├── customer_name
├── total_amount      - Auto-calculated
└── created_at

sale_items           - Individual items
├── id (UUID)
├── sale_id
├── product_variant_id
└── quantity
```

#### 4. Inventory
```
inventory            - Current stock
├── id (UUID)
├── product_variant_id
├── quantity          - Auto-updated via triggers
└── location_id

inventory_movements  - Audit trail
├── id (UUID)
├── inventory_id
├── type (IN/OUT/ADJUSTMENT/SPOILAGE)
├── quantity
├── created_by
└── created_at
```

#### 5. Payments
```
payments             - Payment records
├── id (UUID)
├── farmer_id OR customer_id
├── amount
├── payment_method (mpesa/cash/credit)
├── status (pending/processing/completed/failed)
└── created_at

mpesa_transactions   - M-Pesa integration
├── id (UUID)
├── payment_id
├── phone_number
├── amount
├── status
└── timestamp
```

#### 6. Operations
```
audit_logs           - All changes
├── id (UUID)
├── entity_type      - Table name
├── entity_id        - Record ID
├── action          - INSERT/UPDATE/DELETE
├── changes         - JSONB diff
├── user_id
└── created_at

sms_logs             - SMS sending
├── id (UUID)
├── recipient_phone
├── message
├── status
├── provider
└── created_at
```

### Materialized Views

```sql
daily_sales_summary
├── shop_id
├── date
├── revenue
├── transaction_count
└── created_at (refresh time)

farmer_performance
├── shop_id
├── farmer_id
├── total_purchases
├── total_earnings
├── avg_purchase_amount
└── last_purchase_date

stock_status_summary
├── shop_id
├── product_variant_id
├── quantity
├── days_supply
├── reorder_level
└── status (ok/low/out)
```

### Database Functions

#### Automatic Inventory Updates
```sql
update_inventory_on_purchase()
- Triggered on purchase completion
- Adds stock automatically
- Records inventory movement

update_inventory_on_sale()
- Triggered on sale completion
- Deducts stock automatically
- Records inventory movement

update_farmer_earnings()
- Triggered on payment completion
- Accumulates farmer earnings
- Used for performance metrics
```

### Row-Level Security (RLS) Policies

All tables have RLS enabled to enforce shop isolation:

```sql
-- Users can only see/modify data from their shop
CREATE POLICY shop_isolation ON purchases
  USING (shop_id = current_user_shop_id())
  WITH CHECK (shop_id = current_user_shop_id());
```

## API Architecture

### Request Flow

```
Client Request
    ↓
Express Middleware (CORS, JSON parsing)
    ↓
Route Handler
    ↓
Authentication Middleware (JWT verification)
    ↓
Authorization Check (RLS via database)
    ↓
Business Logic (async/await)
    ↓
Database Query (with RLS enforcement)
    ↓
Response/Error Handler
    ↓
Client Response
```

### Authentication Flow

#### Registration
```
User Input (email, password)
    ↓
Hash Password (bcryptjs)
    ↓
Create auth_user record
    ↓
Return JWT token + shop list
```

#### Login
```
User Input (email, password)
    ↓
Query auth_user
    ↓
Verify Password (bcryptjs)
    ↓
Query associated shops via profiles
    ↓
Create JWT token (user_id, shops array)
    ↓
Return token + shops
```

#### OTP Verification
```
Request OTP (phone)
    ↓
Generate 6-digit code
    ↓
Send via SMS (Twilio/Africa's Talking)
    ↓
Store in database with 10-min expiration
    ↓
Client submits OTP
    ↓
Verify code + expiration
    ↓
Return JWT token
```

### JWT Token Structure

```json
{
  "userId": "uuid",
  "email": "farmer@example.com",
  "shops": ["shop-id-1", "shop-id-2"],
  "role": "owner",
  "permissions": ["read:all", "write:all"],
  "iat": 1234567890,
  "exp": 1234654290
}
```

## Workflow Examples

### Farmer Intake Workflow

```
1. REGISTRATION
   - Farmer registers with phone number
   - Provide bank account details
   - Owner/Manager verifies farmer

2. WEIGHING & GRADING
   - Farmer arrives with cereal
   - Record weight
   - Inspect and assign grade
   - System queries price for grade

3. PURCHASE CREATION
   - Create purchase record
   - Add items (qty × grade)
   - System calculates total (qty × variant.buying_price)
   - Trigger: Auto-update inventory
   - Create payment record (auto-created)

4. PAYMENT PROCESSING
   - Initiate M-Pesa STK push
   - Farmer enters M-Pesa PIN
   - Safaricom callback confirms payment
   - Payment status → completed
   - Trigger: Update farmer earnings

5. RECEIPT
   - Print/email receipt
   - Show farmer payment confirmation
   - Record complete
```

### Retail Sale Workflow

```
1. CUSTOMER ARRIVES
   - Cashier opens POS
   - Select shop/location

2. ITEM SELECTION
   - Add item (product + variant)
   - Enter quantity
   - System shows price
   - Add more items

3. PAYMENT
   - Calculate total
   - Select payment method (cash/M-Pesa/credit)
   - Process payment

4. INVENTORY UPDATE
   - Trigger: Auto-deduct from inventory
   - Record movement
   - Check low-stock alerts

5. RECEIPT
   - Generate receipt
   - Email to customer (optional)
   - Mark sale complete
```

## Scaling Architecture

### Horizontal Scaling

```
Load Balancer (nginx/HAProxy)
    ├── API Instance 1 (Pool 1: 20 connections)
    ├── API Instance 2 (Pool 2: 20 connections)
    ├── API Instance 3 (Pool 3: 20 connections)
    └── API Instance N (Pool N: 20 connections)
            ↓
        PostgreSQL Master
            ├── Read Replica 1
            ├── Read Replica 2
            └── Read Replica N
```

### Connection Pooling

Each API instance maintains a PostgreSQL connection pool:
- **Max connections**: 20 per instance
- **Idle timeout**: 30 seconds
- **Connection timeout**: 2 seconds

### Database Optimization

1. **Indexes** on frequently queried columns:
   - `shops(id)`
   - `purchases(shop_id, created_at)`
   - `farmers(shop_id, phone)`
   - `sales(shop_id, created_at)`
   - `inventory(product_variant_id, shop_id)`

2. **Materialized Views** refresh schedule:
   - Daily at 2 AM (low activity)
   - On-demand via API endpoint
   - Concurrent refresh (non-blocking)

3. **Partitioning** for large tables:
   - `purchases` partitioned by year
   - `sales` partitioned by year
   - `audit_logs` partitioned by month

## Security Architecture

### Data Protection

```
Encryption at Rest
├── PostgreSQL pgcrypto extension
├── Sensitive fields (bank_account, phone)
└── Master key in environment variable

Encryption in Transit
├── HTTPS/TLS 1.2+
├── All API communication encrypted
└── Certificate pinning (recommended)
```

### Authentication & Authorization

```
JWT Token
├── Issued on login/registration
├── 24-hour expiration
├── Signature with HS256 algorithm
└── Verified on every request

Role-Based Access Control
├── admin - Full system access
├── owner - Full shop access
├── manager - Most shop features
├── cashier - Sales only
└── viewer - Read-only

Database RLS
└── Enforced at database level (cannot be bypassed by app)
```

### Audit Trail

Every change is logged:
```sql
INSERT INTO audit_logs
(entity_type, entity_id, action, changes, user_id, created_at)
VALUES (...);
```

## Deployment Architecture

### Development
```
Developer Machine
├── Node.js + npm
├── PostgreSQL (local)
├── Express server (localhost:5000)
└── Environment: development
```

### Staging
```
Staging Server
├── Docker Compose
├── PostgreSQL 14
├── Express API (port 5000)
├── Nginx reverse proxy
└── Environment: staging
```

### Production
```
Kubernetes Cluster
├── API Replicas (3+)
├── PostgreSQL StatefulSet
├── Persistent Volumes
├── Ingress Controller
├── Service Mesh (optional)
└── Environment: production
```

## Error Handling

### HTTP Status Codes

```
200 - Success
201 - Created
204 - No Content
400 - Bad Request (validation error)
401 - Unauthorized (no/invalid token)
403 - Forbidden (no permission)
404 - Not Found
409 - Conflict (unique constraint)
500 - Server Error
503 - Service Unavailable
```

### Error Response Format

```json
{
  "error": "Descriptive error message",
  "code": "ERROR_CODE",
  "details": {}
}
```

## Performance Metrics

### Target Performance

- **API Response Time**: < 200ms (p95)
- **Database Query Time**: < 50ms (p95)
- **Throughput**: 1000+ req/s
- **Availability**: 99.9%
- **Uptime**: 99.5% monthly

### Monitoring

```
Prometheus Metrics
├── http_request_duration_seconds
├── database_query_duration_seconds
├── active_connections
├── error_rate
└── cache_hit_ratio
```

---

**Document Version**: 2.0  
**Last Updated**: 2024  
**Architecture Review**: Quarterly
