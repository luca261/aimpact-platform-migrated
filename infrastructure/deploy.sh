#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# AImpact Platform - Deployment Helper
# ---------------------------------------------------------------------------
# Usage:
#   ./deploy.sh start     Start all services
#   ./deploy.sh stop      Stop all services
#   ./deploy.sh restart   Restart all services
#   ./deploy.sh status    Show service status
#   ./deploy.sh logs      Follow service logs
#   ./deploy.sh backup    Backup PostgreSQL database
#   ./deploy.sh update    Pull latest images and restart
# ---------------------------------------------------------------------------

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if [ ! -f .env ]; then
    echo "ERROR: .env file not found."
    echo "Copy .env.example to .env and configure your settings."
    exit 1
fi

COMPOSE_CMD="docker compose"

case "${1:-help}" in
    start)
        echo "Starting AImpact Platform services..."
        $COMPOSE_CMD up -d
        echo "Services started. Checking health..."
        sleep 5
        $COMPOSE_CMD ps
        ;;
    stop)
        echo "Stopping AImpact Platform services..."
        $COMPOSE_CMD down
        echo "Services stopped."
        ;;
    restart)
        echo "Restarting AImpact Platform services..."
        $COMPOSE_CMD restart
        echo "Services restarted."
        $COMPOSE_CMD ps
        ;;
    status)
        $COMPOSE_CMD ps
        ;;
    logs)
        $COMPOSE_CMD logs -f --tail=100
        ;;
    backup)
        BACKUP_DIR="$SCRIPT_DIR/backups"
        mkdir -p "$BACKUP_DIR"
        TIMESTAMP=$(date +%Y%m%d_%H%M%S)
        BACKUP_FILE="$BACKUP_DIR/n8n_backup_${TIMESTAMP}.sql.gz"
        echo "Backing up PostgreSQL database..."
        $COMPOSE_CMD exec -T postgres pg_dumpall -U n8n | gzip > "$BACKUP_FILE"
        echo "Backup saved to: $BACKUP_FILE"
        # Retain only the last 10 backups
        ls -t "$BACKUP_DIR"/n8n_backup_*.sql.gz 2>/dev/null | tail -n +11 | xargs -r rm
        echo "Old backups cleaned (keeping last 10)."
        ;;
    update)
        echo "Pulling latest images..."
        $COMPOSE_CMD pull
        echo "Restarting with updated images..."
        $COMPOSE_CMD up -d
        echo "Update complete."
        $COMPOSE_CMD ps
        ;;
    help|*)
        echo "AImpact Platform - Deployment Helper"
        echo ""
        echo "Usage: $0 {start|stop|restart|status|logs|backup|update}"
        echo ""
        echo "  start     Start all services"
        echo "  stop      Stop all services"
        echo "  restart   Restart all services"
        echo "  status    Show service status"
        echo "  logs      Follow service logs"
        echo "  backup    Backup PostgreSQL database"
        echo "  update    Pull latest images and restart"
        ;;
esac
