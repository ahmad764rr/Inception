# Makefile for Inception project
# This Makefile automates building and managing Docker containers

# Define the path to docker-compose.yml
COMPOSE_FILE = srcs/docker-compose.yml

# Define the data directory on the host machine
DATA_DIR = /home/ahmad/data

# Color codes for output
GREEN = \033[0;32m
RED = \033[0;31m
NC = \033[0m # No Color

# Default target: build and start all services
all: build up

# Build all Docker images defined in docker-compose.yml
build:
	@echo "$(GREEN)Building Docker images...$(NC)"
	@mkdir -p $(DATA_DIR)/wordpress
	@mkdir -p $(DATA_DIR)/mariadb
	docker-compose -f $(COMPOSE_FILE) build

# Start all containers in detached mode
up:
	@echo "$(GREEN)Starting containers...$(NC)"
	docker-compose -f $(COMPOSE_FILE) up -d

# Stop all running containers
down:
	@echo "$(RED)Stopping containers...$(NC)"
	docker-compose -f $(COMPOSE_FILE) down

# Stop containers and remove volumes
clean:
	@echo "$(RED)Stopping containers and removing volumes...$(NC)"
	docker-compose -f $(COMPOSE_FILE) down -v

# Remove all containers, volumes, and images
fclean: clean
	@echo "$(RED)Removing all Docker images...$(NC)"
	docker-compose -f $(COMPOSE_FILE) down -v --rmi all
	@sudo rm -rf $(DATA_DIR)/wordpress
	@sudo rm -rf $(DATA_DIR)/mariadb

# Rebuild everything from scratch
re: fclean all

# Show status of containers
status:
	@echo "$(GREEN)Container status:$(NC)"
	docker-compose -f $(COMPOSE_FILE) ps

# Show logs from all containers
logs:
	docker-compose -f $(COMPOSE_FILE) logs -f

# Restart all containers
restart: down up

.PHONY: all build up down clean fclean re status logs restart
