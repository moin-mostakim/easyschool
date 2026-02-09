#!/bin/bash

# Database Verification Script for EasySchool
# Checks if the centralized database is properly set up

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}EasySchool - Database Verification${NC}"
echo -e "${GREEN}========================================${NC}\n"

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo -e "${RED}❌ Docker is not running${NC}"
    echo -e "${YELLOW}Please start Docker Desktop${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Docker is running${NC}"

# Check if database container exists
if ! docker ps -a | grep -q "easy-school-db"; then
    echo -e "${RED}❌ Database container 'easy-school-db' not found${NC}"
    echo -e "${YELLOW}Run: docker compose up -d easy-school-db${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Database container exists${NC}"

# Check if database container is running
if ! docker ps | grep -q "easy-school-db"; then
    echo -e "${RED}❌ Database container is not running${NC}"
    echo -e "${YELLOW}Run: docker compose start easy-school-db${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Database container is running${NC}"

# Check if PostgreSQL is ready
if docker exec easy-school-db pg_isready -U postgres > /dev/null 2>&1; then
    echo -e "${GREEN}✅ PostgreSQL is ready${NC}"
else
    echo -e "${RED}❌ PostgreSQL is not ready${NC}"
    echo -e "${YELLOW}Wait a few seconds and try again${NC}"
    exit 1
fi

# List all databases
echo -e "\n${YELLOW}Checking databases...${NC}"
DATABASES=$(docker exec easy-school-db psql -U postgres -t -c "SELECT datname FROM pg_database WHERE datistemplate = false AND datname != 'postgres';" 2>/dev/null)

EXPECTED_DBS=(
    "easyschool_auth"
    "easyschool_school"
    "easyschool_student"
    "easyschool_teacher"
    "easyschool_parent"
    "easyschool_attendance"
    "easyschool_exam"
    "easyschool_fees"
    "easyschool_communication"
)

MISSING_DBS=()

for db in "${EXPECTED_DBS[@]}"; do
    if echo "$DATABASES" | grep -q "$db"; then
        echo -e "${GREEN}✅ $db${NC}"
    else
        echo -e "${RED}❌ $db (missing)${NC}"
        MISSING_DBS+=("$db")
    fi
done

# Create missing databases if any
if [ ${#MISSING_DBS[@]} -gt 0 ]; then
    echo -e "\n${YELLOW}Creating missing databases...${NC}"
    for db in "${MISSING_DBS[@]}"; do
        docker exec easy-school-db psql -U postgres -c "CREATE DATABASE $db;" 2>/dev/null
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✅ Created $db${NC}"
        else
            echo -e "${RED}❌ Failed to create $db${NC}"
        fi
    done
fi

# Check port accessibility from host
echo -e "\n${YELLOW}Checking port accessibility...${NC}"
if nc -z 192.168.68.105 35432 2>/dev/null; then
    echo -e "${GREEN}✅ Database accessible at 192.168.68.105:35432${NC}"
elif nc -z localhost 35432 2>/dev/null; then
    echo -e "${GREEN}✅ Database accessible at localhost:35432${NC}"
else
    echo -e "${YELLOW}⚠️  Cannot verify port accessibility (nc not installed or port not exposed)${NC}"
fi

# Check .env files
echo -e "\n${YELLOW}Checking service .env files...${NC}"
SERVICES=(
    "auth-service"
    "school-service"
    "student-service"
    "teacher-service"
    "parent-service"
    "attendance-service"
    "exam-service"
    "fees-service"
    "communication-service"
)

ENV_ISSUES=0
for service in "${SERVICES[@]}"; do
    ENV_FILE="services/$service/.env"
    if [ -f "$ENV_FILE" ]; then
        DB_HOST=$(grep "^DB_HOST=" "$ENV_FILE" | cut -d'=' -f2)
        DB_PORT=$(grep "^DB_PORT=" "$ENV_FILE" | cut -d'=' -f2)
        
        if [ "$DB_HOST" = "192.168.68.105" ] && [ "$DB_PORT" = "35432" ]; then
            echo -e "${GREEN}✅ $service (.env configured correctly)${NC}"
        else
            echo -e "${RED}❌ $service (.env has incorrect DB_HOST or DB_PORT)${NC}"
            echo -e "   Current: DB_HOST=$DB_HOST, DB_PORT=$DB_PORT"
            echo -e "   Expected: DB_HOST=192.168.68.105, DB_PORT=35432"
            ENV_ISSUES=$((ENV_ISSUES + 1))
        fi
    else
        echo -e "${YELLOW}⚠️  $service (.env file not found)${NC}"
        ENV_ISSUES=$((ENV_ISSUES + 1))
    fi
done

# Summary
echo -e "\n${GREEN}========================================${NC}"
if [ ${#MISSING_DBS[@]} -eq 0 ] && [ $ENV_ISSUES -eq 0 ]; then
    echo -e "${GREEN}✅ All checks passed!${NC}"
    echo -e "${GREEN}Database is properly configured${NC}"
else
    if [ ${#MISSING_DBS[@]} -gt 0 ]; then
        echo -e "${YELLOW}⚠️  ${#MISSING_DBS[@]} database(s) were created${NC}"
    fi
    if [ $ENV_ISSUES -gt 0 ]; then
        echo -e "${YELLOW}⚠️  $ENV_ISSUES service(s) have .env issues${NC}"
        echo -e "${YELLOW}Fix .env files to use:${NC}"
        echo -e "  DB_HOST=192.168.68.105"
        echo -e "  DB_PORT=35432"
    fi
fi
echo -e "${GREEN}========================================${NC}"

# Connection string examples
echo -e "\n${YELLOW}Connection Examples:${NC}"
echo -e "From host machine:"
echo -e "  psql -h 192.168.68.105 -p 35432 -U postgres -d easyschool_auth"
echo -e "\nFrom Docker:"
echo -e "  docker exec -it easy-school-db psql -U postgres -d easyschool_auth"
