# Database Migration - Multi-Container to Centralized Database

## 📋 Summary of Changes

The EasySchool system has been migrated from **9 separate PostgreSQL containers** to a **single centralized PostgreSQL 17 database** with 9 separate databases.

### Previous Architecture
- 9 PostgreSQL 14 containers (one per microservice)
- Ports: 5432-5440
- Individual volumes for each database

### New Architecture
- 1 PostgreSQL 17 container (`easy-school-db`)
- Port: 35432 (external) → 5432 (internal)
- 9 databases within single PostgreSQL instance
- Single volume: `easy-school-db`

## 🔄 What Changed

### 1. Docker Compose (`docker-compose.yml`)
- ✅ Removed 9 individual PostgreSQL services
- ✅ Added single `easy-school-db` service
- ✅ Updated all service dependencies to point to `easy-school-db`
- ✅ Updated DB_HOST environment variables for all services
- ✅ Removed network configuration (not needed)

### 2. Database Initialization (`init-databases.sql`)
- ✅ Created script to initialize all 9 databases automatically
- ✅ Mounted to `/docker-entrypoint-initdb.d/` for auto-execution on first run

### 3. Service Environment Files (`.env`)
All service `.env` files updated with:
- ✅ `DB_HOST=192.168.68.105` (for local development)
- ✅ `DB_PORT=35432` (external port for local access)

### 4. Documentation
- ✅ Updated `RUNNING_COMMANDS.md`
- ✅ Updated `DOCKER_SETUP.md`

## 🚀 Migration Steps

### For New Setup (Fresh Installation)

1. **Start the database:**
   ```bash
   docker compose up -d easy-school-db
   ```

2. **Verify databases are created:**
   ```bash
   docker exec -it easy-school-db psql -U postgres -c "\l"
   ```

3. **Start all services:**
   ```bash
   ./start.sh
   # or
   docker compose up -d
   ```

### For Existing Setup (With Data Migration)

⚠️ **Important:** This will preserve your existing data.

1. **Backup existing data from each database:**
   ```bash
   # Create backups directory
   mkdir -p backups

   # Backup each database
   docker exec easyschool-postgres-auth pg_dump -U postgres easyschool_auth > backups/easyschool_auth.sql
   docker exec easyschool-postgres-school pg_dump -U postgres easyschool_school > backups/easyschool_school.sql
   docker exec easyschool-postgres-student pg_dump -U postgres easyschool_student > backups/easyschool_student.sql
   docker exec easyschool-postgres-teacher pg_dump -U postgres easyschool_teacher > backups/easyschool_teacher.sql
   docker exec easyschool-postgres-parent pg_dump -U postgres easyschool_parent > backups/easyschool_parent.sql
   docker exec easyschool-postgres-attendance pg_dump -U postgres easyschool_attendance > backups/easyschool_attendance.sql
   docker exec easyschool-postgres-exam pg_dump -U postgres easyschool_exam > backups/easyschool_exam.sql
   docker exec easyschool-postgres-fees pg_dump -U postgres easyschool_fees > backups/easyschool_fees.sql
   docker exec easyschool-postgres-communication pg_dump -U postgres easyschool_communication > backups/easyschool_communication.sql
   ```

2. **Stop all services:**
   ```bash
   docker compose down
   ```

3. **Remove old volumes (optional):**
   ```bash
   docker volume ls | grep postgres_ | awk '{print $2}' | xargs docker volume rm
   ```

4. **Start new centralized database:**
   ```bash
   docker compose up -d easy-school-db
   ```

5. **Wait for database to be ready:**
   ```bash
   sleep 10
   docker exec easy-school-db pg_isready -U postgres
   ```

6. **Restore data to each database:**
   ```bash
   cat backups/easyschool_auth.sql | docker exec -i easy-school-db psql -U postgres -d easyschool_auth
   cat backups/easyschool_school.sql | docker exec -i easy-school-db psql -U postgres -d easyschool_school
   cat backups/easyschool_student.sql | docker exec -i easy-school-db psql -U postgres -d easyschool_student
   cat backups/easyschool_teacher.sql | docker exec -i easy-school-db psql -U postgres -d easyschool_teacher
   cat backups/easyschool_parent.sql | docker exec -i easy-school-db psql -U postgres -d easyschool_parent
   cat backups/easyschool_attendance.sql | docker exec -i easy-school-db psql -U postgres -d easyschool_attendance
   cat backups/easyschool_exam.sql | docker exec -i easy-school-db psql -U postgres -d easyschool_exam
   cat backups/easyschool_fees.sql | docker exec -i easy-school-db psql -U postgres -d easyschool_fees
   cat backups/easyschool_communication.sql | docker exec -i easy-school-db psql -U postgres -d easyschool_communication
   ```

7. **Start all services:**
   ```bash
   docker compose up -d
   # or
   ./start.sh
   ```

## 🔍 Verification

### Check Database Container
```bash
docker ps | grep easy-school-db
```

### List All Databases
```bash
docker exec -it easy-school-db psql -U postgres -c "\l"
```

### Connect to Specific Database
```bash
# From container
docker exec -it easy-school-db psql -U postgres -d easyschool_auth

# From host machine
psql -h 192.168.68.105 -p 35432 -U postgres -d easyschool_auth
```

### Check Service Connections
```bash
# View logs to ensure services connect successfully
docker compose logs auth-service | grep -i "database\|connection"
```

## 📊 Database Connection Details

### For Docker Services (in docker-compose.yml)
- Host: `easy-school-db`
- Port: `5432` (internal)

### For Local Development (from host machine)
- Host: `192.168.68.105`
- Port: `35432` (external)

### Database Names
1. `easyschool_auth`
2. `easyschool_school`
3. `easyschool_student`
4. `easyschool_teacher`
5. `easyschool_parent`
6. `easyschool_attendance`
7. `easyschool_exam`
8. `easyschool_fees`
9. `easyschool_communication`

## 🎯 Benefits

✅ **Simplified Management**: One container instead of nine
✅ **Resource Efficient**: Less memory and CPU overhead
✅ **Easier Backup**: Single backup command for all databases
✅ **Faster Startup**: Services start quicker with one database
✅ **Cost Effective**: Better for development and production
✅ **Modern PostgreSQL**: Upgraded to PostgreSQL 17 (from 14)

## 🐛 Troubleshooting

### Database Won't Start
```bash
# Check logs
docker logs easy-school-db

# Restart database
docker compose restart easy-school-db
```

### Services Can't Connect
```bash
# Verify database is healthy
docker exec easy-school-db pg_isready -U postgres

# Check if databases exist
docker exec easy-school-db psql -U postgres -c "\l"

# Verify .env files have correct settings
cat services/auth-service/.env | grep DB_
```

### Port Already in Use
```bash
# Find what's using port 35432
lsof -i :35432

# Kill the process
kill -9 <PID>

# Or use a different port in docker-compose.yml
```

---

**Migration Date**: 2026-02-09
**PostgreSQL Version**: 17
**Database Host**: 192.168.68.105:35432
