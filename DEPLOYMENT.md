# Deployment Guide

Complete deployment guide for the Cereal Sales Management System.

## Pre-Deployment Checklist

- [ ] PostgreSQL database created
- [ ] Environment variables configured
- [ ] M-Pesa credentials obtained
- [ ] SMS provider credentials obtained
- [ ] SSL certificates prepared
- [ ] Backup strategy defined
- [ ] Monitoring setup configured

## Local Development Setup

### 1. Install Dependencies

```bash
cd pwa-prototype
npm install
```

### 2. Create `.env` File

```bash
cp server/.env.example server/.env
```

### 3. Configure PostgreSQL

```bash
# Create database
createdb cereal_sales

# Set environment variable
export DATABASE_URL="postgresql://user:password@localhost:5432/cereal_sales"
```

### 4. Initialize Database

```bash
node scripts/init-db.js
```

### 5. Start Server

```bash
npm start
```

Server runs on `http://localhost:5000`

## Staging Deployment

### 1. Set Environment

```bash
export NODE_ENV=staging
export PORT=5000
export DATABASE_URL=postgresql://user:pass@staging-db:5432/cereal_sales_staging
```

### 2. Install Production Dependencies

```bash
npm install --production
```

### 3. Run Database Migrations

```bash
NODE_ENV=staging node scripts/init-db.js
```

### 4. Start Application

```bash
PM2_HOME=/opt/cereal-sales npm start
```

## Production Deployment

### Docker Setup

#### 1. Create Dockerfile

```dockerfile
FROM node:16-alpine

WORKDIR /app

# Copy package files
COPY package*.json ./

# Install dependencies
RUN npm install --production

# Copy application
COPY . .

# Expose port
EXPOSE 5000

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
  CMD node -e "require('http').get('http://localhost:5000/health', (r) => {if (r.statusCode !== 200) throw new Error(r.statusCode)})"

# Start application
CMD ["npm", "start"]
```

#### 2. Create Docker Compose File

```yaml
version: '3.8'

services:
  # PostgreSQL Database
  postgres:
    image: postgres:14-alpine
    environment:
      POSTGRES_DB: cereal_sales
      POSTGRES_USER: cereal_user
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    volumes:
      - postgres_data:/var/lib/postgresql/data
    ports:
      - "5432:5432"
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U cereal_user"]
      interval: 10s
      timeout: 5s
      retries: 5

  # API Server
  api:
    build: .
    environment:
      NODE_ENV: production
      DATABASE_URL: postgresql://cereal_user:${DB_PASSWORD}@postgres:5432/cereal_sales
      JWT_SECRET: ${JWT_SECRET}
      PORT: 5000
    ports:
      - "5000:5000"
    depends_on:
      postgres:
        condition: service_healthy
    restart: unless-stopped

  # Nginx Reverse Proxy
  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf:ro
      - ./ssl:/etc/nginx/ssl:ro
    depends_on:
      - api
    restart: unless-stopped

volumes:
  postgres_data:
```

#### 3. Build and Run

```bash
docker-compose build
docker-compose up -d
```

### Kubernetes Deployment

#### 1. Create Deployment Manifest

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: cereal-sales-api
  labels:
    app: cereal-sales
spec:
  replicas: 3
  selector:
    matchLabels:
      app: cereal-sales
  template:
    metadata:
      labels:
        app: cereal-sales
    spec:
      containers:
      - name: api
        image: cereal-sales:latest
        ports:
        - containerPort: 5000
        env:
        - name: NODE_ENV
          value: "production"
        - name: DATABASE_URL
          valueFrom:
            secretKeyRef:
              name: app-secrets
              key: database-url
        - name: JWT_SECRET
          valueFrom:
            secretKeyRef:
              name: app-secrets
              key: jwt-secret
        resources:
          requests:
            memory: "256Mi"
            cpu: "250m"
          limits:
            memory: "512Mi"
            cpu: "500m"
        livenessProbe:
          httpGet:
            path: /health
            port: 5000
          initialDelaySeconds: 30
          periodSeconds: 10
        readinessProbe:
          httpGet:
            path: /health
            port: 5000
          initialDelaySeconds: 5
          periodSeconds: 5
---
apiVersion: v1
kind: Service
metadata:
  name: cereal-sales-api
spec:
  selector:
    app: cereal-sales
  ports:
  - protocol: TCP
    port: 80
    targetPort: 5000
  type: LoadBalancer
