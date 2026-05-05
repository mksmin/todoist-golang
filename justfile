set dotenv-load := true

export PROJECT_ROOT := justfile_directory()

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