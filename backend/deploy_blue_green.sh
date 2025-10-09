#!/bin/bash
set -e

COMPOSE_FILE="${1:-docker-compose.yml}"

IMAGE="${CI_REGISTRY_IMAGE}/sausage-backend:${VERSION}"

if docker ps --filter "name=sausage-backend-blue" --format "{{.Names}}" | grep -q "sausage-backend-blue"; then
  CURRENT="blue"
  NEW="green"
else
  CURRENT="green"
  NEW="blue"
fi

echo "Current container: sausage-backend-${CURRENT}"
echo "New container: sausage-backend-${NEW}"

docker compose stop sausage-backend-${NEW} 2>/dev/null || true
docker compose rm -f sausage-backend-${NEW} 2>/dev/null || true

echo "Run new sausage-backend-${NEW}"
docker compose -f "$COMPOSE_FILE" up -d --scale sausage-backend=3 --pull always sausage-backend-${NEW}

echo "Checking new container healthy status"
MAX=10
COUNT=1
until [ "$(docker inspect --format='{{.State.Health.Status}}' sausage-backend-${NEW} 2>/dev/null)" == "healthy" ]; do
  echo "Attempt ${COUNT}/${MAX}"
  sleep 10
  COUNT=$((COUNT+1))
  if [ "$COUNT" -ge "$MAX" ]; then
    echo "Timeout waiting for healthy status"
    exit 1
  fi
done

echo "Container sausage-backend-${NEW} is ready"

echo "Stopping old container sausage-backend-${CURRENT}"
docker compose stop sausage-backend-${CURRENT} || true
docker compose rm -f sausage-backend-${CURRENT} || true

echo "Deployment completed. Active container sausage-backend-${NEW}"
