# Etapa 1: build de producción con Node
FROM node:22-alpine AS build
WORKDIR /app

COPY . .
# --ignore-scripts: no ejecuta scripts de instalacion de terceros (regla docker:S6505 de SonarCloud).
# El unico script propio es postinstall (quasar prepare), que quasar build ya cubre.
RUN npm ci --ignore-scripts

ARG API_URL=http://localhost:5198/api
ARG ASSET_BASE_URL=http://localhost:5198
ENV API_URL=$API_URL
ENV ASSET_BASE_URL=$ASSET_BASE_URL

RUN npm run build

# Etapa 2: servir el build estático (dist/spa) con Nginx sin privilegios
FROM nginxinc/nginx-unprivileged:1.31-alpine AS final

# Parches de seguridad del sistema operativo al construir (Trivy bloquea el pipeline si queda alguna CRITICAL con arreglo)
USER root
RUN apk upgrade --no-cache
USER 101

# Trazabilidad: el pipeline (GitHub Actions) pasa la version y el commit con --build-arg;
# quedan como etiquetas OCI de la imagen (docker inspect).
ARG VERSION=dev
ARG REVISION=local
ARG SOURCE=https://github.com/csMattias09/intercambio_Divisas_Front_Web
LABEL org.opencontainers.image.title="xchang-frontend" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.revision="${REVISION}" \
      org.opencontainers.image.source="${SOURCE}"

COPY --from=build /app/dist/spa /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 8080

# Health check: GET /health responde 200 "ok" (ver nginx.conf)
HEALTHCHECK --interval=15s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1:8080/health >/dev/null || exit 1
