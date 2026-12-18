FROM php:8.3-cli-bookworm

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        git unzip libicu-dev libonig-dev libzip-dev \
    && docker-php-ext-install intl mbstring zip \
    && rm -rf /var/lib/apt/lists/*

# Driver de PHP ket noi toi SQL Server.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        curl ca-certificates unixodbc-dev \
    && curl -fsSL \
        https://packages.microsoft.com/config/debian/12/packages-microsoft-prod.deb \
        -o /tmp/microsoft-prod.deb \
    && dpkg -i /tmp/microsoft-prod.deb \
    && apt-get update \
    && ACCEPT_EULA=Y apt-get install -y --no-install-recommends msodbcsql18 \
    && pecl install sqlsrv-5.12.0 \
    && docker-php-ext-enable sqlsrv \
    && rm -rf /var/lib/apt/lists/*

COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

WORKDIR /var/www/html

CMD ["php", "spark", "serve", "--host", "0.0.0.0", "--port", "8080"]
