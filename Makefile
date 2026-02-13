
DATA_PATH = /home/ahmad/data
DB_STORAGE = $(DATA_PATH)/mariadb
WP_STORAGE = $(DATA_PATH)/wordpress


all: setup build up


setup:
	@mkdir -p $(DB_STORAGE) $(WP_STORAGE)

# Compile all container images
build:
	@docker compose -f ./srcs/docker-compose.yml build

rebuild:
	@docker compose -f ./srcs/docker-compose.yml build --no-cache

# Launch all services in background (detached mode)
up:
	@docker compose -f ./srcs/docker-compose.yml up -d

# Gracefully stop all containers
down:
	@docker compose -f ./srcs/docker-compose.yml down


# Nuclear option: destroy and rebuild everything
re: fclean all

# Remove containers and Docker volumes
clean:
	@docker compose -f ./srcs/docker-compose.yml down --volumes

# Total annihilation - removes everything including host data
fclean:
	@docker compose -f ./srcs/docker-compose.yml down --volumes --rmi all 2>/dev/null || true
	@sudo rm -rf $(DB_STORAGE) $(WP_STORAGE)


# Stream logs from all containers
logs:
	@docker compose -f ./srcs/docker-compose.yml logs -f

# Quick status check
status:
	@docker compose -f ./srcs/docker-compose.yml ps


.PHONY: all setup build rebuild up down re clean fclean logs status
