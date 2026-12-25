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
  && make install \
  && cp -f php.ini-production /usr/local/php/etc/php.ini \
  && cp -f /usr/local/php/etc/php-fpm.conf.default /usr/local/php/etc/php-fpm.conf \
  && cp -f /usr/local/php/etc/php-fpm.d/www.conf.default /usr/local/php/etc/php-fpm.d/application.conf \
  && rm -fR /usr/local/php/bin/php-config \
  && rm -fR /usr/local/php/bin/phpdbg \
  && rm -fR /usr/local/php/bin/phpize \
  && rm -fR /usr/local/php/include \
  && rm -fR /usr/local/php/php \
  && rm -fR /usr/local/php/lib/php/build \
  && rm -fR /usr/local/php/var \
  && sed -i "s|^;open_basedir = .*|open_basedir = ${OPEN_BASEDIR}|" /usr/local/php/etc/php.ini \
  && sed -i "s|^;realpath_cache_ttl = |realpath_cache_ttl = |" /usr/local/php/etc/php.ini \
  && sed -i "s|^max_execution_time = .*|max_execution_time = ${MAX_EXECUTION_TIME}|" /usr/local/php/etc/php.ini \
  && sed -i "s|^max_input_time = .*|max_input_time = ${MAX_INPUT_TIME}|" /usr/local/php/etc/php.ini \
  && sed -i "s|^max_input_vars = .*|max_input_vars = ${MAX_INPUT_VARS}|" /usr/local/php/etc/php.ini \
  && sed -i "s|^;max_multipart_body_parts = .*|max_multipart_body_parts = ${MAX_MULTIPART_ODY_VARS}|" /usr/local/php/etc/php.ini \
  && sed -i "s|^memory_limit = .*|memory_limit = ${MEMORY_LIMIT}|" /usr/local/php/etc/php.ini \
  && sed -i "s|^error_reporting = .*|error_reporting = ${MAX_INPUT_VARS}|" /usr/local/php/etc/php.ini \
  && sed -i "s|^;docref_root = .*|docref_root = \"http://php.net/manual/zh/\"|" /usr/local/php/etc/php.ini \
  && sed -i "s|^;docref_ext = |docref_ext = |" /usr/local/php/etc/php.ini \
  && sed -i "s|^;error_log = php_errors.log|error_log = /dev/stderr|" /usr/local/php/etc/php.ini \
  && sed -i "s|^variables_order = .*|variables_order = ${VARIABLES_ORDER}|" /usr/local/php/etc/php.ini \
  && sed -i "s|^post_max_size = .*|post_max_size = ${POST_MAX_SIZE}|" /usr/local/php/etc/php.ini \
  && sed -i "s|^;extension_dir = \"./\"|;extension_dir = \" /usr/local/php/lib/php/extensions/no-debug-non-zts-20240924\"|" /usr/local/php/etc/php.ini \
  && sed -i "s|^;upload_tmp_dir = .*|upload_tmp_dir = /dev/shm/upload|" /usr/local/php/etc/php.ini \
  && sed -i "s|^upload_max_filesize = .*|upload_max_filesize = ${UPLOAD_MAX_FILESIZE|" /usr/local/php/etc/php.ini \
  && sed -i "s|^max_file_uploads = .*|max_file_uploads = ${MAX_FILE_UPLOADS}|" /usr/local/php/etc/php.ini \
  && sed -i "s|^;date.timezone = |date.timezone = ${TIMEZONE}|" /usr/local/php/etc/php.ini \
  && sed -i "s|^;pcre.jit=.*|pcre.jit = 1|" /usr/local/php/etc/php.ini \
  && sed -i "s|^;phar.readonly = .*|phar.readonly = ON|" /usr/local/php/etc/php.ini \
  && sed -i "s|^;session.cookie_secure = .*|session.cookie_secure = 1|" /usr/local/php/etc/php.ini \
  && sed -i "s|^session.cookie_httponly = |session.cookie_httponly = 1|" /usr/local/php/etc/php.ini \
  && sed -i "s|^;opcache.enable=.*|enable = ON|" /usr/local/php/etc/php.ini \
  && sed -i "s|^;opcache.memory_consumption=.*|opcache.memory_consumption = ${OPCACHE_MEMORY_CONSUMPTION}|" /usr/local/php/etc/php.ini \
  && sed -i "s|^;opcache.max_file_size=|opcache.max_file_size = 0|" /usr/local/php/etc/php.ini \
  && sed -i "s|^;opcache.lockfile_path=.*|opcache.lockfile_path = /tmp|" /usr/local/php/etc/php.ini


# base image
FROM alpine:3.24

ARG PHP_VERSION=

LABEL maintainer="Yong.Teng <eduosi@163.com>" \
	description="PHP ${PHP_VERSION}." \
	version="${PHP_VERSION}" \
	org.opencontainers.image.title="PHP" \
  org.opencontainers.image.description="PHP ${PHP_VERSION}" \
  org.opencontainers.image.version="${PHP_VERSION}" \
  org.opencontainers.image.url="https://hub.docker.com/eduosi/php" \
  org.opencontainers.image.source="https://www.php.net/" \
  org.opencontainers.image.licenses="PHP License"

COPY --from=builder /usr/local/php/ /usr/local/php/

ENV OPEN_NASEDIR="/data/htdocs:/data/storage:/tmp:/var/tmp/php:/var/log:/dev"
ENV MAX_EXECUTION_TIME=30 MAX_INPUT_TIME=60
ENV MAX_INPUT_VARS=1000 MAX_MULTIPART_ODY_VARS=1500
ENV MEMORY_LIMIT='128M'
ENV VARIABLES_ORDER='EGPCS'
ENV POST_MAX_SIZE='8M'
ENV UPLOAD_MAX_FILESIZE='2M' MAX_FILE_UPLOADS=20
ENV OPCACHE_MEMORY_CONSUMPTION=128

RUN set -eux \
  && apk update \
  && apk upgrade \
  && apk add --no-cache -U ca-certificates tzdata mailcap openssl gmp gettext imap libxml2 krb5 pcre2 curl enchant2 icu icu-data-full oniguruma libpq libsodium argon2-libs libxslt libzip libselinux \
  && /usr/local/php/bin/php -v \
  && ls -la /usr/local/php/* \
  && ls -la /usr/local/php/lib/php/* \
  && ls -la /usr/local/php/etc/php-fpm.d/* \