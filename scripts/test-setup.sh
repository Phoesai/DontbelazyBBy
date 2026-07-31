#!/usr/bin/env bash
# ============================================================
# Don't Be Lazy Baby - Setup Verification Test Script
# Usage: bash scripts/test-setup.sh
# ============================================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

PASS=0
FAIL=0
WARN=0

print_header() {
    echo ""
    echo -e "${BLUE}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}${BOLD}  $1${NC}"
    echo -e "${BLUE}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

pass() {
    echo -e "  ${GREEN}[PASS]${NC} $1"
    PASS=$((PASS + 1))
}

fail() {
    echo -e "  ${RED}[FAIL]${NC} $1"
    FAIL=$((FAIL + 1))
}

warn() {
    echo -e "  ${YELLOW}[WARN]${NC} $1"
    WARN=$((WARN + 1))
}

check_file() {
    local file="$PROJECT_ROOT/$1"
    if [ -f "$file" ]; then
        pass "File exists: $1"
    else
        fail "File missing: $1"
    fi
}

check_dir() {
    local dir="$PROJECT_ROOT/$1"
    if [ -d "$dir" ]; then
        pass "Directory exists: $1"
    else
        fail "Directory missing: $1"
    fi
}

check_node_module() {
    local package="$2"
    # npm workspaces hoists packages to root node_modules
    local root_dir="$PROJECT_ROOT/node_modules"
    local local_dir="$PROJECT_ROOT/$1/node_modules"
    if [ -d "$root_dir/$package" ] || [ -d "$local_dir/$package" ]; then
        pass "npm package installed: $package"
    else
        fail "npm package missing: $package (run: cd $1 && npm install)"
    fi
}

# ============================================================
# TEST 1: Directory Structure
# ============================================================
print_header "Test 1: Project Directory Structure"

check_dir "frontend"
check_dir "frontend/src"
check_dir "frontend/src/components"
check_dir "frontend/src/screens"
check_dir "frontend/src/hooks"
check_dir "frontend/src/services"
check_dir "frontend/src/navigation"
check_dir "frontend/src/store"
check_dir "backend"
check_dir "backend/src"
check_dir "backend/src/routes"
check_dir "backend/src/controllers"
check_dir "backend/src/middleware"
check_dir "backend/src/services"
check_dir "telegram-bot"
check_dir "telegram-bot/src"
check_dir "telegram-bot/src/handlers"
check_dir "telegram-bot/src/services"
check_dir "supabase"
check_dir "supabase/migrations"
check_dir "scripts"

# ============================================================
# TEST 2: Configuration Files
# ============================================================
print_header "Test 2: Configuration Files"

check_file "package.json"
check_file ".env.example"
check_file ".gitignore"
check_file "frontend/package.json"
check_file "frontend/app.json"
check_file "frontend/.env.example"
check_file "backend/package.json"
check_file "backend/tsconfig.json"
check_file "backend/.env.example"
check_file "backend/requirements.txt"
check_file "telegram-bot/package.json"
check_file "telegram-bot/tsconfig.json"
check_file "telegram-bot/.env.example"
check_file "telegram-bot/requirements.txt"
check_file "supabase/config.toml"

# ============================================================
# TEST 3: SQL Migration Files
# ============================================================
print_header "Test 3: Database Migration Files"

check_file "supabase/migrations/001_initial_schema.sql"
check_file "supabase/migrations/002_additional_features.sql"

# Check SQL contains required tables
MIGRATION_FILE="$PROJECT_ROOT/supabase/migrations/001_initial_schema.sql"
for table in "users" "lessons" "homework" "progress" "interactions" "reminders"; do
    if grep -q "CREATE TABLE IF NOT EXISTS $table" "$MIGRATION_FILE" 2>/dev/null; then
        pass "SQL table defined: $table"
    else
        fail "SQL table missing: $table in migration"
    fi
done

# ============================================================
# TEST 4: Backend npm Dependencies
# ============================================================
print_header "Test 4: Backend npm Dependencies"

if [ -d "$PROJECT_ROOT/node_modules" ] || [ -d "$PROJECT_ROOT/backend/node_modules" ]; then
    check_node_module "backend" "express"
    check_node_module "backend" "cors"
    check_node_module "backend" "dotenv"
    check_node_module "backend" "@supabase/supabase-js"
    check_node_module "backend" "openai"
    check_node_module "backend" "@google/generative-ai"
    check_node_module "backend" "jsonwebtoken"
    check_node_module "backend" "winston"
    check_node_module "backend" "zod"
    check_node_module "backend" "nodemon"
else
    fail "Backend node_modules not found - run: cd backend && npm install"
fi

# ============================================================
# TEST 5: Telegram Bot npm Dependencies
# ============================================================
print_header "Test 5: Telegram Bot npm Dependencies"

if [ -d "$PROJECT_ROOT/node_modules" ] || [ -d "$PROJECT_ROOT/telegram-bot/node_modules" ]; then
    check_node_module "telegram-bot" "telegraf"
    check_node_module "telegram-bot" "dotenv"
    check_node_module "telegram-bot" "@supabase/supabase-js"
    check_node_module "telegram-bot" "openai"
    check_node_module "telegram-bot" "node-cron"
    check_node_module "telegram-bot" "winston"
else
    fail "Telegram bot node_modules not found - run: cd telegram-bot && npm install"
fi

# ============================================================
# TEST 6: Frontend npm Dependencies
# ============================================================
print_header "Test 6: Frontend npm Dependencies"

if [ -d "$PROJECT_ROOT/frontend/node_modules" ]; then
    check_node_module "frontend" "expo"
    check_node_module "frontend" "react"
    check_node_module "frontend" "react-native"
    check_node_module "frontend" "@supabase/supabase-js"
    check_node_module "frontend" "zustand"
    check_node_module "frontend" "axios"
    check_node_module "frontend" "zod"
else
    warn "Frontend node_modules not found - run: cd frontend && npm install"
fi

# ============================================================
# TEST 7: Python Dependencies (Optional)
# ============================================================
print_header "Test 7: Python Dependencies (Optional)"

if command -v python3 &> /dev/null; then
    pass "Python3 is available: $(python3 --version)"

    if [ -d "$PROJECT_ROOT/telegram-bot/venv" ]; then
        source "$PROJECT_ROOT/telegram-bot/venv/bin/activate" 2>/dev/null
        for pkg in "telegram" "fastapi" "supabase" "openai" "google.generativeai" "apscheduler" "loguru"; do
            if python3 -c "import $pkg" 2>/dev/null; then
                pass "Python package available: $pkg"
            else
                fail "Python package missing: $pkg"
            fi
        done
        deactivate 2>/dev/null
    else
        warn "Python venv not found at telegram-bot/venv - run setup.sh to create it"
    fi
else
    warn "Python3 not available - Python bot alternative not tested"
fi

# ============================================================
# TEST 8: Environment Files
# ============================================================
print_header "Test 8: Environment Files (.env)"

for env_path in ".env" "backend/.env" "telegram-bot/.env" "frontend/.env"; do
    full_path="$PROJECT_ROOT/$env_path"
    if [ -f "$full_path" ]; then
        pass ".env file exists: $env_path"
        # Check if placeholder values are still there
        if grep -q "your-project-id" "$full_path" 2>/dev/null; then
            warn "$env_path still has placeholder values - remember to fill in real API keys!"
        fi
    else
        warn ".env file not found: $env_path (run setup.sh to create from .env.example)"
    fi
done

# ============================================================
# TEST 9: Quick Node.js Syntax Check
# ============================================================
print_header "Test 9: Quick Syntax Validation"

# Validate package.json files
for pkg_file in "package.json" "backend/package.json" "telegram-bot/package.json" "frontend/package.json"; do
    full_path="$PROJECT_ROOT/$pkg_file"
    if node -e "JSON.parse(require('fs').readFileSync('$full_path', 'utf8'))" 2>/dev/null; then
        pass "Valid JSON: $pkg_file"
    else
        fail "Invalid JSON: $pkg_file"
    fi
done

# ============================================================
# SUMMARY
# ============================================================
echo ""
echo -e "${BLUE}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BOLD}  Test Summary${NC}"
echo -e "${BLUE}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "  ${GREEN}PASSED: $PASS${NC}"
echo -e "  ${YELLOW}WARNINGS: $WARN${NC}"
echo -e "  ${RED}FAILED: $FAIL${NC}"
echo ""

TOTAL=$((PASS + FAIL + WARN))
if [ $FAIL -eq 0 ]; then
    echo -e "  ${GREEN}${BOLD}All critical tests passed! ✓${NC}"
    echo -e "  ${CYAN}Your environment is ready to develop.${NC}"
    exit 0
else
    echo -e "  ${RED}${BOLD}$FAIL test(s) failed. Please fix the issues above.${NC}"
    echo -e "  ${YELLOW}Tip: Run 'bash scripts/setup.sh' to install missing dependencies.${NC}"
    exit 1
fi
