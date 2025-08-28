#! /bin/bash

apt-get update && apt-get install -y gettext-base
envsubst < backend/src/main/resources/application.properties.template > backend/src/main/resources/application.properties
