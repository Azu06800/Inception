NAME = inception

all:
	docker compose -f srcs/docker-compose.yml up --build

down:
	docker compose -f srcs/docker-compose.yml down

fclean:
	docker compose -f srcs/docker-compose.yml down -v
	docker system prune -af --volumes

re: fclean all

.PHONY: all clean fclean re
