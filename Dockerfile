# ============================================
# FrankenPHP + Code Server + PostgreSQL + MongoDB
# DEV MODE (HTTP only, no auto HTTPS)
# ============================================

FROM dunglas/frankenphp:latest

ENV DEBIAN_FRONTEND=noninteractive

# --------------------------------------------
# Install system dependencies
# --------------------------------------------
RUN apt-get update && apt-get install -y \
    git \
    unzip \
    curl \
    nano \
    pkg-config \
    autoconf \
    build-essential \
    libzip-dev \
    libicu-dev \
    libpng-dev \
    libjpeg-dev \
    libfreetype6-dev \
    libpq-dev \
    libxslt1-dev \
    libgmp-dev \
    libsodium-dev \
    libmagickwand-dev \
    imagemagick \
    && rm -rf /var/lib/apt/lists/*

# --------------------------------------------
# Install additional PHP extensions
# (Do NOT reinstall core extensions like dom/xml)
# --------------------------------------------
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) \
        intl \
        gd \
        bcmath \
        gmp \
        zip \
        pdo_mysql \
        pdo_pgsql \
        pgsql

# --------------------------------------------
# Install PECL extensions
# --------------------------------------------
RUN pecl install redis \
    && pecl install mongodb \
    && pecl install imagick \
    && docker-php-ext-enable redis mongodb imagick

# --------------------------------------------
# Install Composer
# --------------------------------------------
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# --------------------------------------------
# Install code-server
# --------------------------------------------
RUN curl -fsSL https://code-server.dev/install.sh | sh

# --------------------------------------------
# Working directory
# --------------------------------------------
WORKDIR /app

# --------------------------------------------
# Copy Caddyfile & entrypoint
# --------------------------------------------
COPY Caddyfile /etc/frankenphp/Caddyfile
COPY entrypoint.sh /entrypoint.sh

RUN chmod +x /entrypoint.sh

# --------------------------------------------
# Expose ports
# --------------------------------------------
EXPOSE 80 8080

ENTRYPOINT ["/entrypoint.sh"]
