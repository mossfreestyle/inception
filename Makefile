ENV_SYSTEM_PATH	= /var/inception/.env
ENV_LOCAL_PATH	= srcs/.env
# TODO : check user env var on VM
VOLUMES_DIR     = /home/$(USER)/data
WP_VOLUME       = $(VOLUMES_DIR)/wordpress
DB_VOLUME       = $(VOLUMES_DIR)/mariadb


up:
	@echo "Setting up the environment..."
	@mkdir -p /home/moss/data/wordpress /home/moss/data/mariadb
	@echo "Setup completed"
	@echo "Starting up the Docker containers..."
	docker-compose -f srcs/docker-compose.yml up --build

down:
	@echo "Stopping Docker containers..."
	docker-compose -f srcs/docker-compose.yml down

fclean:
	@echo "Performing full cleanup..."
	docker-compose -f srcs/docker-compose.yml down -v --rmi all
	docker system prune -af
	sudo rm -rf /home/moss/data
	@echo "Cleanup completed"

logs:
	docker-compose -f srcs/docker-compose.yml logs -f

status:
	@echo "Container status:"
	docker-compose -f srcs/docker-compose.yml ps

re: fclean up


.PHONY: all up down re fclean status setup

# To access containers use Portainer on http://localhost:9000
# or the command below to access via terminal:

# docker exec -it resume bin/bash
# apt-get update
# apt-get install procps
# ps aux