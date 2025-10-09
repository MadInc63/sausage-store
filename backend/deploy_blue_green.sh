#!/bin/bash
set -e

COMPOSE_FILE="${1:-docker-compose.yml}"

IMAGE="${CI_REGISTRY_IMAGE}/sausage-backend:${VERSION}"

if docker ps --filter "name=backend-blue" --format "{{.Names}}" | grep -q "backend-blue"; then
  CURRENT="blue"
  NEW="green"
else
  CURRENT="green"
  NEW="blue"
fi

echo "Current container: backend-${CURRENT}"
echo "New container: backend-${NEW}"

docker compose stop backend-${NEW} 2>/dev/null || true
docker compose rm -f backend-${NEW} 2>/dev/null || true

echo "Run new backend-${NEW}"
docker compose -f "$COMPOSE_FILE" up -d --pull always backend-${NEW}

echo "Checking new container healthy status"
MAX=20
COUNT=1
until [ "$(docker inspect --format='{{.State.Health.Status}}' backend-${NEW} 2>/dev/null)" == "healthy" ]; do
  echo "Attempt ${COUNT}/${MAX}"
  sleep 5
  COUNT=$((COUNT+1))
  if [ "$COUNT" -ge "$MAX" ]; then
    echo "Timeout waiting for healthy status"
    exit 1
  fi
done

echo "Container backend-${NEW} is ready"

echo "Stopping old container backend-${CURRENT}"
docker compose stop backend-${CURRENT} || true
docker compose rm -f backend-${CURRENT} || true

echo "Deployment completed. Active container backend-${NEW}"
