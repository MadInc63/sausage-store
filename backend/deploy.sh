#! /bin/bash
set -xe

sudo mkdir -p /opt/sausage-store/bin
sudo chown -R ${DEV_USER}:${DEV_USER} /opt/sausage-store/bin
sudo rm -f /opt/sausage-store/bin/sausage-store.jar||true

curl -u ${NEXUS_REPO_USER}:${NEXUS_REPO_PASS} -o sausage-store.jar ${NEXUS_REPO_URL}/repository/${NEXUS_REPO_BACKEND_NAME}/com/yandex/practicum/devops/sausage-store/${VERSION}/sausage-store-${VERSION}.jar
sudo cp ./sausage-store.jar /opt/sausage-store/bin/sausage-store.jar||true

sudo cp -rf sausage-store-backend.service /etc/systemd/system/sausage-store-backend.service
sudo systemctl daemon-reload
sudo systemctl reload-or-restart sausage-store-backend
