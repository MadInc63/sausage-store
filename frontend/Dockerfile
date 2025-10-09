FROM node:16.20.0-alpine3.18 AS builder
WORKDIR /usr/src/app
COPY . .
RUN npm install
RUN npm run build

FROM nginxproxy/nginx-proxy:1.5
WORKDIR /app
COPY nginx.tmpl ./nginx.tmpl
COPY default.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /usr/src/app/dist/frontend /usr/share/nginx/html
EXPOSE 80
