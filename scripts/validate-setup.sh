#!/bin/bash

# =====================================================
# Nova Listinha - Setup Validation Script
# =====================================================
# This script checks if all components are properly configured
# Run after following GETTING_STARTED.md
# =====================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Counters
PASSED=0
FAILED=0
WARNINGS=0

echo "🚀 Nova Listinha - Setup Validation"
echo "===================================="
echo ""

# =====================================================
# Helper Functions
# =====================================================

pass() {
    echo -e "${GREEN}✓${NC} $1"
    ((PASSED++))
}

fail() {
    echo -e "${RED}✗${NC} $1"
    ((FAILED++))
}

warn() {
    echo -e "${YELLOW}⚠${NC} $1"
    ((WARNINGS++))
}

check_command() {
    if command -v $1 &> /dev/null; then
        pass "$1 is installed"
        return 0
    else
        fail "$1 is not installed"
        return 1
    fi
}

check_port() {
    if lsof -Pi :$1 -sTCP:LISTEN -t >/dev/null 2>&1 ; then
        pass "Port $1 is in use ($2)"
        return 0
    else
        fail "Port $1 is not in use ($2 not running?)"
        return 1
    fi
}

check_url() {
    if curl -sf "$1" > /dev/null 2>&1; then
        pass "$2 is accessible at $1"
        return 0
    else
        fail "$2 is not accessible at $1"
        return 1
    fi
}

# =====================================================
# 1. Check Prerequisites
# =====================================================

echo "📋 Checking Prerequisites..."
echo ""

check_command "node"
check_command "npm"
check_command "docker"

# Check Docker Compose and set command
if docker compose version &> /dev/null; then
    DOCKER_COMPOSE="docker compose"
    pass "Docker Compose (v2) is installed"
elif command -v docker-compose &> /dev/null; then
    DOCKER_COMPOSE="docker-compose"
    pass "Docker Compose (v1) is installed"
else
    fail "Docker Compose is not installed"
    DOCKER_COMPOSE=""
fi

# Check Node version
NODE_VERSION=$(node -v | cut -d'v' -f2 | cut -d'.' -f1)
if [ "$NODE_VERSION" -ge 18 ]; then
    pass "Node.js version is $NODE_VERSION (>=18)"
else
    fail "Node.js version is $NODE_VERSION (need >=18)"
fi

echo ""

# =====================================================
# 2. Check Supabase Docker Setup
# =====================================================

echo "🐳 Checking Supabase Docker..."
echo ""

# Check if docker-compose.yml exists
if [ -f "supabase/docker/docker-compose.yml" ]; then
    pass "docker-compose.yml exists"
else
    fail "docker-compose.yml not found in supabase/docker/"
fi

# Check if .env exists
if [ -f "supabase/docker/.env" ]; then
    pass ".env file exists"
    
    # Check for important variables
    if grep -q "JWT_SECRET=your-super-secret" supabase/docker/.env; then
        warn "JWT_SECRET still has default value - change it!"
    else
        pass "JWT_SECRET has been customized"
    fi
    
    if grep -q "POSTGRES_PASSWORD=your-super-secret" supabase/docker/.env; then
        warn "POSTGRES_PASSWORD still has default value - change it!"
    else
        pass "POSTGRES_PASSWORD has been customized"
    fi
else
    fail ".env file not found (copy from env.example)"
fi

echo ""

# =====================================================
# 3. Check Docker Containers
# =====================================================

echo "🐋 Checking Docker Containers..."
echo ""

cd supabase/docker 2>/dev/null || {
    warn "Could not cd to supabase/docker - skipping container checks"
    cd ../..
}

if [ -f "docker-compose.yml" ]; then
    CONTAINERS=(
        "supabase-db:PostgreSQL"
        "supabase-kong:API Gateway"
        "supabase-auth:Auth Service"
        "supabase-rest:PostgREST"
        "supabase-realtime:Realtime"
        "supabase-storage:Storage"
        "supabase-studio:Dashboard"
    )
    
    for container in "${CONTAINERS[@]}"; do
        NAME="${container%%:*}"
        DESC="${container##*:}"
        
        if docker ps | grep -q "$NAME"; then
            pass "$DESC ($NAME) is running"
        else
            fail "$DESC ($NAME) is not running"
        fi
    done
    
    cd ../..
fi

echo ""

# =====================================================
# 4. Check Ports
# =====================================================

echo "🔌 Checking Ports..."
echo ""

check_port 5432 "PostgreSQL"
check_port 8000 "Supabase API (Kong)"
check_port 3001 "Supabase Studio"

