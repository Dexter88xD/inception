# This is the Captain speaking!
# Let's get this ship going!

# ──────────────────────────────────────────────────────────────────────────────
# COLOURS
# ──────────────────────────────────────────────────────────────────────────────

RED          = \033[0;31m
GREEN        = \033[0;32m
BLUE         = \033[0;34m
MAGENTA      = \033[0;35m
CYAN         = \033[0;36m

BOLD_RED     = \033[1;31m
BOLD_GREEN   = \033[1;32m
BOLD_BLUE    = \033[1;34m
BOLD_MAGENTA = \033[1;35m
BOLD_CYAN    = \033[1;36m

RESET        = \033[0m

# ──────────────────────────────────────────────────────────────────────────────
# PROJECT SETTINGS
# ──────────────────────────────────────────────────────────────────────────────

COMPOSE = docker compose
COMPOSE_FILE = srcs/docker-compose.yml

# ──────────────────────────────────────────────────────────────────────────────
# TARGETS
# ──────────────────────────────────────────────────────────────────────────────

.PHONY: all build up down start stop restart logs ps clean fclean re

all: up

build:
	@echo "$(BOLD_CYAN)Building Docker images...$(RESET)"
	@$(COMPOSE) -f $(COMPOSE_FILE) build
	@echo "$(BOLD_GREEN)Images built successfully!$(RESET)"

up:
	@echo "$(BOLD_CYAN)Starting Inception...$(RESET)"
	@$(COMPOSE) -f $(COMPOSE_FILE) up --build -d
	@echo "$(BOLD_GREEN)Containers are running!$(RESET)"

down:
	@echo "$(BOLD_RED)Stopping containers...$(RESET)"
	@$(COMPOSE) -f $(COMPOSE_FILE) down
	@echo "$(BOLD_GREEN)Containers stopped!$(RESET)"

start:
	@echo "$(CYAN)Starting existing containers...$(RESET)"
	@$(COMPOSE) -f $(COMPOSE_FILE) start

stop:
	@echo "$(RED)Stopping running containers...$(RESET)"
	@$(COMPOSE) -f $(COMPOSE_FILE) stop

restart:
	@echo "$(MAGENTA)Restarting containers...$(RESET)"
	@$(COMPOSE) -f $(COMPOSE_FILE) restart

logs:
	@$(COMPOSE) -f $(COMPOSE_FILE) logs -f

ps:
	@$(COMPOSE) -f $(COMPOSE_FILE) ps

clean:
	@echo "$(BOLD_RED)Stopping containers and removing network...$(RESET)"
	@$(COMPOSE) -f $(COMPOSE_FILE) down

fclean: clean
	@echo "$(BOLD_RED)Removing volumes and images...$(RESET)"
	@$(COMPOSE) -f $(COMPOSE_FILE) down -v --rmi local
	@docker system prune -f

	@echo "$(BOLD_RED)Cleaning data directories...$(RESET)"
	@sudo rm -rf /home/sohamdan/data/database/*
	@sudo rm -rf /home/sohamdan/data/website/*
	@sudo rm -rf /home/sohamdan/data/adminer/*
	@sudo rm -rf /home/sohamdan/data/uptime/*

	@mkdir -p /home/sohamdan/data/database
	@mkdir -p /home/sohamdan/data/website
	@mkdir -p /home/sohamdan/data/adminer
	@mkdir -p /home/sohamdan/data/uptime

	@echo "$(BOLD_GREEN)Docker environment cleaned!$(RESET)"
re: fclean all
