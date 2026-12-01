# ==========================================
# STAGE 1: Compilación de Flutter Web
# ==========================================
FROM ghcr.io/cirruslabs/flutter:stable AS build-env

WORKDIR /app

# Desactivar telemetría y habilitar soporte web
RUN flutter config --no-analytics && \
    flutter config --enable-web

# Cachear dependencias de Flutter
COPY pubspec.yaml ./
RUN flutter pub get

# Copiar el código fuente del proyecto
COPY . .

# Argumentos de compilación opcionales para inyección segura de variables
ARG MONGODB_URI=""
ARG MONGODB_DBNAME="swipeflick"
ARG TMDB_API_KEY=""
ARG BREVO_API_KEY=""
ARG BREVO_SENDER_EMAIL=""
ARG BREVO_SENDER_NAME="SwipeFlick"
ARG APP_SECRET_PEPPER=""

# Compilar la aplicación web optimizada para producción
RUN flutter build web --release \
    --dart-define=MONGODB_URI=${MONGODB_URI} \
    --dart-define=MONGODB_DBNAME=${MONGODB_DBNAME} \
    --dart-define=TMDB_API_KEY=${TMDB_API_KEY} \
    --dart-define=BREVO_API_KEY=${BREVO_API_KEY} \
    --dart-define=BREVO_SENDER_EMAIL=${BREVO_SENDER_EMAIL} \
    --dart-define=BREVO_SENDER_NAME=${BREVO_SENDER_NAME} \
    --dart-define=APP_SECRET_PEPPER=${APP_SECRET_PEPPER}

# ==========================================
# STAGE 2: Servidor Web NGINX de Alto Rendimiento
# ==========================================
FROM nginx:alpine

# Copiar el build compilado
COPY --from=build-env /app/build/web /usr/share/nginx/html

# Plantilla NGINX que resuelve ${PORT} dinámicamente con envsubst
COPY nginx.conf.template /etc/nginx/templates/default.conf.template

ENV PORT=80
EXPOSE ${PORT}

CMD ["nginx", "-g", "daemon off;"]
