# Getting Started with E2E Tests - Quick Checklist

## 📋 Pre-Flight Checklist

Before running tests, ensure all requirements are met:

### ✅ System Requirements
- [ ] Node.js 16+ installed (`node --version`)
- [ ] npm 8+ installed (`npm --version`)
- [ ] Git installed (if cloning repository)
- [ ] 500MB+ disk space for node_modules
- [ ] Admin access (may be needed for ports)

### ✅ Services Running
- [ ] PWA running on http://localhost:5000
  ```bash
  npm start  # From project root
  ```
- [ ] Auth proxy running on http://localhost:4000
  ```bash
  cd server && node index.js
  ```
- [ ] CouchDB running on http://localhost:5984
  ```bash
  docker run -d -p 5984:5984 couchdb:latest
  # Or use local CouchDB installation
  ```

### ✅ Database Setup
- [ ] Database provisioned
  ```bash
  cd server && node provision.js
  ```
- [ ] Test shops created (test-shop-1, test-shop-2)
- [ ] Test users provisioned
- [ ] CouchDB accessible via browser

## 🚀 Getting Started (5 Minutes)

### Step 1: Install Test Dependencies (1 minute)
```bash
cd cypress
npm install
```
✅ You should see: "added X packages"

### Step 2: Verify All Services Are Running (1 minute)
```bash
# Check PWA
curl http://localhost:5000

# Check Auth Proxy
curl http://localhost:4000

# Check CouchDB
curl http://localhost:5984
```
✅ All should return successful responses

### Step 3: Run a Sample Test (3 minutes)
```bash
# Run auth tests only (quick test)
npm run test:auth
```
✅ Should see 8 tests passing in ~12 seconds

## 📖 Documentation Reading Path

### Beginner (New to project)
1. **Start**: [E2E_TESTING_COMPLETE.md](E2E_TESTING_COMPLETE.md) - 10 min read
   - Overview of what's being tested
   - High-level test structure
   - Quick start instructions

2. **Next**: [cypress/README.md](cypress/README.md) - 15 min read
   - How to run tests
   - Custom command reference
   - Troubleshooting guide

3. **Reference**: [cypress/TEST_SUMMARY.md](cypress/TEST_SUMMARY.md) - As needed
   - Quick test reference
   - Performance baselines
   - Command cheat sheet

### Intermediate (Writing new tests)
1. [cypress/README.md](cypress/README.md) - Adding New Tests section
2. [cypress/e2e/auth.cy.js](cypress/e2e/auth.cy.js) - Example test file
3. [cypress/support/e2e.js](cypress/support/e2e.js) - Custom commands

### Advanced (Deep dive)
1. [cypress/VERIFICATION_CHECKLIST.md](cypress/VERIFICATION_CHECKLIST.md)
2. Individual test files in [cypress/e2e/](cypress/e2e/)
3. [TEST_CASES_LIST.md](TEST_CASES_LIST.md) - All 53 test cases

## 🎮 Running Tests - Quick Reference

### First Time
```bash
cd cypress
npm install
npm run test:full    # Run everything
```

### Daily Development
```bash
cd cypress
npm run test         # Interactive mode (recommended)
```

### CI/CD / Before Commit
```bash
cd cypress
npm run test:headless
```

### Debugging Specific Test
```bash
cd cypress
npx cypress run --spec "cypress/e2e/auth.cy.js"
```

### Interactive Menu
```bash
cd cypress
./run-tests.sh       # Linux/Mac
.\run-tests.bat      # Windows
```

## ✅ Verification Checklist

After setup, verify everything works:

### Test 1: Can I start tests?
```bash
cd cypress
npm run test:auth
```
- [ ] Tests launch without errors
- [ ] 8 tests run
- [ ] Tests complete in ~12 seconds

### Test 2: Are all services accessible?
```bash
# From cypress directory
npx cypress open
# Click on auth.cy.js and run
# Should see browser automation
```
- [ ] Browser opens with PWA app
- [ ] App responds to test interactions
- [ ] No "connection refused" errors

### Test 3: Can I see test output?
```bash
npm run test:headless
```
- [ ] Tests run in terminal
- [ ] Clear pass/fail output
- [ ] Summary at end shows results

## 🔍 Troubleshooting Quick Guide

### Problem: "Cannot find module 'cypress'"
**Solution:**
```bash
cd cypress
npm install
```

### Problem: "Connection refused localhost:5000"
**Solution:**
```bash
# Make sure PWA is running in another terminal
npm start  # From project root
```

### Problem: "CouchDB connection error"
**Solution:**
```bash
# Start CouchDB (Docker)
docker run -d -p 5984:5984 couchdb:latest

# Or provision
cd server && node provision.js
```

