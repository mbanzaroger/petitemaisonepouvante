# syntax=docker/dockerfile:1
# Étape 1 : construction du bundle (image de build, non livrée)
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm npm ci --ignore-scripts --no-audit --no-fund
COPY index.html tsconfig.json tsconfig.app.json tsconfig.node.json vite.config.ts ./
COPY public ./public
COPY src ./src
RUN npx tsc -p tsconfig.app.json --noEmit && npx vite build

# Étape 2 : nginx non root (UID 101, port 8080), compatible avec un système de fichiers racine en lecture seule
# (écritures limitées à /tmp et /etc/nginx/conf.d, montés en volumes vides dans Kubernetes)
FROM nginxinc/nginx-unprivileged:1.30-alpine
ENV KEYCLOAK_URL=http://localhost:8080 \
    KEYCLOAK_REALM=pme \
    KEYCLOAK_CLIENT_ID=pme-web
USER root
# nginx du paquet Alpine (V-28, 01/12/2026) : le paquet nginx.org de l'image de base reste en 1.30.6, alors que le
# paquet Alpine 1.30.7 corrige les 10 CVE du 18/11/2026. On garde l'image de base pour son nginx.conf non root
# (port 8080, pid et fichiers temporaires dans /tmp) et ses scripts de démarrage (gabarits envsubst), sauvegardés
# avant le changement de paquet puis restaurés. Les modules nginx.org (xslt, geoip, image-filter, njs) ne sont pas
# utilisés : ils partent avec leurs dépendances (libxml2, libxslt). « apk upgrade » applique les correctifs Alpine.
RUN apk upgrade --no-cache \
    && cp /etc/nginx/nginx.conf /etc/nginx/mime.types /tmp/ \
    && apk del --no-cache $(apk info | grep '^nginx') \
    && apk add --no-cache 'nginx>=1.30.7' \
    && cp /tmp/nginx.conf /tmp/mime.types /etc/nginx/ && rm -f /tmp/nginx.conf /tmp/mime.types \
    && mkdir -p /etc/nginx/conf.d /var/log/nginx \
    && ln -sf /dev/stdout /var/log/nginx/access.log && ln -sf /dev/stderr /var/log/nginx/error.log \
    && rm -f /etc/nginx/conf.d/default.conf /etc/nginx/http.d/default.conf /usr/share/nginx/html/* \
    && chown -R 101:0 /etc/nginx/conf.d && chmod -R g+w /etc/nginx/conf.d \
    && nginx -v && nginx -V 2>&1 | tr ' ' '\n' | grep -q -- '--with-http_stub_status_module'
COPY nginx/templates /etc/nginx/templates
COPY nginx/pme-api /etc/nginx/pme-api
COPY --from=build /app/dist /usr/share/nginx/html
RUN rm -f /usr/share/nginx/html/config.json
USER 101
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s CMD wget -q -O /dev/null http://127.0.0.1:8080/healthz || exit 1
