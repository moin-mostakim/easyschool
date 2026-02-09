# EasySchool - Quick Start Guide (Updated)

## 🚀 Quick Start

### 1. Start Database
```bash
# Start centralized PostgreSQL database
docker compose up -d easy-school-db

# Verify database is ready
./verify-database.sh
```

### 2. Start All Services
```bash
# Option A: Using startup script (recommended)
./start.sh

# Option B: Using Docker Compose for everything
docker compose up -d

# Option C: Using npm (starts services locally, not in Docker)
npm start
```

### 3. Access the Application
- **Frontend**: http://localhost:5173
- **API Gateway**: http://localhost:3000
- **Health Check**: http://localhost:3000/health

### 4. Login Credentials
**Super Admin:**
- Email: `superadmin@easyschool.com`
- Password: `admin123`

**School Admin:**
- Email: `schooladmin@easyschool.com`
- Password: `admin123`

---

## 📊 Database Configuration

### Centralized Database
- **Container Name**: `easy-school-db`
- **PostgreSQL Version**: 17
- **External Port**: 35432
- **Internal Port**: 5432

### Connection Details

**From Host Machine (Local Development):**
```bash
Host: 192.168.68.105
Port: 35432
Username: postgres
Password: postgres
```

**From Docker Services:**
```bash
Host: easy-school-db
Port: 5432
Username: postgres
Password: postgres
```

### Databases
1. `easyschool_auth` - User authentication & authorization
2. `easyschool_school` - School management
3. `easyschool_student` - Student records
4. `easyschool_teacher` - Teacher information
5. `easyschool_parent` - Parent data
6. `easyschool_attendance` - Attendance tracking
7. `easyschool_exam` - Exam management
8. `easyschool_fees` - Fee structure & payments
9. `easyschool_communication` - Notices & messages

---

## 🔧 Common Commands

### Database Management
```bash
# Connect to database
psql -h 192.168.68.105 -p 35432 -U postgres -d easyschool_auth

# Or via Docker
docker exec -it easy-school-db psql -U postgres -d easyschool_auth

# List all databases
docker exec -it easy-school-db psql -U postgres -c "\l"

# Backup a database
docker exec easy-school-db pg_dump -U postgres easyschool_auth > backup.sql

# Restore a database
cat backup.sql | docker exec -i easy-school-db psql -U postgres -d easyschool_auth

# View logs
docker logs easy-school-db
```

### Service Management
```bash
# Stop all services
npm stop
# or
docker compose down

# Restart services
./start.sh

# View service logs
tail -f logs/*.log

# Check service status
lsof -i :3000-3009,5173
```

### Verification
```bash
# Verify database setup
./verify-database.sh

# Check API health
curl http://localhost:3000/health

# Test login
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"superadmin@easyschool.com","password":"admin123"}'
```

---

## 📁 Project Structure

```
easyschool/
├── docker-compose.yml          # Docker configuration (updated)
├── init-databases.sql          # Database initialization (new)
├── verify-database.sh          # Database verification script (new)
├── start.sh                    # Startup script
├── DATABASE_MIGRATION.md       # Migration guide (new)
├── services/
│   ├── api-gateway/           # API Gateway (3000)
│   ├── auth-service/          # Auth Service (3001)
│   ├── school-service/        # School Service (3002)
│   ├── student-service/       # Student Service (3003)
│   ├── teacher-service/       # Teacher Service (3004)
│   ├── parent-service/        # Parent Service (3005)
│   ├── attendance-service/    # Attendance Service (3006)
│   ├── exam-service/          # Exam Service (3007)
│   ├── fees-service/          # Fees Service (3008)
│   └── communication-service/ # Communication Service (3009)
├── frontend/                  # React Frontend (5173)
├── shared/                    # Shared code (DTOs, Guards, etc.)
└── logs/                      # Service logs
```

---

## 🆕 What Changed (Database Migration)

### Before
- 9 separate PostgreSQL 14 containers
- Ports 5432-5440
- Multiple volumes

### After
- 1 PostgreSQL 17 container
- Port 35432 (external)
- Single volume
- Automatic database initialization

### Benefits
✅ Simplified management
✅ Resource efficient
✅ Faster startup
✅ Easier backups
✅ Modern PostgreSQL 17

---

## ⚠️ Troubleshooting

### Database Won't Start
```bash
docker logs easy-school-db
docker compose restart easy-school-db
```

### Services Can't Connect
```bash
# Check database is healthy
docker exec easy-school-db pg_isready -U postgres

# Verify .env files
cat services/auth-service/.env | grep DB_

# Expected values:
# DB_HOST=192.168.68.105
# DB_PORT=35432
```

### Port 35432 Already in Use
```bash
# Find what's using the port
lsof -i :35432

# Kill the process or change port in docker-compose.yml
```

### Database Not Initialized
```bash
# Manually create databases
docker exec easy-school-db psql -U postgres -c "CREATE DATABASE easyschool_auth;"
# ... repeat for other databases

# Or run verification script
./verify-database.sh
```

---

## 📚 Additional Documentation

- **[DATABASE_MIGRATION.md](DATABASE_MIGRATION.md)** - Complete migration guide
- **[DOCKER_SETUP.md](DOCKER_SETUP.md)** - Docker setup details
- **[RUNNING_COMMANDS.md](RUNNING_COMMANDS.md)** - All commands reference
- **[ALL_ENDPOINTS.md](ALL_ENDPOINTS.md)** - API endpoints documentation

---

## 🎯 Development Workflow

1. **Start Database**: `docker compose up -d easy-school-db`
2. **Verify Setup**: `./verify-database.sh`
3. **Start Services**: `./start.sh`
4. **Access Frontend**: http://localhost:5173
5. **Make Changes**: Edit code (hot reload enabled)
6. **View Logs**: `tail -f logs/*.log`
7. **Stop Services**: `npm stop` or `docker compose down`

---

**Last Updated**: 2026-02-09
**Database Host**: 192.168.68.105:35432
**PostgreSQL Version**: 17
