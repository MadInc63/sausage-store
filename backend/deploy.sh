#! /bin/bash
set -xe

sudo cp -rf sausage-store-backend.service /etc/systemd/system/sausage-store-backend.service

sudo mkdir -p /home/jarservice/
sudo chown -R ${DEV_USER}:${DEV_USER} /home/jarservice/
sudo rm -f /home/jarservice/sausage-store.jar||true

curl -u ${NEXUS_REPO_USER}:${NEXUS_REPO_PASS} -o sausage-store.jar ${NEXUS_REPO_URL}/repository/${NEXUS_REPO_BACKEND_NAME}/com/yandex/practicum/devops/sausage-store/${VERSION}/sausage-store-${VERSION}.jar
sudo cp ./sausage-store.jar /home/jarservice/sausage-store.jar||true

sudo systemctl daemon-reload
sudo systemctl restart sausage-store-backend