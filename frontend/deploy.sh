#! /bin/bash
set -xe

if ! command -v nginx &> /dev/null; then
    sudo apt-get update
    sudo apt-get install -y nginx
fi

sudo cp -rf sausage-store-frontend.service /etc/systemd/system/sausage-store-frontend.service

sudo mkdir -p /var/www-data/dist/frontend
sudo chown -R ${DEV_USER}:${DEV_USER} /var/www-data/dist/frontend
sudo rm -rf /var/www-data/dist/frontend/*||true

curl -u ${NEXUS_REPO_USER}:${NEXUS_REPO_PASS} -o sausage-store.jar ${NEXUS_REPO_URL}/${NEXUS_REPO_FRONTEND_NAME}/${VERSION}/sausage-store-${VERSION}.tar.gz
tar -xzf sausage-store-${VERSION}.tar.gz
sudo cp -rf ./frontend/* /var/www-data/dist/frontend

sudo cp -f sausage-store-frontend.conf /etc/nginx/conf.d/
sudo nginx -t
sudo systemctl restart nginx