# EasySchool - School Management System

A microservices-based SaaS school management system built with NestJS, React, and PostgreSQL.

## 🚀 Quick Start

### 1. Start Database
```bash
docker compose up -d easy-school-db
```

### 2. Install Dependencies (First Time)
```bash
npm run install:all
```

### 3. Run the Application

#### Option A: Frontend & Backend Separately (Recommended for Development)

**Terminal 1 - Backend Services:**
```bash
npm run backend
```

**Terminal 2 - Frontend:**
```bash
npm run frontend
```

#### Option B: Everything Together
```bash
npm run dev
```

### 4. Access the Application
- **Frontend**: http://localhost:5173
- **API**: http://localhost:3000

## 📚 Documentation

- **[DEVELOPMENT_GUIDE.md](DEVELOPMENT_GUIDE.md)** - Complete development workflow
- **[QUICK_START.md](QUICK_START.md)** - Quick reference guide
- **[DATABASE_MIGRATION.md](DATABASE_MIGRATION.md)** - Database setup & migration
- **[ALL_ENDPOINTS.md](ALL_ENDPOINTS.md)** - API endpoints reference
- **[RUNNING_COMMANDS.md](RUNNING_COMMANDS.md)** - All available commands

## 🎯 Key Commands

| Command | Description |
|---------|-------------|
| `npm run frontend` | Run frontend only (port 5173) |
| `npm run backend` | Run all backend services (ports 3000-3009) |
| `npm run dev` | Run everything together |
| `./verify-database.sh` | Check database setup |
| `npm run stop` | Stop all services |

## 🔐 Default Login

**Super Admin:**
- Email: `superadmin@easyschool.com`
- Password: `admin123`

## 🏗️ Architecture

- **Frontend**: React + TypeScript + Vite
- **Backend**: NestJS Microservices (10 services)
- **Database**: PostgreSQL 17
- **API Gateway**: Port 3000
- **Frontend**: Port 5173

### Backend Services
- API Gateway (3000) - Routes all requests
- Auth Service (3001) - Authentication
- School Service (3002) - School management
- Student Service (3003) - Student records
- Teacher Service (3004) - Teacher management
- Parent Service (3005) - Parent management
- Attendance Service (3006) - Attendance tracking
- Exam Service (3007) - Exam management
- Fees Service (3008) - Fee management
- Communication Service (3009) - Notices & messages

## 🗄️ Database

**Connection Details:**
- Host: `192.168.68.105`
- Port: `35432`
- Database: 9 separate databases in one PostgreSQL instance

## 🔧 Development

### Prerequisites
- Node.js 18+
- Docker & Docker Compose
- PostgreSQL client (optional)

### Folder Structure
```
easyschool/
├── services/          # Backend microservices
│   ├── api-gateway/   # API Gateway
│   ├── auth-service/  # Authentication
│   └── ...           # Other services
├── frontend/          # React frontend
├── shared/           # Shared code (DTOs, guards)
└── logs/             # Service logs
```

## 🛠️ Troubleshooting

### Ports Already in Use
```bash
# Check what's using the ports
lsof -i :3000-3009,5173

# Kill processes
pkill -f "nest start"
pkill -f "vite"
```

### Database Connection Issues
```bash
# Verify database
./verify-database.sh

# Check database is running
docker exec easy-school-db pg_isready -U postgres
```

### Service Won't Start
```bash
# Clean rebuild
cd services/auth-service  # or any service
rm -rf dist node_modules
npm install
npm run build
```

## 📊 Service Status

Check if all services are running:
```bash
for port in 3000 3001 3002 3003 3004 3005 3006 3007 3008 3009 5173; do
  if lsof -i :$port 2>/dev/null | grep -q LISTEN; then
    echo "✅ Port $port: Running"
  else
    echo "❌ Port $port: Not running"
  fi
done
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📝 License

Private - All rights reserved

---

**Repository**: https://github.com/moin-mostakim/easyschool
**Last Updated**: 2026-02-09
