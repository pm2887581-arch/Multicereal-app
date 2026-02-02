# Testing Guide

Complete testing strategy for the Cereal Sales Management System.

## Test Structure

```
tests/
├── e2e/                    # End-to-End tests (Cypress)
│   ├── auth.cy.js
│   ├── farmer-intake.cy.js
│   ├── pos-sales.cy.js
│   ├── payments.cy.js
│   └── inventory.cy.js
├── api/                    # API tests (Jest + Supertest)
│   ├── auth.test.js
│   ├── farmers.test.js
│   ├── purchases.test.js
│   ├── sales.test.js
│   ├── payments.test.js
│   └── reports.test.js
├── unit/                   # Unit tests (Jest)
│   ├── models/
│   ├── utils/
│   └── services/
├── fixtures/               # Test data
│   ├── farmers.json
│   ├── products.json
│   └── purchases.json
└── setup.js               # Test configuration
```

## Unit Tests

### Setup

```bash
npm install --save-dev jest supertest
```

### Example: Authentication Tests

```javascript
// tests/api/auth.test.js
const request = require('supertest');
const app = require('../../server/app');
const { Pool } = require('pg');

describe('Authentication API', () => {
  let pool;

  beforeAll(async () => {
    // Setup test database
    process.env.DATABASE_URL = 'postgresql://test:test@localhost/cereal_sales_test';
    pool = new Pool({ connectionString: process.env.DATABASE_URL });
  });

  afterEach(async () => {
    // Clean up after each test
    await pool.query('TRUNCATE auth_users, profiles RESTART IDENTITY CASCADE');
  });

  afterAll(async () => {
    await pool.end();
  });

  describe('POST /api/auth/register', () => {
    it('should register a new user', async () => {
      const res = await request(app)
        .post('/api/auth/register')
        .send({
          email: 'test@example.com',
          password: 'Password123!',
          firstName: 'Test',
          lastName: 'User'
        });

      expect(res.statusCode).toBe(201);
      expect(res.body).toHaveProperty('token');
      expect(res.body.user.email).toBe('test@example.com');
    });

    it('should fail with duplicate email', async () => {
      // Create first user
      await request(app)
        .post('/api/auth/register')
        .send({
          email: 'duplicate@example.com',
          password: 'Password123!'
        });

      // Try to create second user with same email
      const res = await request(app)
        .post('/api/auth/register')
        .send({
          email: 'duplicate@example.com',
          password: 'Password456!'
        });

      expect(res.statusCode).toBe(409);
      expect(res.body.error).toContain('already exists');
    });

    it('should validate password strength', async () => {
      const res = await request(app)
        .post('/api/auth/register')
        .send({
          email: 'weak@example.com',
          password: '123'
        });

      expect(res.statusCode).toBe(400);
      expect(res.body.error).toContain('password');
    });
  });

  describe('POST /api/auth/login', () => {
    beforeEach(async () => {
      await request(app)
        .post('/api/auth/register')
        .send({
          email: 'user@example.com',
          password: 'Password123!'
        });
    });

    it('should login with correct credentials', async () => {
      const res = await request(app)
        .post('/api/auth/login')
        .send({
          email: 'user@example.com',
          password: 'Password123!'
        });

      expect(res.statusCode).toBe(200);
      expect(res.body).toHaveProperty('token');
      expect(res.body.token).toMatch(/^eyJ/); // JWT format
    });

    it('should fail with wrong password', async () => {
      const res = await request(app)
        .post('/api/auth/login')
        .send({
          email: 'user@example.com',
          password: 'WrongPassword123!'
        });

      expect(res.statusCode).toBe(401);
      expect(res.body.error).toContain('Invalid credentials');
    });
  });

  describe('POST /api/auth/verify-token', () => {
    it('should verify valid token', async () => {
      // Register and get token
      const registerRes = await request(app)
        .post('/api/auth/register')
        .send({
          email: 'verify@example.com',
          password: 'Password123!'
        });

      const token = registerRes.body.token;

      // Verify token
      const res = await request(app)
        .post('/api/auth/verify-token')
        .set('Authorization', `Bearer ${token}`);

      expect(res.statusCode).toBe(200);
      expect(res.body.valid).toBe(true);
    });

    it('should reject invalid token', async () => {
      const res = await request(app)
        .post('/api/auth/verify-token')
        .set('Authorization', 'Bearer invalid.token.here');

      expect(res.statusCode).toBe(403);
    });
  });
});
```