```

### PM2 Process Manager

```javascript
// ecosystem.config.js
module.exports = {
  apps: [{
    name: 'cereal-sales-api',
    script: './server/app.js',
    instances: 'max',
    exec_mode: 'cluster',
    env: {
      NODE_ENV: 'production',
      PORT: 5000
    },
    error_file: 'logs/error.log',
    out_file: 'logs/out.log',
    log_date_format: 'YYYY-MM-DD HH:mm:ss Z',
    watch: false,
    ignore_watch: 'node_modules',
    max_memory_restart: '1G'
  }]
};
```

Start with:
```bash
pm2 start ecosystem.config.js
pm2 save
pm2 startup
```

## Database Backup Strategy

### Automated Daily Backups

```bash
#!/bin/bash
# backup-db.sh

BACKUP_DIR="/backups/cereal-sales"
DB_NAME="cereal_sales"
DATE=$(date +%Y%m%d_%H%M%S)

mkdir -p $BACKUP_DIR

# PostgreSQL backup
pg_dump -h localhost -U cereal_user $DB_NAME | gzip > $BACKUP_DIR/backup_$DATE.sql.gz

# Keep only last 30 days
find $BACKUP_DIR -name "backup_*.sql.gz" -mtime +30 -delete

echo "Backup completed: $BACKUP_DIR/backup_$DATE.sql.gz"
```

### Cron Job

```bash
0 2 * * * /scripts/backup-db.sh >> /var/log/backup.log 2>&1
```

## Monitoring & Alerts

### Application Monitoring

```javascript
// monitoring.js
const prometheus = require('prom-client');

const httpRequestDuration = new prometheus.Histogram({
  name: 'http_request_duration_seconds',
  help: 'Duration of HTTP requests in seconds',
  labelNames: ['method', 'route', 'status_code']
});

// Use in middleware
app.use((req, res, next) => {
  const start = Date.now();
  res.on('finish', () => {
    httpRequestDuration.observe(
      {
        method: req.method,
        route: req.route?.path || req.path,
        status_code: res.statusCode
      },
      (Date.now() - start) / 1000
    );
  });
  next();
});

// Expose metrics
app.get('/metrics', (req, res) => {
  res.set('Content-Type', prometheus.register.contentType);
  res.end(prometheus.register.metrics());
});
```

### Health Checks

```bash
# Monitor endpoint
curl -s http://localhost:5000/health | jq .

# Alert if unhealthy
curl -s http://localhost:5000/health | \
  grep -q '"status":"healthy"' || \
  send_alert "API is unhealthy"
```

## SSL/TLS Configuration

### Nginx Configuration

```nginx
server {
    listen 443 ssl http2;
    server_name api.cerealpos.com;

    ssl_certificate /etc/nginx/ssl/cert.pem;
    ssl_certificate_key /etc/nginx/ssl/key.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;

    location / {
        proxy_pass http://api:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}

server {
    listen 80;
    server_name api.cerealpos.com;
    return 301 https://$server_name$request_uri;
}
```

## Scaling Strategy

### Horizontal Scaling
- Deploy multiple API instances behind load balancer
- Use connection pooling (max 20 per instance)
- Session storage in database or Redis

### Vertical Scaling
- Increase server CPU/RAM as needed
- Optimize database queries and indexes
- Cache materialized views more frequently

### Database Optimization
- Add indexes on frequently queried columns
- Archive old audit logs monthly
- Partition large tables (purchases, sales) by date

## Rollback Procedure

### If Deployment Fails

```bash
# View deployment history
git log --oneline -10

# Rollback to previous version
git revert HEAD
git push origin main

# OR revert Docker image
docker pull cereal-sales:previous-tag
docker-compose down
docker-compose up -d
```

## Troubleshooting

### Connection Issues
```bash
# Test database connection
psql postgresql://user:pass@host/db

# Check ports
netstat -tulpn | grep 5000
```

### High Memory Usage
```bash
# Monitor process
ps aux | grep node

# Check for memory leaks
pm2 monit
```

### Database Performance
```sql
-- Check slow queries
SELECT * FROM pg_stat_statements 
ORDER BY mean_time DESC 
LIMIT 10;

-- Analyze table
ANALYZE purchases;

-- Reindex
REINDEX INDEX purchases_idx;
```

---

**Last Updated**: 2024  
**Supported Platforms**: Linux, macOS, Docker, Kubernetes  
**Support**: support@cerealpos.com
