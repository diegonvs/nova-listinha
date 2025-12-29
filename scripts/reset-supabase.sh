#!/bin/bash

# =====================================================
# Nova Listinha - Reset Supabase Script
# =====================================================
# This script completely resets Supabase by:
# - Stopping all containers
# - Removing volumes
# - Cleaning up local volume directories
# - Restarting fresh
# =====================================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

success() {
    echo -e "${GREEN}✓${NC} $1"
}

warn() {
    echo -e "${YELLOW}⚠${NC} $1"
}

error() {
    echo -e "${RED}✗${NC} $1"
}

# Header
echo ""
echo "╔════════════════════════════════════════════════════╗"
echo "║         Nova Listinha - Reset Supabase            ║"
echo "╚════════════════════════════════════════════════════╝"
echo ""

warn "This will DELETE all Supabase data and volumes!"
warn "Press Ctrl+C to cancel, or Enter to continue..."
read

# Detect Docker Compose version
if docker compose version &> /dev/null; then
    DOCKER_COMPOSE="docker compose"
    info "Using Docker Compose v2"
elif command -v docker-compose &> /dev/null; then
    DOCKER_COMPOSE="docker-compose"
    info "Using Docker Compose v1"
else
    error "Docker Compose is not installed"
    exit 1
fi

# Navigate to supabase/docker
cd supabase/docker

# Step 1: Stop all containers
info "Stopping all Supabase containers..."
$DOCKER_COMPOSE down -v 2>/dev/null || true
success "Containers stopped"

# Step 2: Remove volumes directory
if [ -d "volumes" ]; then
    info "Removing volumes directory..."
    rm -rf volumes/
    success "Volumes directory removed"
fi

# Step 3: Start fresh
info "Starting Supabase fresh..."
$DOCKER_COMPOSE up -d

# Step 4: Wait for PostgreSQL
info "Waiting for PostgreSQL to be ready..."
sleep 10

MAX_RETRIES=30
RETRY_COUNT=0
while ! docker exec supabase-db pg_isready -U postgres > /dev/null 2>&1; do
    RETRY_COUNT=$((RETRY_COUNT+1))
    if [ $RETRY_COUNT -ge $MAX_RETRIES ]; then
        error "PostgreSQL failed to start"
        exit 1
    fi
    echo -n "."
    sleep 2
done
echo ""
success "PostgreSQL is ready"

# Step 5: Apply migrations
info "Applying database migrations..."
cd ../..
if [ -f "supabase/migrations/001_initial_schema.sql" ]; then
    docker exec -i supabase-db psql -U postgres < supabase/migrations/001_initial_schema.sql
    success "Migrations applied"
else
    warn "Migration file not found, skipping..."
fi

echo ""
echo "╔════════════════════════════════════════════════════╗"
echo "║           Supabase Reset Complete! 🎉             ║"
echo "╚════════════════════════════════════════════════════╝"
echo ""
success "Supabase is running fresh"
info "Access Supabase Studio: http://localhost:3001"
info "Access Supabase API: http://localhost:8000"
echo ""