### Example: Farmer Management Tests

```javascript
// tests/api/farmers.test.js
const request = require('supertest');
const app = require('../../server/app');

describe('Farmer Management API', () => {
  let token;
  let shopId;

  beforeAll(async () => {
    // Create user and get token
    const res = await request(app)
      .post('/api/auth/register')
      .send({
        email: 'manager@example.com',
        password: 'Password123!'
      });
    token = res.body.token;
  });

  describe('POST /api/farmers/register', () => {
    it('should register a new farmer', async () => {
      const res = await request(app)
        .post('/api/farmers/register')
        .set('Authorization', `Bearer ${token}`)
        .send({
          firstName: 'John',
          lastName: 'Doe',
          phone: '+254712345678',
          bankAccount: '12345678',
          bankName: 'KCB',
          accountName: 'John Doe'
        });

      expect(res.statusCode).toBe(201);
      expect(res.body.farmer.phone).toBe('+254712345678');
      expect(res.body.farmer.verified_at).toBeNull();
    });

    it('should reject duplicate phone number per shop', async () => {
      const farmerData = {
        firstName: 'Jane',
        lastName: 'Smith',
        phone: '+254787654321',
        bankAccount: '87654321',
        bankName: 'Equity',
        accountName: 'Jane Smith'
      };

      // First farmer
      await request(app)
        .post('/api/farmers/register')
        .set('Authorization', `Bearer ${token}`)
        .send(farmerData);

      // Second farmer with same phone
      const res = await request(app)
        .post('/api/farmers/register')
        .set('Authorization', `Bearer ${token}`)
        .send(farmerData);

      expect(res.statusCode).toBe(409);
    });
  });

  describe('GET /api/farmers', () => {
    it('should list farmers with pagination', async () => {
      const res = await request(app)
        .get('/api/farmers?limit=10&offset=0')
        .set('Authorization', `Bearer ${token}`);

      expect(res.statusCode).toBe(200);
      expect(Array.isArray(res.body.farmers)).toBe(true);
      expect(res.body.farmers[0]).toHaveProperty('id');
      expect(res.body.farmers[0]).toHaveProperty('phone');
    });
  });

  describe('GET /api/farmers/:farmerId', () => {
    it('should get farmer details with purchase history', async () => {
      // Create a farmer first
      const farmerRes = await request(app)
        .post('/api/farmers/register')
        .set('Authorization', `Bearer ${token}`)
        .send({
          firstName: 'Test',
          lastName: 'Farmer',
          phone: '+254700000001',
          bankAccount: '11111111'
        });

      const farmerId = farmerRes.body.farmer.id;

      const res = await request(app)
        .get(`/api/farmers/${farmerId}`)
        .set('Authorization', `Bearer ${token}`);

      expect(res.statusCode).toBe(200);
      expect(res.body.farmer.id).toBe(farmerId);
      expect(res.body).toHaveProperty('history');
      expect(Array.isArray(res.body.history)).toBe(true);
    });
  });
});
```

### Example: Purchase/Farmer Intake Tests