### Problem: "Tests fail with 'Cannot find element'"
**Solution:**
```bash
# Clear local data and reload
# In cypress directory, run:
npm run test
# Then use cy.clearLocalData() in tests
```

### Problem: "Sync tests timeout"
**Solution:**
- Check CouchDB is running
- Verify replication is enabled
- Increase timeout in test if needed

## 📊 Expected Results

### Auth Tests (8 tests, ~12 seconds)
```
✓ Master password modal appears on startup
✓ Password mismatch is rejected
✓ Short passwords are rejected
✓ Can skip master password setup
✓ Shop login with proxy credentials
✓ Credentials are encrypted and saved
✓ Saved profiles display correctly
✓ Profiles can be loaded for auto-login

8 passing
```

### Sales Tests (8 tests, ~18 seconds)
```
✓ Add product with price and cost
✓ Add multiple products
✓ Products populate select dropdown
✓ Record single sale
✓ Record multiple sales
✓ Dashboard updates on sales recording
✓ Profit calculation is accurate
✓ Handle zero-margin products

8 passing
```

### Sync Tests (9 tests, ~25 seconds)
```
✓ Sync status displays
✓ Toggle sync on/off
✓ Record sales while offline
✓ Offline indicator shows when sync disabled
✓ Sales persist during offline period
✓ Sync when toggled back online
✓ Handle sync conflicts gracefully
✓ Update stats after sync
✓ Recover from sync errors

9 passing
```

### Dashboard Tests (20 tests, ~18 seconds)
```
✓ Dashboard displays on login
✓ Update stats when sales recorded
✓ Filter by TODAY period
✓ Filter by WEEK period
✓ Filter by MONTH period
✓ Filter by YEAR period
✓ Sales table with correct columns
✓ Show product name in sales table
✓ Show cost per unit in sales table
✓ Show date in sales table
✓ Show quantity in sales table
✓ Show profit in sales table
✓ Color code profit (green for positive)
✓ Handle multiple products in dashboard
✓ Calculate total revenue correctly
✓ Calculate total profit correctly
✓ Export to CSV
✓ Clear sales period filter when switching
✓ Display empty state when no sales
✓ Format currency values correctly

20 passing
```

### Integration Tests (8 tests, ~35 seconds)
```
✓ Execute full auth→sales→sync workflow
✓ Handle credential persistence across sessions
✓ Handle shop switching
✓ Handle data export
✓ Maintain data integrity through sync cycles
✓ Handle concurrent product and sales operations
✓ Handle profile switching
✓ Handle rapid sync transitions

8 passing
```

## 🎯 Next Steps After Setup

### Option 1: Just Run Tests
```bash
cd cypress
npm run test:full
```
All 53 tests should pass in ~110 seconds.

### Option 2: Learn & Explore
1. Read [E2E_TESTING_COMPLETE.md](E2E_TESTING_COMPLETE.md)
2. Run `npm run test` to open interactive UI
3. Click through individual tests
4. Read test code in [cypress/e2e/](cypress/e2e/)

### Option 3: Write New Tests
1. Read [cypress/README.md](cypress/README.md) - "Adding New Tests" section
2. Copy test structure from existing tests
3. Use custom commands from [cypress/support/e2e.js](cypress/support/e2e.js)
4. Run `npm run test` to debug

## 📞 Help & Support

### Need Help?
1. **Quick answers**: See [cypress/README.md](cypress/README.md) - Troubleshooting
2. **Test reference**: See [cypress/TEST_SUMMARY.md](cypress/TEST_SUMMARY.md)
3. **Complete list**: See [TEST_CASES_LIST.md](TEST_CASES_LIST.md)
4. **Coverage details**: See [cypress/VERIFICATION_CHECKLIST.md](cypress/VERIFICATION_CHECKLIST.md)

### Common Questions

**Q: How do I run just the auth tests?**
A: `npm run test:auth`

**Q: Can I debug a failing test?**
A: Yes, use `npm run test` for interactive debugging with browser DevTools

**Q: How long do tests take?**
A: Full suite ~110 seconds, individual suites 12-35 seconds

**Q: Can I add new tests?**
A: Yes, see [cypress/README.md](cypress/README.md) - "Adding New Tests" section

**Q: What if a test fails?**
A: Check [cypress/README.md](cypress/README.md) - Troubleshooting section

## ✨ You're Ready!

At this point you should be able to:

- ✅ Install Cypress test dependencies
- ✅ Start and run the full test suite
- ✅ Run individual test suites
- ✅ Debug tests in interactive mode
- ✅ Understand what each test does
- ✅ Understand the expected results

Proceed to running tests and exploring the application!

---

**Happy Testing! 🚀**

For detailed information, see [E2E_TESTING_COMPLETE.md](E2E_TESTING_COMPLETE.md)
