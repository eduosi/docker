ARG JDK_VERSION=

# base image
FROM alpine:3.24 AS builder

ARG TARGETARCH
ARG JDK_VERSION=
ARG JDK_MAJOR_VERSION=${JDK_VERSION%%.*}
ARG JDK_RELEASE=
ARG TOMCAT_VERSION=
ARG TOMCAT_MAJOR_VERSION=${TOMCAT_VERSION%%.*}

WORKDIR /app

COPY sysctl.d/* /etc/sysctl.d/
COPY entrypoint.sh /tmp/entrypoint.sh

RUN set -eux \
	&& echo "https://cdn.alpinelinux.org/v3.24/main" > /etc/apk/repositories	\
	&& echo "https://cdn.alpinelinux.org/v3.24/community" >> /etc/apk/repositories \
	&& apk update \
	&& apk upgrade \
	&& apk add --no-cache -U --virtual .build-deps gcc g++ make apr-dev apr-util-dev openssl-dev \
	&& install -m 0755 /tmp/entrypoint.sh /entrypoint.sh

RUN set -eux \
	&& case "$TARGETARCH" in \
      amd64) \
        JDK_FILENAME="OpenJDK${JDK_MAJOR_VERSION}U-jdk_x64_alpine-linux_hotspot_${JDK_VERSION}_${JDK_RELEASE}.tar.gz" ;; \
      arm64) \
        JDK_FILENAME="OpenJDK${JDK_MAJOR_VERSION}U-jdk_aarch64_alpine-linux_hotspot_${JDK_VERSION}_${JDK_RELEASE}.tar.gz" ;; \
      *) \
        echo "Unsupported architecture: $TARGETARCH" && exit 1 ;; \
    esac \
   	&& wget "https://github.com/adoptium/temurin${JDK_MAJOR_VERSION}-binaries/releases/download/jdk-${JDK_VERSION}%2B${JDK_RELEASE}/${JDK_FILENAME}" \
   	&& tar zxvf ${JDK_FILENAME} \
	&& mv jdk-${JDK_VERSION}+${JDK_RELEASE} /usr/local/jdk-${JDK_VERSION}

RUN set -eux \
   	&& wget https://archive.apache.org/dist/tomcat/tomcat-${TOMCAT_MAJOR_VERSION}/v${TOMCAT_VERSION}/bin/apache-tomcat-${TOMCAT_VERSION}.tar.gz \
   	&& tar zxvf apache-tomcat-${TOMCAT_VERSION}.tar.gz

RUN set -eux \
   	&& cd apache-tomcat-${TOMCAT_VERSION}/bin \
   	&& tar zxvf tomcat-native.tar.gz \
   	&& cd tomcat-native-*-src/native \
   	&& ls -la /usr/local/jdk-${JDK_VERSION} \
   	&& ./configure --prefix=/usr/local/apache-tomcat-native --with-java-home=/usr/local/jdk-${JDK_VERSION} --with-apr=/usr --with-ssl=/usr \
	&& make -j"$(nproc)" \
	&& make install

RUN set -eux \
	&& sed 's#${catalina\.base}/logs#/var/log/apache-tomcat#g' /app/apache-tomcat-${TOMCAT_VERSION}/conf/logging.properties \
	&& sed -i '\#\[\/manager\]#d' /app/apache-tomcat-${TOMCAT_VERSION}/conf/logging.properties \
	&& sed -i '\#\[\/host-manager\]#d' /app/apache-tomcat-${TOMCAT_VERSION}/conf/logging.properties \
   	&& rm -fR /app/apache-tomcat-${TOMCAT_VERSION}/lib/src.zip \
   	&& rm -fR /app/apache-tomcat-${TOMCAT_VERSION}/logs \
   	&& rm -fR /app/apache-tomcat-${TOMCAT_VERSION}/temp \
   	&& rm -fR /app/apache-tomcat-${TOMCAT_VERSION}/webapps \
   	&& rm -fR /app/apache-tomcat-${TOMCAT_VERSION}/work \
   	&& rm -fR /app/apache-tomcat-${TOMCAT_VERSION}/RUNNING.txt \
   	&& rm -fR /app/apache-tomcat-${TOMCAT_VERSION}/bin/*.bat \
   	&& rm -fR /app/apache-tomcat-${TOMCAT_VERSION}/bin/*.tar.gz \
   	&& rm -fR /app/apache-tomcat-${TOMCAT_VERSION}/bin/tomcat-native-*-src \
   	&& echo "#!/bin/sh" > /etc/profile.d/tomcat-native.sh \
   	&& echo "export LD_LIBRARY_PATH=\${LD_LIBRARY_PATH}:/usr/local/apache-tomcat-native/lib" >> /etc/profile.d/tomcat-native.sh


# base image
FROM eduosi/openjdk:${JDK_MAJOR_VERSION}

ARG TOMCAT_VERSION=

LABEL maintainer="Yong.Teng <eduosi@163.com>" \
	description="Apache Tomcat ${TOMCAT_VERSION}." \
	version="${TOMCAT_VERSION}" \
	org.opencontainers.image.title="Apache Tomcat" \
   	org.opencontainers.image.description="Apache Tomcat ${TOMCAT_VERSION}" \
   	org.opencontainers.image.version="${TOMCAT_VERSION}" \
   	org.opencontainers.image.url="https://hub.docker.com/eduosi/tomcat" \
   	org.opencontainers.image.source="https://tomcat.apache.org/" \
   	org.opencontainers.image.licenses="Apache License v2"

ENV THREAD_POOL_MIN_SPARETHREADS=25 THREAD_POOL_MAX_THREADS=500 THREAD_POOL_MAX_QUEUE_SIZE=100 THREAD_POOL_MAX_IDLE_TIME=50000 EXECUTOR_TERMINATION_TIMEOUT_MILLIS=5000
ENV CONNECTOR_CONNECTION_TIMEOUT=10000 CONNECTOR_MAX_KEEPALIVE_REQUESTS=250 CONNECTOR_BUFFER_SIZE=8192 CONNECTOR_ACCEPT_COUNT=1000

ENV CATALINA_TMPDIR=/var/tmp/apache-tomcat

COPY --from=builder /app/apache-tomcat-${TOMCAT_VERSION}/ /usr/local/apache-tomcat/
COPY --from=builder /usr/local/apache-tomcat-native/ /usr/local/apache-tomcat-native/
COPY --from=builder /etc/sysctl.d/ /etc/sysctl.d/
COPY --from=builder /etc/profile.d/tomcat-native.sh /etc/profile.d/
# COPY --from=builder /entrypoint.sh /

COPY entrypoint.sh /

WORKDIR /data/project

RUN set -eux \
	&& echo "https://cdn.alpinelinux.org/v3.24/main" > /etc/apk/repositories	\
	&& echo "https://cdn.alpinelinux.org/v3.24/community" >> /etc/apk/repositories \
	&& apk update \
	&& apk upgrade \
	&& apk add --no-cache -U ca-certificates tzdata perl mailcap apr apr-util openssl \
	&& install -d /var/log/apache-tomcat \
	&& chmod +x /entrypoint.sh \
	&& rm -rR /var/cache/apk/*

EXPOSE 8080

# SIGQUIT is Apache Tomcat's graceful shutdown signal.
STOPSIGNAL SIGQUIT

ENTRYPOINT ["/entrypoint.sh"]
CMD [ "/usr/local/apache-tomcat/bin/catalina.sh", "run" ]