```javascript
// tests/api/purchases.test.js
const request = require('supertest');
const app = require('../../server/app');

describe('Purchase Management API', () => {
  let token;
  let farmerId;
  let productId;

  beforeAll(async () => {
    // Setup: register user, create farmer, create product
    const authRes = await request(app)
      .post('/api/auth/register')
      .send({ email: 'purchaser@example.com', password: 'Pass123!' });
    
    token = authRes.body.token;

    const farmerRes = await request(app)
      .post('/api/farmers/register')
      .set('Authorization', `Bearer ${token}`)
      .send({
        firstName: 'Supplier',
        lastName: 'Farmer',
        phone: '+254711111111',
        bankAccount: '99999999'
      });
    
    farmerId = farmerRes.body.farmer.id;

    const productRes = await request(app)
      .post('/api/products')
      .set('Authorization', `Bearer ${token}`)
      .send({
        name: 'Maize',
        category: 'Grains',
        unitOfMeasure: 'kg'
      });
    
    productId = productRes.body.product.id;

    // Create variant
    await request(app)
      .post(`/api/products/${productId}/variants`)
      .set('Authorization', `Bearer ${token}`)
      .send({
        grade: 'Grade A',
        buyingPrice: 50,
        sellingPrice: 60
      });
  });

  describe('POST /api/purchases', () => {
    it('should create a purchase with auto-inventory update', async () => {
      const res = await request(app)
        .post('/api/purchases')
        .set('Authorization', `Bearer ${token}`)
        .send({
          farmerId: farmerId,
          items: [
            {
              product_variant_id: '...', // variant ID
              quantity: 100
            }
          ]
        });

      expect(res.statusCode).toBe(201);
      expect(res.body.purchase).toHaveProperty('id');
      expect(res.body.purchase.total_amount).toBe(5000); // 100 * 50
      expect(res.body.purchase.status).toBe('pending');
    });

    it('should create automatic payment record', async () => {
      const purchaseRes = await request(app)
        .post('/api/purchases')
        .set('Authorization', `Bearer ${token}`)
        .send({
          farmerId: farmerId,
          items: [{ product_variant_id: '...', quantity: 50 }]
        });

      const purchaseId = purchaseRes.body.purchase.id;

      // Check payment was auto-created
      const res = await request(app)
        .get(`/api/payments?purchaseId=${purchaseId}`)
        .set('Authorization', `Bearer ${token}`);

      expect(res.body.payments.length).toBeGreaterThan(0);
      expect(res.body.payments[0].status).toBe('pending');
    });
  });

  describe('POST /api/purchases/:purchaseId/complete', () => {
    it('should mark purchase as completed', async () => {
      // Create purchase
      const createRes = await request(app)
        .post('/api/purchases')
        .set('Authorization', `Bearer ${token}`)
        .send({
          farmerId: farmerId,
          items: [{ product_variant_id: '...', quantity: 25 }]
        });

      const purchaseId = createRes.body.purchase.id;

      // Complete it
      const res = await request(app)
        .post(`/api/purchases/${purchaseId}/complete`)
        .set('Authorization', `Bearer ${token}`)
        .send({ paymentId: '...' });

      expect(res.statusCode).toBe(200);
      expect(res.body.purchase.status).toBe('completed');
    });
  });
});
```

## E2E Tests (Cypress)

### Setup

```bash
npm install --save-dev cypress
npx cypress open
```

### Example: Farmer Intake E2E Test

```javascript
// tests/e2e/farmer-intake.cy.js

describe('Complete Farmer Intake Workflow', () => {
  beforeEach(() => {
    cy.visit('http://localhost:3000');
    // Login
    cy.get('input[name="email"]').type('manager@example.com');
    cy.get('input[name="password"]').type('Password123!');
    cy.get('button[type="submit"]').click();
    cy.contains('Dashboard').should('be.visible');
  });

  it('should complete a purchase from farmer registration to payment', () => {
    // 1. Register farmer
    cy.contains('Farmers').click();
    cy.contains('Register Farmer').click();
    
    cy.get('input[name="firstName"]').type('John');
    cy.get('input[name="lastName"]').type('Farmer');
    cy.get('input[name="phone"]').type('+254712345678');
    cy.get('input[name="bankAccount"]').type('12345678');
    cy.get('select[name="bankName"]').select('KCB');
    
    cy.get('button[type="submit"]').click();
    cy.contains('Farmer registered successfully').should('be.visible');

    // 2. Create purchase
    cy.contains('New Purchase').click();
    cy.get('input[name="farmerPhone"]').type('+254712345678');
    
    // Add items
    cy.get('select[name="product"]').select('Maize');
    cy.get('input[name="weight"]').type('100');
    cy.get('select[name="grade"]').select('Grade A');
    cy.get('button[name="addItem"]').click();

    // Verify auto-calculated price
    cy.contains('Total: KES 5,000').should('be.visible');

    cy.get('button[name="submitPurchase"]').click();
    cy.contains('Purchase created').should('be.visible');

    // 3. Verify payment created
    cy.contains('Payments').click();
    cy.contains('KES 5,000').should('be.visible');
    cy.contains('Pending').should('be.visible');

    // 4. Verify inventory updated
    cy.contains('Inventory').click();
    cy.contains('Maize Grade A').should('be.visible');
    cy.contains('100 kg').should('be.visible');
  });

  it('should show low-stock alerts', () => {
    cy.contains('Inventory').click();
    cy.contains('Alerts').click();
    
    // Create a low-stock scenario and verify alert appears
    cy.contains('Low Stock Items').should('be.visible');
  });
});
```

