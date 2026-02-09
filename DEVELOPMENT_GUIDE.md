# Development Guide - Running Services

## 🎯 Quick Commands

### Option 1: Run Frontend and Backend Separately

#### 1. Start Backend Services (All at once)
```bash
npm run backend
```
This starts all 10 backend services concurrently:
- API Gateway (3000)
- Auth Service (3001)
- School Service (3002)
- Student Service (3003)
- Teacher Service (3004)
- Parent Service (3005)
- Attendance Service (3006)
- Exam Service (3007)
- Fees Service (3008)
- Communication Service (3009)

#### 2. Start Frontend (In a separate terminal)
```bash
npm run frontend
```
This starts the React frontend on port 5173.

---

### Option 2: Run Everything Together
```bash
npm run dev
```
This runs both backend and frontend concurrently in one terminal.

---

### Option 3: Run Individual Services

#### Frontend Only
```bash
cd frontend
npm run dev
```

#### Individual Backend Service
```bash
# API Gateway
cd services/api-gateway
npm run start:dev

# Auth Service
cd services/auth-service
npm run start:dev

# ... and so on for other services
```

---

## 📋 Prerequisites

### 1. Database Running
Make sure PostgreSQL is running:
```bash
# Start database
docker compose up -d easy-school-db

# Verify
./verify-database.sh
```

### 2. Dependencies Installed
```bash
# Install all dependencies (first time only)
npm run install:all

# Or install separately
npm run install:services  # Backend services
npm run install:frontend  # Frontend
```

---

## 🚀 Recommended Workflow

### For Development (Multiple Terminals)

**Terminal 1 - Database:**
```bash
docker compose up -d easy-school-db
```

**Terminal 2 - Backend Services:**
```bash
npm run backend
```
✅ All backend services run with colored output
✅ Service names are labeled (GATEWAY, AUTH, etc.)
✅ Easy to see which service logs what

**Terminal 3 - Frontend:**
```bash
npm run frontend
```
✅ Frontend runs independently
✅ Auto-reload on code changes
✅ Easier to see frontend-specific logs

---

## 🎨 Backend Output Colors

When running `npm run backend`, each service has a colored label:
- 🔵 **GATEWAY** (Blue) - API Gateway
- 🟢 **AUTH** (Green) - Auth Service
- 🟡 **SCHOOL** (Yellow) - School Service
- 🟣 **STUDENT** (Magenta) - Student Service
- 🔵 **TEACHER** (Cyan) - Teacher Service
- 🔴 **PARENT** (Red) - Parent Service
- ⚪ **ATTENDANCE** (White) - Attendance Service
- 🔵 **EXAM** (Blue) - Exam Service
- 🟢 **FEES** (Green) - Fees Service
- 🟣 **COMM** (Magenta) - Communication Service

---

## 🔍 Checking Services

### Health Check
```bash
# Check if all services are running
curl http://localhost:3000/health
```

### Port Status
```bash
# Check which ports are in use
lsof -i :3000-3009,5173
```

### Service Status Script
```bash
# Check all service ports
for port in 3000 3001 3002 3003 3004 3005 3006 3007 3008 3009 5173; do
  if lsof -i :$port 2>/dev/null | grep -q LISTEN; then
    echo "✅ Port $port: Running"
  else
    echo "❌ Port $port: Not running"
  fi
done
```

---

## 🛑 Stopping Services

### Stop All (If running with npm run dev)
```bash
Ctrl + C  # In the terminal
```

### Stop Specific Processes
```bash
# Kill backend services
pkill -f "nest start"

# Kill frontend
pkill -f "vite"

# Kill specific port
lsof -ti :3000 | xargs kill -9
```

### Clean Stop Script
```bash
npm run stop
```

---

## 🔧 Troubleshooting

### Services Won't Start

**Check if ports are already in use:**
```bash
lsof -i :3000-3009,5173
```

**Kill existing processes:**
```bash
pkill -f "nest start"
pkill -f "vite"
```

### Database Connection Issues

**Verify database is running:**
```bash
./verify-database.sh
```

**Check .env files:**
```bash
cat services/auth-service/.env | grep DB_
```

Should show:
```
DB_HOST=192.168.68.105
DB_PORT=35432
```

### Service Not Building

**Clean and rebuild:**
```bash
cd services/auth-service  # or any service
rm -rf dist node_modules
npm install
npm run build
npm run start:dev
```

---

## 📊 Service Ports Reference

| Service | Port | URL |
|---------|------|-----|
| API Gateway | 3000 | http://localhost:3000 |
| Auth Service | 3001 | http://localhost:3001 |
| School Service | 3002 | http://localhost:3002 |
| Student Service | 3003 | http://localhost:3003 |
| Teacher Service | 3004 | http://localhost:3004 |
| Parent Service | 3005 | http://localhost:3005 |
| Attendance Service | 3006 | http://localhost:3006 |
| Exam Service | 3007 | http://localhost:3007 |
| Fees Service | 3008 | http://localhost:3008 |
| Communication Service | 3009 | http://localhost:3009 |
| **Frontend** | **5173** | **http://localhost:5173** |

---

## 💡 Tips

### 1. Use Multiple Terminals
Running frontend and backend in separate terminals makes debugging easier:
- You can see logs more clearly
- Restart services independently
- Test API directly without frontend noise

### 2. Watch Mode
All services run in watch mode (auto-reload on code changes):
- Backend: NestJS watch mode (automatic)
- Frontend: Vite HMR (Hot Module Replacement)

### 3. Development URLs
- **Frontend Dev**: http://localhost:5173
- **API Base**: http://localhost:3000/api
- **API Docs** (if Swagger enabled): http://localhost:3000/api-docs

### 4. Environment Variables
Each service uses `.env` files in their respective directories.
Check [QUICK_START.md](QUICK_START.md) for required environment variables.

---

## 🔄 Common Development Scenarios

### Scenario 1: Working on Frontend Only
```bash
# Terminal 1: Database
docker compose up -d easy-school-db

# Terminal 2: Backend (keep running)
npm run backend

# Terminal 3: Frontend (restart as needed)
npm run frontend
```

### Scenario 2: Working on Specific Service
```bash
# Terminal 1: Database
docker compose up -d easy-school-db

# Terminal 2: Other services (not the one you're working on)
# Start manually or skip services you don't need

# Terminal 3: Service you're working on
cd services/auth-service
npm run start:dev
```

### Scenario 3: Full Stack Development
```bash
# Terminal 1: Database
docker compose up -d easy-school-db

# Terminal 2: Everything
npm run dev
```

---

## 📝 Summary

| Command | What It Does | Use When |
|---------|--------------|----------|
| `npm run frontend` | Frontend only | Working on UI |
| `npm run backend` | All backend services | Need all APIs |
| `npm run dev` | Everything together | Full stack work |
| `npm run dev:gateway` | API Gateway only | Testing gateway |
| `npm run dev:auth` | Auth service only | Working on auth |

---

**Last Updated**: 2026-02-09
