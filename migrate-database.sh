#!/bin/bash

# EasySchool Database Migration Script
# Migrates data from old multi-container setup to new centralized database

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}EasySchool - Database Migration${NC}"
echo -e "${GREEN}Multi-Container → Centralized Database${NC}"
echo -e "${GREEN}========================================${NC}\n"

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo -e "${RED}❌ Docker is not running${NC}"
    exit 1
fi

# Check if old containers exist
OLD_CONTAINERS=(
    "easyschool-postgres-auth"
    "easyschool-postgres-school"
    "easyschool-postgres-student"
    "easyschool-postgres-teacher"
    "easyschool-postgres-parent"
    "easyschool-postgres-attendance"
    "easyschool-postgres-exam"
    "easyschool-postgres-fees"
    "easyschool-postgres-communication"
)

CONTAINERS_FOUND=0
for container in "${OLD_CONTAINERS[@]}"; do
    if docker ps -a | grep -q "$container"; then
        CONTAINERS_FOUND=$((CONTAINERS_FOUND + 1))
    fi
done

if [ $CONTAINERS_FOUND -eq 0 ]; then
    echo -e "${YELLOW}No old database containers found.${NC}"
    echo -e "${YELLOW}This appears to be a fresh installation.${NC}"
    echo -e "${GREEN}Proceeding with fresh database setup...${NC}\n"
    
    # Start new database
    docker compose up -d easy-school-db
    sleep 10
    
    # Verify
    if docker exec easy-school-db pg_isready -U postgres > /dev/null 2>&1; then
        echo -e "${GREEN}✅ Fresh database initialized successfully!${NC}"
        ./verify-database.sh
        exit 0
    else
        echo -e "${RED}❌ Failed to start database${NC}"
        exit 1
    fi
fi

echo -e "${YELLOW}Found $CONTAINERS_FOUND old database container(s)${NC}"
echo -e "${YELLOW}Starting data migration...${NC}\n"

# Create backups directory
mkdir -p backups
echo -e "${GREEN}Created backups directory${NC}"

# Database mappings: container_name:database_name
declare -A DB_MAP=(
    ["easyschool-postgres-auth"]="easyschool_auth"
    ["easyschool-postgres-school"]="easyschool_school"
    ["easyschool-postgres-student"]="easyschool_student"
    ["easyschool-postgres-teacher"]="easyschool_teacher"
    ["easyschool-postgres-parent"]="easyschool_parent"
    ["easyschool-postgres-attendance"]="easyschool_attendance"
    ["easyschool-postgres-exam"]="easyschool_exam"
    ["easyschool-postgres-fees"]="easyschool_fees"
    ["easyschool-postgres-communication"]="easyschool_communication"
)

# Step 1: Backup existing data
echo -e "\n${YELLOW}Step 1: Backing up existing data...${NC}"
BACKUP_COUNT=0
for container in "${!DB_MAP[@]}"; do
    db_name="${DB_MAP[$container]}"
    backup_file="backups/${db_name}_$(date +%Y%m%d_%H%M%S).sql"
    
    if docker ps | grep -q "$container"; then
        echo -e "${YELLOW}Backing up $db_name...${NC}"
        if docker exec "$container" pg_dump -U postgres "$db_name" > "$backup_file" 2>/dev/null; then
            echo -e "${GREEN}✅ Backed up $db_name → $backup_file${NC}"
            BACKUP_COUNT=$((BACKUP_COUNT + 1))
        else
            echo -e "${RED}❌ Failed to backup $db_name${NC}"
        fi
    else
        echo -e "${YELLOW}⚠️  Container $container not running, skipping...${NC}"
    fi
done

echo -e "\n${GREEN}Backed up $BACKUP_COUNT database(s)${NC}"

if [ $BACKUP_COUNT -eq 0 ]; then
    echo -e "${RED}No backups created. Exiting.${NC}"
    exit 1
fi

# Step 2: Stop old services
echo -e "\n${YELLOW}Step 2: Stopping old services...${NC}"
docker compose down
echo -e "${GREEN}✅ Old services stopped${NC}"

# Step 3: Start new centralized database
echo -e "\n${YELLOW}Step 3: Starting centralized database...${NC}"
docker compose up -d easy-school-db

# Wait for database to be ready
echo -e "${YELLOW}Waiting for database to be ready...${NC}"
for i in {1..30}; do
    if docker exec easy-school-db pg_isready -U postgres > /dev/null 2>&1; then
        echo -e "${GREEN}✅ Database is ready${NC}"
        break
    fi
    sleep 1
done

# Step 4: Restore data
echo -e "\n${YELLOW}Step 4: Restoring data to centralized database...${NC}"
RESTORE_COUNT=0
for container in "${!DB_MAP[@]}"; do
    db_name="${DB_MAP[$container]}"
    # Find the most recent backup for this database
    backup_file=$(ls -t backups/${db_name}_*.sql 2>/dev/null | head -1)
    
    if [ -f "$backup_file" ]; then
        echo -e "${YELLOW}Restoring $db_name from $backup_file...${NC}"
        
        # Drop and recreate database to ensure clean restore
        docker exec easy-school-db psql -U postgres -c "DROP DATABASE IF EXISTS $db_name;" 2>/dev/null
        docker exec easy-school-db psql -U postgres -c "CREATE DATABASE $db_name;" 2>/dev/null
        
        # Restore data
        if cat "$backup_file" | docker exec -i easy-school-db psql -U postgres -d "$db_name" > /dev/null 2>&1; then
            echo -e "${GREEN}✅ Restored $db_name${NC}"
            RESTORE_COUNT=$((RESTORE_COUNT + 1))
        else
            echo -e "${RED}❌ Failed to restore $db_name${NC}"
        fi
    else
        echo -e "${YELLOW}⚠️  No backup found for $db_name${NC}"
    fi
done

echo -e "\n${GREEN}Restored $RESTORE_COUNT database(s)${NC}"

# Step 5: Verify migration
echo -e "\n${YELLOW}Step 5: Verifying migration...${NC}"
./verify-database.sh

# Step 6: Cleanup prompt
echo -e "\n${YELLOW}========================================${NC}"
echo -e "${GREEN}Migration Complete!${NC}"
echo -e "${YELLOW}========================================${NC}\n"

echo -e "${YELLOW}Next steps:${NC}"
echo -e "1. Start all services: ${GREEN}./start.sh${NC}"
echo -e "2. Test the application: ${GREEN}http://localhost:5173${NC}"
echo -e "3. Verify data integrity"
echo -e "\n${YELLOW}Old database volumes can be removed with:${NC}"
echo -e "   ${RED}docker volume ls | grep postgres_ | awk '{print \$2}' | xargs docker volume rm${NC}"
echo -e "\n${YELLOW}Backups are stored in:${NC} ${GREEN}./backups/${NC}"
echo -e "${YELLOW}Keep these backups until you've verified everything works!${NC}\n"