### Example: POS Sales E2E Test

```javascript
// tests/e2e/pos-sales.cy.js

describe('POS Sales Workflow', () => {
  beforeEach(() => {
    cy.visit('http://localhost:3000/pos');
    // Assume already logged in
  });

  it('should record a complete sale', () => {
    // Start new sale
    cy.get('button[name="newSale"]').click();
    
    // Add items
    cy.get('input[name="search"]').type('Maize');
    cy.contains('Maize Grade A').click();
    cy.get('input[name="quantity"]').clear().type('5');
    cy.get('button[name="addToCart"]').click();

    // Verify cart
    cy.contains('5 x Maize Grade A').should('be.visible');
    cy.contains('Total: KES 300').should('be.visible');

    // Enter customer info
    cy.get('input[name="customerName"]').type('John Smith');
    cy.get('input[name="customerPhone"]').type('+254712345678');

    // Process payment
    cy.get('select[name="paymentMethod"]').select('M-Pesa');
    cy.get('button[name="completeSale"]').click();

    // Verify success
    cy.contains('Sale completed').should('be.visible');
    cy.get('button[name="printReceipt"]').should('be.visible');

    // Verify inventory updated
    cy.visit('http://localhost:3000/inventory');
    cy.contains('95 kg').should('be.visible'); // 100 - 5
  });
});
```

## Test Execution

### Run All Tests

```bash
npm test
```

### Run Specific Test Suite

```bash
npm test -- tests/api/auth.test.js
```

### Run with Coverage

```bash
npm test -- --coverage
```

### Coverage Targets

- **Statements**: 80%
- **Branches**: 75%
- **Functions**: 80%
- **Lines**: 80%

## Continuous Integration

### GitHub Actions Workflow

```yaml
# .github/workflows/test.yml
name: Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    
    services:
      postgres:
        image: postgres:14
        env:
          POSTGRES_DB: cereal_sales_test
          POSTGRES_PASSWORD: test
        options: >-
          --health-cmd pg_isready
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5
        ports:
          - 5432:5432

    steps:
    - uses: actions/checkout@v2
    
    - name: Setup Node
      uses: actions/setup-node@v2
      with:
        node-version: '16'
    
    - name: Install dependencies
      run: npm install
    
    - name: Initialize database
      run: npm run db:init
      env:
        DATABASE_URL: postgresql://postgres:test@localhost:5432/cereal_sales_test
    
    - name: Run unit tests
      run: npm test
      env:
        DATABASE_URL: postgresql://postgres:test@localhost:5432/cereal_sales_test
    
    - name: Run E2E tests
      run: npm run test:e2e
    
    - name: Upload coverage
      uses: codecov/codecov-action@v2
```

## Test Data Fixtures

### Farmers Fixture

```json
// tests/fixtures/farmers.json
[
  {
    "firstName": "John",
    "lastName": "Mwangi",
    "phone": "+254712345670",
    "bankAccount": "10001234567",
    "bankName": "KCB",
    "accountName": "John Mwangi"
  },
  {
    "firstName": "Mary",
    "lastName": "Omondi",
    "phone": "+254787654321",
    "bankAccount": "20002345678",
    "bankName": "Equity",
    "accountName": "Mary Omondi"
  }
]
```

---

**Test Strategy**: BDD + TDD  
**Target Coverage**: 85%  
**CI/CD**: GitHub Actions  
**Last Updated**: 2024
