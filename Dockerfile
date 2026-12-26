# Imagen oficial de PHP 8.3 con Apache
FROM php:8.3-apache

# Librerías de PostgreSQL y extensión pdo_pgsql para conectar con Supabase
RUN apt-get update \
    && apt-get install -y --no-install-recommends libpq-dev \
    && docker-php-ext-install pdo_pgsql \
    && rm -rf /var/lib/apt/lists/*

# Configuración de PHP para producción (no mostrar errores al usuario)
RUN mv "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini" \
    && echo "date.timezone=America/Mexico_City" > "$PHP_INI_DIR/conf.d/zona.ini"

# Solo la carpeta public/ es visible desde el navegador
ENV APACHE_DOCUMENT_ROOT=/var/www/html/public
RUN sed -ri "s!/var/www/html!${APACHE_DOCUMENT_ROOT}!g" /etc/apache2/sites-available/000-default.conf

COPY . /var/www/html/

# Script que ajusta Apache al puerto que asigna Render
COPY docker/arranque.sh /usr/local/bin/arranque.sh
RUN sed -i 's/\r$//' /usr/local/bin/arranque.sh && chmod +x /usr/local/bin/arranque.sh

CMD ["arranque.sh"]