echo ""

# =====================================================
# 5. Check Supabase Services
# =====================================================

echo "🌐 Checking Supabase Services..."
echo ""

# Get Supabase URL from .env or use default
if [ -f "supabase/docker/.env" ]; then
    SUPABASE_URL=$(grep SUPABASE_PUBLIC_URL supabase/docker/.env | cut -d'=' -f2)
else
    SUPABASE_URL="http://localhost:8000"
fi

STUDIO_URL="http://localhost:3001"

check_url "$SUPABASE_URL/rest/v1/" "Supabase REST API"
check_url "$STUDIO_URL" "Supabase Studio"

echo ""

# =====================================================
# 6. Check Database Tables
# =====================================================

echo "🗄️ Checking Database Tables..."
echo ""

if docker ps | grep -q "supabase-db"; then
    TABLES=(
        "families"
        "user_profiles"
        "family_members"
        "categories"
        "shopping_items"
        "purchase_history"
    )
    
    for table in "${TABLES[@]}"; do
        if docker exec supabase-db psql -U postgres -c "\d $table" > /dev/null 2>&1; then
            pass "Table '$table' exists"
        else
            fail "Table '$table' not found (run migrations)"
        fi
    done
    
    # Check if categories have default data
    COUNT=$(docker exec supabase-db psql -U postgres -t -c "SELECT COUNT(*) FROM categories" 2>/dev/null | tr -d ' ')
    if [ "$COUNT" -ge 5 ]; then
        pass "Categories table has $COUNT entries (default data loaded)"
    elif [ "$COUNT" -gt 0 ]; then
        warn "Categories table has only $COUNT entries (expected 5+)"
    else
        fail "Categories table is empty (run migrations)"
    fi
else
    warn "PostgreSQL container not running - skipping table checks"
fi

echo ""

# =====================================================
# 7. Check Project Structure
# =====================================================

echo "📁 Checking Project Structure..."
echo ""

FILES=(
    "package.json:Root package.json"
    "AGENTS.md:Agent reference guide"
    "ARCHITECTURE.md:Architecture documentation"
    "GETTING_STARTED.md:Getting started guide"
    "DECISIONS.md:Decisions documentation"
    "SUMMARY.md:Project summary"
    "supabase/migrations/001_initial_schema.sql:Initial SQL migration"
)

for file in "${FILES[@]}"; do
    PATH="${file%%:*}"
    DESC="${file##*:}"
    
    if [ -f "$PATH" ]; then
        pass "$DESC exists ($PATH)"
    else
        warn "$DESC not found ($PATH)"
    fi
done

echo ""

# =====================================================
# 8. Check Next.js App
# =====================================================

echo "⚛️ Checking Next.js App..."
echo ""

if [ -f "app/page.tsx" ] || [ -f "apps/web/app/page.tsx" ]; then
    pass "Next.js app directory exists"
else
    warn "Next.js app directory not found"
fi

if [ -f "package.json" ]; then
    if grep -q '"next"' package.json || grep -q '"next"' apps/web/package.json 2>/dev/null; then
        pass "Next.js is listed in dependencies"
    else
        fail "Next.js not found in dependencies"
    fi
fi

# Check if Next.js is running
if check_port 3000 "Next.js dev server"; then
    check_url "http://localhost:3000" "Next.js app"
else
    warn "Next.js is not running (run: npm run dev)"
fi

echo ""

# =====================================================
# Summary
# =====================================================

echo "======================================"
echo "📊 Summary"
echo "======================================"
echo ""
echo -e "${GREEN}Passed:${NC}   $PASSED"
echo -e "${YELLOW}Warnings:${NC} $WARNINGS"
echo -e "${RED}Failed:${NC}   $FAILED"
echo ""

if [ $FAILED -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}✓ Everything looks good! 🎉${NC}"
    echo ""
    echo "Next steps:"
    echo "  1. Start development: npm run dev"
    echo "  2. Access Supabase Studio: http://localhost:3001"
    echo "  3. Read GETTING_STARTED.md for next steps"
    exit 0
elif [ $FAILED -eq 0 ]; then
    echo -e "${YELLOW}⚠ Setup is mostly complete with some warnings${NC}"
    echo ""
    echo "Please review warnings above and fix if needed."
    echo "Read GETTING_STARTED.md for troubleshooting."
    exit 0
else
    echo -e "${RED}✗ Setup is incomplete${NC}"
    echo ""
    echo "Please fix the failed checks above."
    echo "Read GETTING_STARTED.md for detailed instructions."
    exit 1
fi

