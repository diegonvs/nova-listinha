#!/bin/bash

# =====================================================
# Nova Listinha - Automated Setup Script
# =====================================================
# This script automates the setup process from GETTING_STARTED.md
# Run: bash scripts/setup.sh
# =====================================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functions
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
echo "║         Nova Listinha - Automated Setup           ║"
echo "╚════════════════════════════════════════════════════╝"
echo ""

# =====================================================
# 1. Check Prerequisites
# =====================================================
info "Checking prerequisites..."

# Check Node.js
if command -v node &> /dev/null; then
    NODE_VERSION=$(node -v | cut -d'v' -f2 | cut -d'.' -f1)
    if [ "$NODE_VERSION" -ge 18 ]; then
        success "Node.js $NODE_VERSION installed"
    else
        error "Node.js version must be 18 or higher (found: $NODE_VERSION)"
        exit 1
    fi
else
    error "Node.js is not installed"
    exit 1
fi

# Check Docker
if command -v docker &> /dev/null; then
    success "Docker installed"
else
    error "Docker is not installed"
    exit 1
fi

# Check Docker Compose and set command
if docker compose version &> /dev/null; then
    DOCKER_COMPOSE="docker compose"
    success "Docker Compose (v2) installed"
elif command -v docker-compose &> /dev/null; then
    DOCKER_COMPOSE="docker-compose"
    success "Docker Compose (v1) installed"
else
    error "Docker Compose is not installed"
    exit 1
fi

echo ""

# =====================================================
# 2. Setup Monorepo
# =====================================================
info "Setting up monorepo structure..."

# Install root dependencies
if [ ! -d "node_modules" ]; then
    info "Installing root dependencies..."
    npm install
    success "Root dependencies installed"
else
    success "Root dependencies already installed"
fi

# Install web dependencies
if [ ! -d "apps/web/node_modules" ]; then
    info "Installing Next.js dependencies..."
    cd apps/web && npm install && cd ../..
    success "Next.js dependencies installed"
else
    success "Next.js dependencies already installed"
fi

echo ""

# =====================================================
# 3. Setup Supabase Configuration
# =====================================================
info "Configuring Supabase..."

cd supabase/docker

# Check if .env exists
if [ ! -f ".env" ]; then
    info "Creating Supabase .env file..."
    cp env.example .env
    NEEDS_SECRETS=true
else
    success "Supabase .env already exists"
    # Check if secrets need to be generated
    if grep -q "your-super-secret-jwt-token-with-at-least-32-characters" .env 2>/dev/null; then
        info ".env has default secrets, generating new ones..."
        NEEDS_SECRETS=true
    else
        NEEDS_SECRETS=false
    fi
fi

# Generate secrets if needed
if [ "$NEEDS_SECRETS" = true ]; then
    info "Generating secure secrets..."
    JWT_SECRET=$(openssl rand -base64 32)
    SECRET_KEY_BASE=$(openssl rand -base64 32)
    POSTGRES_PASSWORD=$(openssl rand -base64 20)
    
    # Update .env file
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        sed -i '' "s|JWT_SECRET=your-super-secret-jwt-token-with-at-least-32-characters|JWT_SECRET=$JWT_SECRET|g" .env
        sed -i '' "s|SECRET_KEY_BASE=your-secret-key-base-with-at-least-32-characters|SECRET_KEY_BASE=$SECRET_KEY_BASE|g" .env
        sed -i '' "s|POSTGRES_PASSWORD=your-super-secret-db-password|POSTGRES_PASSWORD=$POSTGRES_PASSWORD|g" .env
    else
        # Linux
        sed -i "s|JWT_SECRET=your-super-secret-jwt-token-with-at-least-32-characters|JWT_SECRET=$JWT_SECRET|g" .env
        sed -i "s|SECRET_KEY_BASE=your-secret-key-base-with-at-least-32-characters|SECRET_KEY_BASE=$SECRET_KEY_BASE|g" .env
        sed -i "s|POSTGRES_PASSWORD=your-super-secret-db-password|POSTGRES_PASSWORD=$POSTGRES_PASSWORD|g" .env
    fi
    
    success "Secrets generated and updated in .env"
    warn "IMPORTANT: You need to generate JWT keys (ANON_KEY and SERVICE_ROLE_KEY)"
    warn "Run: node scripts/generate-jwt-keys.js"
else
    success "Secrets already configured"
fi

cd ../..

echo ""

# =====================================================
# 4. Start Supabase
# =====================================================
info "Starting Supabase stack..."

cd supabase/docker

# Check if volumes directory exists with permission issues
if [ -d "volumes" ]; then
    warn "Volumes directory already exists"
    warn "This may cause permission errors on macOS"
    echo -n "Would you like to clean it up? (y/N): "
    read -r response
    if [[ "$response" =~ ^[Yy]$ ]]; then
        info "Stopping containers and cleaning volumes..."
        $DOCKER_COMPOSE down -v 2>/dev/null || true
        rm -rf volumes/
        success "Volumes cleaned"
    fi
fi

if $DOCKER_COMPOSE ps | grep -q "supabase-db"; then
    warn "Supabase is already running"
else
    info "This may take a few minutes on first run..."
    $DOCKER_COMPOSE up -d
    
    # Wait for PostgreSQL to be ready
    info "Waiting for PostgreSQL to be ready..."
    sleep 10
    
    MAX_RETRIES=30
    RETRY_COUNT=0
    while ! docker exec supabase-db pg_isready -U postgres > /dev/null 2>&1; do
        RETRY_COUNT=$((RETRY_COUNT+1))
        if [ $RETRY_COUNT -ge $MAX_RETRIES ]; then
            error "PostgreSQL failed to start"
            error "Try running: bash scripts/reset-supabase.sh"
            exit 1
        fi
        echo -n "."
        sleep 2
    done
    echo ""
    success "Supabase stack is running"
fi

cd ../..

echo ""

# =====================================================
# 5. Apply Migrations
# =====================================================
info "Applying database migrations..."

if docker exec supabase-db psql -U postgres -c "\d shopping_items" > /dev/null 2>&1; then
    success "Migrations already applied"
else
    info "Running initial migration..."
    docker exec -i supabase-db psql -U postgres < supabase/migrations/001_initial_schema.sql
    success "Migrations applied successfully"
fi

echo ""

# =====================================================
# 6. Summary
# =====================================================
echo "╔════════════════════════════════════════════════════╗"
echo "║              Setup Complete! 🎉                    ║"
echo "╚════════════════════════════════════════════════════╝"
echo ""
success "Supabase is running"
success "Database migrations applied"
success "Monorepo dependencies installed"
echo ""
info "Next steps:"
echo "  1. Generate JWT keys: node scripts/generate-jwt-keys.js"
echo "  2. Access Supabase Studio: http://localhost:3001"
echo "  3. Start development:"
echo "     - Next.js: npm run dev:web"
echo "     - NestJS: npm run dev:api (when created)"
echo ""
info "Useful commands:"
echo "  - Validate setup: bash scripts/validate-setup.sh"
echo "  - Supabase logs: cd supabase/docker && $DOCKER_COMPOSE logs -f"
echo "  - Stop Supabase: cd supabase/docker && $DOCKER_COMPOSE down"
echo ""

