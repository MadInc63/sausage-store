FROM maven:3.9.3-eclipse-temurin-20-alpine AS builder
ARG VERSION=${VERSION}
WORKDIR /usr/src/app
COPY src/ ./src/
COPY pom.xml ./
RUN mvn package -Dversion.application=${VERSION} -Dmaven.test.skip=true

FROM eclipse-temurin:17-jre-alpine
ARG VERSION=${VERSION}

RUN apk update && apk add --no-cache curl ca-certificates postgresql-client

ADD https://storage.yandexcloud.net/cloud-certs/CA.pem /tmp/yandex-ca.crt

RUN \
    cp /tmp/yandex-ca.crt /usr/local/share/ca-certificates/yandex-ca.crt \
    && update-ca-certificates \
    \
    && keytool -import -trustcacerts -keystore $JAVA_HOME/lib/security/cacerts \
        -storepass changeit -noprompt -alias yandex-ca -file /tmp/yandex-ca.crt \
    \
    && mkdir -p /home/jaruser/.postgresql \
    && cp /tmp/yandex-ca.crt /home/jaruser/.postgresql/root.crt \
    \
    && rm -f /tmp/yandex-ca.crt

WORKDIR /app

RUN addgroup --system jaruser \
    && adduser -S -s /bin/false -G jaruser jaruser -D -H \
    && mkdir -p ./logs \
    && chown -R jaruser:jaruser ./logs /home/jaruser

COPY --chown=jaruser:jaruser \
     --from=builder /usr/src/app/target/sausage-store-${VERSION}.jar ./sausage-store.jar

EXPOSE 8080
USER jaruser
ENTRYPOINT ["java", "-jar", "-Dmyserver.bindPort=8080", "/app/sausage-store.jar"]
