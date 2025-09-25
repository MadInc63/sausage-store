#! /bin/bash
set -xe
sudo docker login -u ${CI_REGISTRY_USER} -p ${CI_REGISTRY_PASSWORD} ${CI_REGISTRY}
sudo docker network create -d bridge sausage_network || true
sudo docker rm -f sausage-frontend || true

BACKEND_URL="${DEV_HOST}:8080/api/products"

wait_for_backend() {
    echo "Waiting for backend response \\${BACKEND_URL}"

    local attempt=1
    local max_attempts=30
    local timeout=5

    until curl -f -s "\\${BACKEND_URL}" > /dev/null; do
        if [ \\$attempt -eq \\$max_attempts ]; then
            echo "The backend failed to start after \\${max_attempts} attempts. Aborting."
            exit 1
        fi

        echo "Attempt \\${attempt}/\\${max_attempts}: Backend unavailable, waiting \\${timeout}sec."
        sleep \\$timeout
        attempt=$((attempt + 1))
    done

    echo "Backend launched successfully."
}

wait_for_backend

sudo docker run --rm -d -p 80:80 --name sausage-frontend \
     --restart=always \
     --network=sausage_network \
     -v "/tmp/${CI_PROJECT_DIR}/frontend/default.conf:/etc/nginx/conf.d/default.conf" \
     "${CI_REGISTRY_IMAGE}"/sausage-frontend:${VERSION}
