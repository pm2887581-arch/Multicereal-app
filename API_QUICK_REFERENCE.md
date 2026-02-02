# API Quick Reference

## Base URL
```
http://localhost:5000/api
```

## Authentication
All endpoints (except `/auth/register`, `/auth/login`, `/auth/request-otp`, `/auth/verify-otp`) require:
```
Authorization: Bearer <JWT_TOKEN>
```

---

## 🔐 Authentication Endpoints

### Register User
```http
POST /auth/register
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "Password123!",
  "firstName": "John",
  "lastName": "Doe"
}

Response: 201
{
  "token": "eyJ...",
  "user": {
    "id": "uuid",
    "email": "user@example.com"
  }
}
```

### Login
```http
POST /auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "Password123!"
}

Response: 200
{
  "token": "eyJ...",
  "shops": ["shop-id-1", "shop-id-2"]
}
```

### Request OTP
```http
POST /auth/request-otp
Content-Type: application/json

{
  "phone": "+254712345678"
}

Response: 200
{
  "message": "OTP sent to phone",
  "expiresIn": 600
}
```

### Verify OTP
```http
POST /auth/verify-otp
Content-Type: application/json

{
  "phone": "+254712345678",
  "otp": "123456"
}

Response: 200
{
  "token": "eyJ...",
  "user": { "id": "uuid", "email": "..." }
}
```

### Verify Token
```http
POST /auth/verify-token
Authorization: Bearer <TOKEN>

Response: 200
{
  "valid": true,
  "user": { ... }
}
```

---

## 🏪 Shop Management

### Create Shop
```http
POST /shops
Authorization: Bearer <TOKEN>
Content-Type: application/json

{
  "name": "Nairobi Branch",
  "location": "Nairobi, Kenya",
  "phone": "+254712345678",
  "subscription_plan": "starter"
}

Response: 201
{
  "shop": {
    "id": "uuid",
    "name": "Nairobi Branch",
    "subscription_plan": "starter",
    "created_at": "2024-01-01T00:00:00Z"
  }
}
```

### Get Shop Details
```http
GET /shops/{shopId}
Authorization: Bearer <TOKEN>

Response: 200
{
  "shop": { ... },
  "stats": {
    "total_farmers": 45,
    "total_products": 12,
    "total_inventory": 5000
  }
}
```

### List Shop Staff
```http
GET /shops/{shopId}/staff
Authorization: Bearer <TOKEN>

Response: 200
{
  "staff": [
    {
      "id": "uuid",
      "first_name": "John",
      "last_name": "Doe",
      "role": "manager",
      "created_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

---

## 👨‍🌾 Farmer Management

### Register Farmer
```http
POST /farmers/register
Authorization: Bearer <TOKEN>
Content-Type: application/json

{
  "firstName": "John",
  "lastName": "Mwangi",
  "phone": "+254712345670",
  "bankAccount": "10001234567",
  "bankName": "KCB",
  "accountName": "John Mwangi"
}

Response: 201
{
  "farmer": {
    "id": "uuid",
    "firstName": "John",
    "phone": "+254712345670",
    "verified_at": null,
    "created_at": "2024-01-01T00:00:00Z"
  }
}
```

### List Farmers
```http
GET /farmers?limit=50&offset=0
Authorization: Bearer <TOKEN>

