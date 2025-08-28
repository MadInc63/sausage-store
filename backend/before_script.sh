#! /bin/bash

sudo apt-get update && apt-get install -y gettext-base
sudo envsubst < backend/src/main/resources/application.properties.template > backend/src/main/resources/application.properties
