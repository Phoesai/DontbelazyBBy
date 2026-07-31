#!/usr/bin/env bash
# ============================================================
# Don't Be Lazy Baby - Start All Dev Servers
# Usage: bash scripts/dev.sh [backend|bot|frontend|all]
# ============================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVICE=${1:-all}

print_info() {
    echo -e "${CYAN}▶ $1${NC}"
}

start_backend() {
    print_info "Starting Backend API (Node.js + Express) on port 3001..."
    cd "$PROJECT_ROOT/backend"
    if [ ! -f ".env" ]; then
        echo -e "${YELLOW}⚠ backend/.env not found. Copying from .env.example...${NC}"
        cp .env.example .env
    fi
    npm run dev &
    BACKEND_PID=$!
    echo -e "${GREEN}✓ Backend started (PID: $BACKEND_PID)${NC}"
}

start_bot() {
    print_info "Starting Telegram Bot (Telegraf) in polling mode..."
    cd "$PROJECT_ROOT/telegram-bot"
    if [ ! -f ".env" ]; then
        echo -e "${YELLOW}⚠ telegram-bot/.env not found. Copying from .env.example...${NC}"
        cp .env.example .env
    fi
    npm run dev &
    BOT_PID=$!
    echo -e "${GREEN}✓ Telegram Bot started (PID: $BOT_PID)${NC}"
}

start_frontend() {
    print_info "Starting Frontend (Expo React Native)..."
    cd "$PROJECT_ROOT/frontend"
    if [ ! -f ".env" ]; then
        echo -e "${YELLOW}⚠ frontend/.env not found. Copying from .env.example...${NC}"
        cp .env.example .env
    fi
    npx expo start &
    FRONTEND_PID=$!
    echo -e "${GREEN}✓ Frontend started (PID: $FRONTEND_PID)${NC}"
}

echo ""
echo -e "${BLUE}${BOLD}Don't Be Lazy Baby - Development Servers${NC}"
echo -e "${BLUE}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

case $SERVICE in
    backend)
        start_backend
        wait $BACKEND_PID
        ;;
    bot)
        start_bot
        wait $BOT_PID
        ;;
    frontend)
        start_frontend
        wait $FRONTEND_PID
        ;;
    all)
        start_backend
        sleep 2
        start_bot
        sleep 1
        start_frontend

        echo ""
        echo -e "${GREEN}${BOLD}All services started!${NC}"
        echo -e "  Backend API:    ${CYAN}http://localhost:3001${NC}"
        echo -e "  Telegram Bot:   ${CYAN}Polling mode (check logs)${NC}"
        echo -e "  Frontend:       ${CYAN}http://localhost:8081 (Expo)${NC}"
        echo ""
        echo -e "${YELLOW}Press Ctrl+C to stop all services${NC}"
        echo ""

        # Trap Ctrl+C and kill all background processes
        trap 'echo ""; echo "Stopping all services..."; kill $BACKEND_PID $BOT_PID $FRONTEND_PID 2>/dev/null; exit 0' INT

        wait
        ;;
    *)
        echo -e "${RED}Unknown service: $SERVICE${NC}"
        echo "Usage: bash scripts/dev.sh [backend|bot|frontend|all]"
        exit 1
        ;;
esac