Response: 200
{
  "farmers": [
    {
      "id": "uuid",
      "firstName": "John",
      "lastName": "Mwangi",
      "phone": "+254712345670",
      "verified_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

### Get Farmer Details
```http
GET /farmers/{farmerId}
Authorization: Bearer <TOKEN>

Response: 200
{
  "farmer": { ... },
  "history": [
    {
      "id": "uuid",
      "purchase_number": "PUR-12345678",
      "total_amount": 5000,
      "created_at": "2024-01-01T00:00:00Z"
    }
  ],
  "stats": {
    "total_purchases": 12,
    "total_earnings": 125000,
    "avg_purchase": 10416.67
  }
}
```

### Verify Farmer
```http
POST /farmers/{farmerId}/verify
Authorization: Bearer <TOKEN>
Content-Type: application/json

{}

Response: 200
{
  "farmer": {
    "id": "uuid",
    "verified_at": "2024-01-01T12:00:00Z"
  }
}
```

---

## 🛒 Purchases (Farmer Intake)

### Create Purchase
```http
POST /purchases
Authorization: Bearer <TOKEN>
Content-Type: application/json

{
  "shopId": "uuid",
  "farmerId": "uuid",
  "items": [
    {
      "product_variant_id": "uuid",
      "quantity": 100
    }
  ]
}

Response: 201
{
  "message": "Purchase created",
  "purchase": {
    "id": "uuid",
    "purchase_number": "PUR-2024010101",
    "farmer_id": "uuid",
    "total_amount": 5000,
    "status": "pending",
    "created_at": "2024-01-01T00:00:00Z"
  }
}
```

### List Purchases
```http
GET /purchases?shopId=uuid&limit=50&offset=0
Authorization: Bearer <TOKEN>

Response: 200
{
  "purchases": [
    {
      "id": "uuid",
      "purchase_number": "PUR-2024010101",
      "farmer_id": "uuid",
      "total_amount": 5000,
      "status": "completed",
      "created_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

### Get Purchase Details
```http
GET /purchases/{purchaseId}
Authorization: Bearer <TOKEN>

Response: 200
{
  "purchase": { ... },
  "items": [
    {
      "id": "uuid",
      "product_variant_id": "uuid",
      "quantity": 100,
      "price": 50,
      "total": 5000
    }
  ]
}
```

### Complete Purchase
```http
POST /purchases/{purchaseId}/complete
Authorization: Bearer <TOKEN>
Content-Type: application/json

{
  "paymentId": "uuid"
}

Response: 200
{
  "purchase": {
    "id": "uuid",
    "status": "completed"
  }
}
```

---

## 📦 Products & Variants

### Create Product
```http
POST /products
Authorization: Bearer <TOKEN>
Content-Type: application/json

{
  "shopId": "uuid",
  "name": "Maize",
  "category": "Grains",
  "unitOfMeasure": "kg"
}

Response: 201
{
  "product": {
    "id": "uuid",
    "name": "Maize",
    "category": "Grains",
    "created_at": "2024-01-01T00:00:00Z"
  }
}
```

### List Products
```http
GET /products?shopId=uuid
Authorization: Bearer <TOKEN>

Response: 200
{
  "products": [
    {
      "id": "uuid",
      "name": "Maize",
      "category": "Grains",
      "unitOfMeasure": "kg"
    }
  ]
}
```

### Create Product Variant
```http
POST /products/{productId}/variants
Authorization: Bearer <TOKEN>
Content-Type: application/json

{
  "grade": "Grade A",
  "buyingPrice": 50,
  "sellingPrice": 60
}

Response: 201
{
  "variant": {
    "id": "uuid",
    "product_id": "uuid",
    "grade": "Grade A",
    "buying_price": 50,
    "selling_price": 60,
    "created_at": "2024-01-01T00:00:00Z"
  }
}
```

### List Product Variants
```http
GET /products/{productId}/variants
Authorization: Bearer <TOKEN>

Response: 200
{
  "variants": [
    {
      "id": "uuid",
      "grade": "Grade A",
      "buying_price": 50,
      "selling_price": 60
    }
  ]
}
```

---

## 📊 Inventory

### Get Current Stock
```http
GET /inventory?shopId=uuid
Authorization: Bearer <TOKEN>

Response: 200
{
  "inventory": [
    {
      "product_variant_id": "uuid",
      "product_name": "Maize",
      "grade": "Grade A",
      "quantity": 500,
      "unit": "kg",
      "location": "Main Warehouse",
      "last_updated": "2024-01-01T00:00:00Z"
    }
  ]
}
```

### Get Inventory Movements
```http
GET /inventory/movements?shopId=uuid&limit=50
Authorization: Bearer <TOKEN>

Response: 200
{
  "movements": [
    {
      "id": "uuid",
      "product_variant_id": "uuid",
      "type": "IN",
      "quantity": 100,
      "created_by": "uuid",
      "created_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

### Get Low-Stock Alerts
```http
GET /inventory/alerts/low-stock?shopId=uuid
Authorization: Bearer <TOKEN>

Response: 200
{
  "alerts": [
    {
      "product_variant_id": "uuid",
      "product_name": "Maize",
      "current_quantity": 10,
      "reorder_level": 100,
      "status": "low"
    }
  ]
}
```

---

## 🧾 Sales (POS)

### Record Sale
```http
POST /sales
Authorization: Bearer <TOKEN>
Content-Type: application/json

{
  "shopId": "uuid",
  "items": [
    {
      "product_variant_id": "uuid",
      "quantity": 5
    }
  ],
  "customerName": "John Smith",
  "customerPhone": "+254712345678"
}

Response: 201
{
  "message": "Sale recorded",
  "sale": {
    "id": "uuid",
    "sale_number": "SAL-2024010101",
    "total_amount": 300,
    "customer_name": "John Smith",
    "created_at": "2024-01-01T00:00:00Z"
  }
}
```

### List Sales
```http
GET /sales?shopId=uuid&limit=50
Authorization: Bearer <TOKEN>

Response: 200
{
  "sales": [
    {
      "id": "uuid",
      "sale_number": "SAL-2024010101",
      "total_amount": 300,
      "customer_name": "John Smith",
      "created_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

---

## 💳 Payments

### Initiate M-Pesa Payment
```http
POST /payments/mpesa/pay
Authorization: Bearer <TOKEN>
Content-Type: application/json

{
  "shopId": "uuid",
  "farmerId": "uuid",
  "amount": 5000,
  "phone": "+254712345678"
}

Response: 201
{
  "message": "Payment initiated. Please check your phone for M-Pesa prompt.",
  "payment": {
    "id": "uuid",
    "amount": 5000,
    "status": "pending",
    "created_at": "2024-01-01T00:00:00Z"
  }
}
```

### List Payments
```http
GET /payments?shopId=uuid&limit=50
Authorization: Bearer <TOKEN>

Response: 200
{
  "payments": [
    {
      "id": "uuid",
      "farmer_id": "uuid",
      "amount": 5000,
      "payment_method": "mpesa",
      "status": "completed",
      "created_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

### Get Payment Details
```http
GET /payments/{paymentId}
Authorization: Bearer <TOKEN>

Response: 200
{
  "payment": { ... },
  "mpesa": [
    {
      "id": "uuid",
      "phone_number": "+254712345678",
      "amount": 5000,
      "status": "completed",
      "timestamp": "2024-01-01T00:00:00Z"
    }
  ]
}
```

---

## 📈 Reports

### Daily Sales Report
```http
GET /reports/sales/daily?shopId=uuid&startDate=2024-01-01&endDate=2024-01-31
Authorization: Bearer <TOKEN>

Response: 200
{
  "report": "Daily Sales Summary",
  "data": [
    {
      "date": "2024-01-01",
      "revenue": 15000,
      "transaction_count": 12,
      "created_at": "2024-01-01T23:59:59Z"
    }
  ],
  "total_sales": 450000
}
```

### Farmer Performance
```http
GET /reports/farmers/performance?shopId=uuid&limit=50
Authorization: Bearer <TOKEN>

Response: 200
{
  "report": "Farmer Performance",
  "data": [
    {
      "farmer_id": "uuid",
      "farmer_name": "John Mwangi",
      "total_purchases": 12,
      "total_earnings": 125000,
      "avg_purchase_amount": 10416.67,
      "last_purchase_date": "2024-01-01T00:00:00Z"
    }
  ],
  "metrics": {
    "total_farmers": 45,
    "total_earnings": 5625000,
    "avg_earnings": 125000
  }
}
```

### Stock Status Report
```http
GET /reports/inventory/stock-status?shopId=uuid
Authorization: Bearer <TOKEN>

Response: 200
{
  "report": "Stock Status Summary",
  "data": [
    {
      "product_variant_id": "uuid",
      "product_name": "Maize",
      "quantity": 500,
      "days_supply": 45,
      "status": "ok"
    }
  ],
  "alerts": {
    "overstock": 2,
    "lowstock": 5,
    "outofstock": 1
  }
}
```

---

## 🔍 Status Codes Reference

| Code | Meaning | Example |
|------|---------|---------|
| 200 | OK | Successfully retrieved data |
| 201 | Created | Resource created successfully |
| 204 | No Content | Successful deletion |
| 400 | Bad Request | Invalid input data |
| 401 | Unauthorized | Missing/invalid token |
| 403 | Forbidden | Insufficient permissions |
| 404 | Not Found | Resource doesn't exist |
| 409 | Conflict | Unique constraint violation |
| 500 | Server Error | Internal server error |

---

**Last Updated**: 2024  
**API Version**: 2.0  
**Authentication**: JWT Bearer Token
