#! /bin/bash
set -xe
sudo docker login -u ${CI_REGISTRY_USER} -p ${CI_REGISTRY_PASSWORD} ${CI_REGISTRY}
sudo docker network create -d bridge sausage_network || true
sudo docker rm -f sausage-backend || true

sudo docker run --restart=always -d -p 8080:8080 --name sausage-backend \
     --env SPRING_DATASOURCE_URL="${PSQL_URL}" \
     --env SPRING_DATASOURCE_USERNAME="${PSQL_USER}" \
     --env SPRING_DATASOURCE_PASSWORD="${PSQL_PASSWORD}" \
     --env SPRING_DATA_MONGODB_URI="${MONGODB_URI}" \
     --env SPRING_CLOUD_VAULT_TOKEN="${VAULT_TOKEN}" \
     --env REPORT_PATH=/logs \
     --env LOG_PATH=/logs \
     --network=sausage_network \
     "${CI_REGISTRY_IMAGE}"/sausage-backend:${VERSION}
