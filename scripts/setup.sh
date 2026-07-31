#!/usr/bin/env bash
# ============================================================
# Don't Be Lazy Baby - Full Project Setup Script
# Usage: bash scripts/setup.sh [--skip-frontend] [--skip-python]
# ============================================================

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Flags
SKIP_FRONTEND=false
SKIP_PYTHON=false

for arg in "$@"; do
    case $arg in
        --skip-frontend) SKIP_FRONTEND=true ;;
        --skip-python)   SKIP_PYTHON=true ;;
    esac
done

# ============================================================
# Helper functions
# ============================================================
print_header() {
    echo ""
    echo -e "${BLUE}${BOLD}============================================================${NC}"
    echo -e "${BLUE}${BOLD}  $1${NC}"
    echo -e "${BLUE}${BOLD}============================================================${NC}"
    echo ""
}

print_step() {
    echo -e "${CYAN}▶ $1${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

check_command() {
    if command -v "$1" &> /dev/null; then
        print_success "$1 is installed ($(command -v $1))"
        return 0
    else
        print_error "$1 is NOT installed"
        return 1
    fi
}

# ============================================================
# STEP 1: System Requirements Check
# ============================================================
print_header "Step 1: Checking System Requirements"

REQUIREMENTS_MET=true

check_command "node" || REQUIREMENTS_MET=false
check_command "npm" || REQUIREMENTS_MET=false
check_command "git" || REQUIREMENTS_MET=false

# Check Node version
NODE_VERSION=$(node -v 2>/dev/null | sed 's/v//' | cut -d. -f1)
if [ "$NODE_VERSION" -ge 18 ] 2>/dev/null; then
    print_success "Node.js version $(node -v) meets requirement (>=18)"
else
    print_error "Node.js version $(node -v) is too old. Please install Node.js 18+"
    REQUIREMENTS_MET=false
fi

# Check Python (optional)
if ! $SKIP_PYTHON; then
    if check_command "python3"; then
        PYTHON_VERSION=$(python3 -c "import sys; print(sys.version_info.minor)")
        if [ "$PYTHON_VERSION" -ge 9 ] 2>/dev/null; then
            print_success "Python 3 version $(python3 --version) meets requirement (>=3.9)"
        else
            print_warning "Python 3.9+ recommended. Current: $(python3 --version)"
        fi
        check_command "pip3" || print_warning "pip3 not found, Python dependencies won't be installed"
    else
        print_warning "Python3 not found - Python bot alternative will be skipped"
        SKIP_PYTHON=true
    fi
fi

if ! $REQUIREMENTS_MET; then
    print_error "Some requirements are missing. Please install them and re-run this script."
    exit 1
fi

# ============================================================
# STEP 2: Environment Files Setup
# ============================================================
print_header "Step 2: Setting Up Environment Files"

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_ROOT"

setup_env() {
    local dir=$1
    local env_file="$dir/.env"
    local example_file="$dir/.env.example"

    if [ -f "$example_file" ]; then
        if [ ! -f "$env_file" ]; then
            cp "$example_file" "$env_file"
            print_success "Created $env_file from example"
        else
            print_warning "$env_file already exists - skipping (won't overwrite)"
        fi
    fi
}

setup_env "."
setup_env "backend"
setup_env "telegram-bot"
setup_env "frontend"

echo ""
print_warning "IMPORTANT: Edit the .env files and fill in your actual API keys before running the app!"

# ============================================================
# STEP 3: Backend Dependencies (Node.js + Express)
# ============================================================
print_header "Step 3: Installing Backend Dependencies (Node.js)"

print_step "Installing backend npm packages..."
cd "$PROJECT_ROOT/backend"
npm install --legacy-peer-deps
print_success "Backend npm packages installed"

# ============================================================
# STEP 4: Telegram Bot Dependencies (Node.js + Telegraf)
# ============================================================
print_header "Step 4: Installing Telegram Bot Dependencies (Node.js)"

print_step "Installing telegram-bot npm packages..."
cd "$PROJECT_ROOT/telegram-bot"
npm install --legacy-peer-deps
print_success "Telegram bot npm packages installed"

# ============================================================
# STEP 5: Python Dependencies (Optional)
# ============================================================
if ! $SKIP_PYTHON; then
    print_header "Step 5: Installing Python Dependencies (Optional)"

    print_step "Creating Python virtual environment..."
    cd "$PROJECT_ROOT/telegram-bot"

    if [ ! -d "venv" ]; then
        python3 -m venv venv
        print_success "Virtual environment created at telegram-bot/venv"
    else
        print_warning "Virtual environment already exists"
    fi

    print_step "Installing Python packages..."
    source venv/bin/activate
    pip install --upgrade pip -q
    pip install -r requirements.txt -q
    deactivate
    print_success "Python packages installed in virtual environment"

    print_step "Installing Python backend packages..."
    cd "$PROJECT_ROOT/backend"
    if [ ! -d "venv" ]; then
        python3 -m venv venv
        source venv/bin/activate
        pip install --upgrade pip -q
        pip install -r requirements.txt -q
        deactivate
        print_success "Python backend packages installed"
    else
        print_warning "Backend Python venv already exists"
    fi
else
    print_header "Step 5: Python Dependencies"
    print_warning "Skipping Python dependencies (--skip-python flag or Python not available)"
fi

# ============================================================
# STEP 6: Frontend Dependencies (Expo React Native)
# ============================================================
if ! $SKIP_FRONTEND; then
    print_header "Step 6: Installing Frontend Dependencies (Expo)"

    print_step "Installing frontend npm packages..."
    cd "$PROJECT_ROOT/frontend"
    npm install --legacy-peer-deps
    print_success "Frontend npm packages installed"
else
    print_header "Step 6: Frontend Dependencies"
    print_warning "Skipping frontend dependencies (--skip-frontend flag)"
fi

# ============================================================
# STEP 7: Git Setup
# ============================================================
print_header "Step 7: Git Setup"

cd "$PROJECT_ROOT"

if [ ! -d ".git" ]; then
    print_step "Initializing git repository..."
    git init
    print_success "Git repository initialized"
else
    print_warning "Git repository already exists"
fi

# Create .gitignore if it doesn't exist
if [ ! -f ".gitignore" ]; then
    cat > .gitignore << 'GITIGNORE'
# Environment variables - NEVER commit these!
.env
.env.local
.env.production
.env.*.local

# Dependencies
node_modules/
venv/
__pycache__/
*.pyc
*.pyo
.pytest_cache/

# Build outputs
dist/
build/
.expo/
.expo-shared/
*.tsbuildinfo

# Logs
logs/
*.log
npm-debug.log*

# OS files
.DS_Store
Thumbs.db

# IDE
.vscode/
.idea/
*.swp
*.swo

# Test coverage
coverage/
.nyc_output/

# Supabase local
supabase/.branches/
supabase/.temp/
GITIGNORE
    print_success ".gitignore created"
fi

# ============================================================
# DONE
# ============================================================
print_header "Setup Complete!"

echo -e "${GREEN}${BOLD}Your Don't Be Lazy Baby development environment is ready!${NC}"
echo ""
echo -e "${BOLD}Next Steps:${NC}"
echo ""
echo -e "  1. ${YELLOW}Edit your .env files${NC} with actual API keys:"
echo -e "     - ${CYAN}.env${NC}                  (root)"
echo -e "     - ${CYAN}backend/.env${NC}           (Node.js backend)"
echo -e "     - ${CYAN}telegram-bot/.env${NC}      (Telegram bot)"
echo -e "     - ${CYAN}frontend/.env${NC}          (Expo app)"
echo ""
echo -e "  2. ${YELLOW}Set up Supabase database${NC}:"
echo -e "     - Create project at ${CYAN}https://app.supabase.com${NC}"
echo -e "     - Run SQL migration: ${CYAN}supabase/migrations/001_initial_schema.sql${NC}"
echo -e "     - Run SQL migration: ${CYAN}supabase/migrations/002_additional_features.sql${NC}"
echo ""
echo -e "  3. ${YELLOW}Start development servers${NC}:"
echo -e "     - Backend:      ${CYAN}cd backend && npm run dev${NC}"
echo -e "     - Telegram Bot: ${CYAN}cd telegram-bot && npm run dev${NC}"
echo -e "     - Frontend:     ${CYAN}cd frontend && npx expo start${NC}"
echo ""
echo -e "  4. ${YELLOW}Run tests${NC}:"
echo -e "     - ${CYAN}bash scripts/test-setup.sh${NC}"
echo ""
echo -e "${GREEN}Happy coding! Don't be lazy! 🚀${NC}"
echo ""
