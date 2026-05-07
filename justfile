set dotenv-load := true

export PROJECT_ROOT := justfile_directory()

default:
  @just --list

env-up:
  docker compose up -d todoapp-pg

env-down:
  docker compose down todoapp-pg

env-cleanup:
  @read -p "Очистить все volume файлы окружения? [y/N]: " ans; \
  if [ "$ans" = "y" ]; then \
    docker compose down todoapp-pg && \
    rm -rf out/pgdata \
    echo "Файлы окружения очищены"; \
  else \
    echo "Очистка окружения отменена"; \
  fi

env-port-forward:
  @docker compose up -d port-forwarder

env-port-close:
  @docker compose down port-forwarder

migrate-create seq:
    @MSYS_NO_PATHCONV=1 docker compose run --rm todoapp-pg-migrate \
      create \
      -ext sql \
      -dir /migrations \
      -seq "{{ seq }}"

migrate-up count="":
  @just migrate-action "up {{count}}"

migrate-down count="":
  @just migrate-action "down {{count}}"

migrate-action action:
  @MSYS_NO_PATHCONV=1 docker compose run --rm todoapp-pg-migrate \
  -path /migrations \
  -database "postgres://$POSTGRES_USER:$POSTGRES_PASSWORD@todoapp-pg:5432/$POSTGRES_DB?sslmode=disable" \
  {{action}}