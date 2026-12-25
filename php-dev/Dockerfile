# base image
FROM --platform=$BUILDPLATFORM alpine:3.24 AS builder

ARG TARGETARCH
ARG PHP_VERSION=
ARG PHP_MAJOR_VERSION=${PHP_VERSION%%.*}

WORKDIR /app

RUN set -eux \
  && apk update \
  && apk upgrade \
  && apk add --no-cache -U --virtual .build-deps linux-headers musl-dev g++ re2c bison openssl-dev gd-dev gmp-dev gettext-dev imap-dev libxml2-dev krb5-dev pcre2-dev curl-dev enchant2-dev icu-dev icu-data-full oniguruma-dev libpq-dev libsodium-dev argon2-dev libxslt-dev libzip-dev libselinux-dev make

RUN set -eux \
  && wget "https://www.php.net/distributions/php-${PHP_VERSION}.tar.gz" \
 	&& tar zxvf php-${PHP_VERSION}.tar.gz

RUN set -eux \
  && cd php-${PHP_VERSION} \
	&& ./configure \
   	--prefix=/usr/local/php \
    --with-config-file-path=/usr/local/php/etc/php.ini \
    --with-config-file-scan-dir=/usr/local/php/etc \
    --with-fpm-group=fpm \
    --with-fpm-user=fpm \
    --with-fpm-selinux \
    --enable-libgcc \
    --enable-fpm \
    --enable-sysvmsg \
    --enable-sysvsem \
    --enable-sysvshm \
    --enable-zend-max-execution-timers \
    --enable-re2c-cgoto \
    --enable-intl \
    --enable-pcntl \
    --enable-mbstring \
    --enable-shmop \
    --enable-sockets \
    --enable-bcmath \
    --enable-calendar \
    --disable-cgi \
    --disable-short-tags \
    --disable-ipv6 \
    --with-system-ciphers \
    --with-gmp \
    --enable-mysqlnd \
    --with-mysqli=mysqlnd \
    --with-pdo-mysql=mysqlnd \
    --with-pgsql \
    --with-pdo-pgsql \
    --without-sqlite3 \
    --without-pdo-sqlite \
    --with-enchant \
    --with-gettext=/usr \
    --with-kerberos \
    --with-external-pcre=/usr \
    --with-sodium \
    --with-gmp=/usr \
    --with-mhash \
    --with-openssl \
    --with-openssl-dir=/usr \
    --with-imap=/usr \
    --with-imap-ssl \
    --with-curl=/usr \
    --with-external-libcrypt \
    --with-password-argon2 \
    --with-xsl \
    --with-bz2=/usr \
    --with-zlib \
    --with-zlib-dir=/usr \
    --with-zip=/usr \
  && make -j"$(nproc)" \
  && make install