FROM redmine:5-bookworm

# Fly.io uses PORT env var — Redmine listens on 3000 by default
# We configure the entrypoint to respect Fly.io conventions
ENV RAILS_ENV=production
ENV REDMINE_DB_POSTGRES=localhost
ENV REDMINE_DB_PORT=5432

EXPOSE 3000

# Default entrypoint from the official image handles everything
