# Stage 1: Build Flutter Web frontend
FROM ghcr.io/cirruslabs/flutter:stable AS frontend_build
WORKDIR /app/frontend
COPY frontend/pubspec.yaml ./
COPY frontend/pubspec.lock* ./
RUN flutter pub get
COPY frontend/ ./
RUN flutter build web --base-href /

# Stage 2: Compile pure-Dart backend into a native Linux executable
FROM dart:stable AS backend_build
WORKDIR /app/backend
COPY backend/pubspec.yaml ./
COPY backend/lib ./lib
COPY backend/bin ./bin
RUN dart compile exe bin/server.dart -o /app/server

# Stage 3: Minimal production image
FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=backend_build /app/server /app/backend/server
COPY --from=frontend_build /app/frontend/build/web /app/frontend/build/web

ENV PORT=8080
ENV HOST=0.0.0.0
ENV WEB_DIR=/app/frontend/build/web
ENV DB_FILE=/app/backend/data/commute_iq_db.json

EXPOSE 8080
CMD ["/app/backend/server"]
