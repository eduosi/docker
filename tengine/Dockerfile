# base image
FROM --platform=$BUILDPLATFORM alpine:3.24 AS builder

ARG TENGINE_VERSION=dev
ARG TENGINE_INSTALL_DIR=/usr/local/tengine
ARG TENGINE_TMP_DIR=/var/tmp/tengine

WORKDIR /app

COPY sysctl.d/* /etc/sysctl.d/
COPY build /app/build
COPY entrypoint.sh /tmp/entrypoint.sh

RUN set -eux \
	&& echo "https://mirrors.aliyun.com/alpine/v3.24/main" > /etc/apk/repositories	\
	&& echo "https://mirrors.aliyun.com/alpine/v3.24/community" >> /etc/apk/repositories \
	&& apk update \
	&& apk upgrade \
	&& apk add --no-cache -U --virtual .build-deps linux-headers g++ make cmake autoconf file pcre2-dev openssl-dev gd-dev geoip-dev zstd-dev curl \
   	&& sh build/fetch-deps.sh \
   	&& sh build/build-deps.sh

RUN set -eux \
	&& wget https://github.com/alibaba/tengine/archive/refs/tags/${TENGINE_VERSION}.tar.gz -O tengine-${TENGINE_VERSION}.tar.gz \
	&& tar -xzf tengine-${TENGINE_VERSION}.tar.gz

RUN set -eux \
	&& cd /app/tengine-${TENGINE_VERSION} \
	&& . /app/dist/deps-build/deps-env.sh \
	&& ./configure \
        --prefix=${TENGINE_INSTALL_DIR} \
        --pid-path=/var/run/tengine.pid \
       	--lock-path=/run/lock/tengine.lock \
       	--conf-path=${TENGINE_INSTALL_DIR}/conf/tengine.conf \
       	--user=tengine \
       	--group=tengine \
        --with-cc-opt="-Wno-error" \
        --with-ld-opt="-Wl,-rpath,${TENGINE_LIB_DIR}" \
       	--http-client-body-temp-path=${TENGINE_TMP_DIR}/client_body_temp \
       	--http-proxy-temp-path=${TENGINE_TMP_DIR}/proxy_temp \
        --http-fastcgi-temp-path=${TENGINE_TMP_DIR}/fastcgi_temp \
       	--http-scgi-temp-path=${TENGINE_TMP_DIR}/scgi_temp \
       	--http-uwsgi-temp-path=${TENGINE_TMP_DIR}/uwsgi_temp \
       	--http-log-path=/dev/stdout \
       	--error-log-path=/dev/stderr \
       	--with-threads \
       	--with-file-aio \
		--with-http_ssl_module \
		--with-http_v2_module \
		--with-http_realip_module \
		--with-http_image_filter_module \
		--with-http_geoip_module \
		--with-http_secure_link_module \
		--with-http_slice_module \
		--with-http_json_module \
		--with-http_sub_module \
		--with-http_stub_status_module \
		--with-http_gunzip_module \
		--with-http_gzip_static_module \
		--without-poll_module \
		--without-select_module \
		--without-http_auth_basic_module \
		--without-http_scgi_module \
		--without-http_memcached_module \
		--without-http_upstream_keepalive_module \
		--with-jemalloc=${JEMALLOC_SRC} \
		--with-lua-inc=/usr/include \
		--with-lua-lib=/usr/lib \
		--with-luajit-inc=${LUAJIT_INC} \
		--with-luajit-lib=${LUAJIT_LIB} \
		--with-pcre \
        --with-pcre-jit \
        --with-openssl=${TENGINE_TONGSUO_SRC} \
        --with-openssl-opt="--api=1.1.1 enable-ntls no-tests" \
        --with-zlib=${ZLIB_SRC} \
        --with-zlib-opt="-O3 -march=native -fPIC" \
        --with-xquic-inc=${TENGINE_XQUIC_INC} \
        --with-xquic-lib=${TENGINE_XQUIC_LIB} \
        --with-xquic-rpath=${TENGINE_XQUIC_RPATH} \
        --add-module=./modules/ngx_zstd \
		--add-module=./modules/ngx_tongsuo_ntls \
		--add-module=./modules/ngx_http_lua_module \
		--add-module=./modules/ngx_http_xquic_module \
		--add-module=./modules/ngx_http_concat_module \
		--add-module=./modules/ngx_http_upstream_check_module \
		--add-module=./modules/ngx_http_upstream_consistent_hash_module \
		--add-module=./modules/ngx_http_upstream_dynamic_module \
		--add-module=./modules/ngx_http_upstream_dyups_module \
		--add-module=./modules/ngx_http_upstream_iwrr_module \
		--add-module=./modules/ngx_http_upstream_keepalive_module \
		--add-module=./modules/ngx_http_upstream_session_sticky_module \
		--add-module=./modules/ngx_http_upstream_vnswrr_module \
		--add-module=./modules/ngx_http_user_agent_module \
	&& make -j"$(nproc)" \
	&& make install

RUN set -eux \
	&& rm -fR /usr/local/tengine/html \
	&& rm -fR /usr/local/tengine/conf/nginx.conf \
	&& rm -fR /usr/local/tengine/conf/*.default \
	&& rm -fR /usr/local/tengine/conf/fastcgi.conf \
	&& rm -fR /usr/local/tengine/conf/fastcgi_params \
	&& rm -fR /usr/local/tengine/conf/scgi_params \
	&& rm -fR /usr/local/tengine/conf/uwsgi_params \
	&& rm -fR /usr/local/tengine/conf/uwsgi_params \
	&& rm -fR /usr/local/tengine/conf/uwsgi_params \
	&& install -d /usr/local/tengine/conf/vhosts \
	&& install -m 0755 /tmp/entrypoint.sh /entrypoint.sh \
	&& /usr/local/tengine/sbin/tengine -V

COPY conf/tengine.conf /usr/local/tengine/conf/
COPY conf/conf.d /usr/local/tengine/conf/conf.d


# base image
FROM alpine:3.24

ARG TENGINE_VERSION=dev

LABEL maintainer="Yong.Teng <eduosi@163.com>" \
	description="Tengine web server with Lua, Tongsuo (NTLS), xquic (QUIC/HTTP-3), GD and GeoIP." \
	version="${TENGINE_VERSION}" \
	org.opencontainers.image.title="Tengine" \
   	org.opencontainers.image.description="Tengine web server with Lua, Tongsuo (NTLS), xquic (QUIC/HTTP-3), GD and GeoIP" \
   	org.opencontainers.image.version="${TENGINE_VERSION}" \
   	org.opencontainers.image.url="https://hub.docker.com/eduosi/tengine" \
   	org.opencontainers.image.source="https://github.com/alibaba/tengine" \
   	org.opencontainers.image.licenses="BSD-2-Clause AND Apache-2.0 AND MIT"

COPY --from=builder /usr/local/tengine/ /usr/local/tengine/
COPY --from=builder /etc/sysctl.d/ /etc/sysctl.d/
COPY --from=builder /usr/share/tengine/ /usr/share/tengine/
COPY --from=builder /usr/lib/tengine/ /usr/lib/tengine/
COPY --from=builder /entrypoint.sh /

ENV TIME_ZONE=Asia/Shanghai LANG=zh_CN.UTF-8

ENV THREAD_POOL_NAME=default THREAD_MAX_QUEUE=65536

ENV EVENT_TYPE=epoll EVENT_MULTI_ACCEPT=on EVENT_ACCEPT_MUTEX=off WORKER_CONNECTIONS=65535 WORKER_RLIMIT_NOFILE=65535

ENV SENDFILE=on TCP_NOPUSH=on TCP_NODELAY=on

ENV DEFAULT_TYPE=text/html CHARSET=UTF-8

ENV KEEPALIVE_TIMEOUT=60 KEEPALIVE_REQUESTS=102400

ENV SERVER_NAMES_HASH_MAX_SIZE=512 HASH_BUCKET_SIZE=128 HASH_MAX_SIZE=2048

ENV CLIENT_MAX_BODY_SIZE=10m CLIENT_BODY_BUFFER_SIZE=512k

ENV CLIENT_HEADER_TIMEOUT=3s CLIENT_BODY_TIMEOUT=10s SEND_TIMEOUT=10s

ENV OPEN_FILE_CACHE_MAX=10000 OPEN_FILE_CACHE_INACTIVE=30s OPEN_FILE_CACHE_VALID=30s OPEN_FILE_CACHE_MIN_USES=2 OPEN_FILE_CACHE_ERRORS=on

ENV HTTP_CONCAT=on HTTP_CONCAT_MAX_FILES=30

ENV GZIP_MIN_LENGTH=1k GZIP_BUFFERS_NUMBER=32 GZIP_BUFFERS_SIZE=4k GZIP_COMP_LEVEL=6

ENV CLIENT_IP_HEADER_NAME=http_x_forwarded_for REQUEST_ID_HEADER_NAME=http_x_request_id

ENV NTLS_ENABLE=on SSL_PROTOCOLS="TLSv1.1 TLSv1.2 TLSv1.3 SSLv2 SSLv3" SSL_CIPHERS="ECDHE-SM2-WITH-SM4-SM3:ECC-SM2-SM4-CBC-SM3:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-RSA-AES256-GCM-SHA384:HIGH:!aNULL:!MD5" SSL_PREFER_SERVER_CIPHERS=on SSL_STAPLING=on SSL_STAPLING_VERIFY=on SSL_SESSION_TIMEOUT=60m SSL_SESSION_TICKETS=on

ENV PROXY_CONNECT_TIMEOUT=3s PROXY_READ_TIMEOUT=120s PROXY_SEND_TIMEOUT=120s PROXY_BUFFER_SIZE=16k PROXY_BUFFERS_NUMBER=8 PROXY_BUFFERS_SIZE=32k PROXY_BUSY_BUFFERS_SIZE=128k PROXY_BUFFERING=off PROXY_REQUEST_BUFFERING=off PROXY_CACHE_LEVELS="1:2" PROXY_CACHE_ZONE_NAME=cache_zone PROXY_CACHE_ZONE_SIZE=200m PROXY_CACHE_INACTIVE=1d PROXY_CACHE_MAX_SIZE=1g

RUN set -eux \
	&& echo "https://mirrors.aliyun.com/alpine/v3.24/main" > /etc/apk/repositories	\
	&& echo "https://mirrors.aliyun.com/alpine/v3.24/community" >> /etc/apk/repositories \
	&& apk update \
	&& apk upgrade \
	&& apk add --no-cache -U bash gettext-envsubst zstd ca-certificates tzdata pcre2 zlib gd geoip \
   	&& addgroup -S tengine \
   	&& adduser -S -D -H -G tengine -s /sbin/nologin -g "Tengine web server" tengine \
	&& install -d -m 0755 -o tengine -g tengine /var/tmp/tengine/proxy_temp \
	&& install -d -m 0755 -o tengine -g tengine /var/tmp/tengine/fastcgi_temp \
	&& install -d -m 0755 -o tengine -g tengine /var/tmp/tengine/uwsgi_temp \
	&& install -d -m 0755 -o tengine -g tengine /var/tmp/tengine/scgi_temp \
	&& install -d -m 0755 -o tengine -g tengine /var/tmp/tengine/proxy_temp_dir \
	&& install -d -m 0755 -o tengine -g tengine /var/tmp/tengine/client_body_temp \
	&& cp /usr/share/zoneinfo/$TIME_ZONE /etc/localtime \
	&& echo $TIME_ZONE > /etc/timezone \
	&& rm -rR /var/cache/apk/*

# 443/udp carries QUIC / HTTP-3.
EXPOSE 80 443 443/udp

# SIGQUIT is Tengine's graceful shutdown signal.
STOPSIGNAL SIGQUIT

ENTRYPOINT ["/entrypoint.sh"]
CMD [ "/usr/local/tengine/sbin/tengine", "-g", "daemon off;" ]