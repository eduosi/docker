# base image
FROM --platform=$BUILDPLATFORM alpine:3.24 AS builder

ARG TARGETARCH
ARG JDK_VERSION=
ARG JAVA_MAJOR_VERSION=${JDK_VERSION%%.*}
ARG JDK_RELEASE=

WORKDIR /app

RUN set -eux \
	&& case "$TARGETARCH" in \
      amd64) \
        JDK_FILENAME="OpenJDK${JAVA_MAJOR_VERSION}U-jre_x64_alpine-linux_hotspot_${JDK_VERSION}_${JDK_RELEASE}.tar.gz" ;; \
      arm64) \
        JDK_FILENAME="OpenJDK${JAVA_MAJOR_VERSION}U-jre_aarch64_alpine-linux_hotspot_${JDK_VERSION}_${JDK_RELEASE}.tar.gz" ;; \
      *) \
        echo "Unsupported architecture: $TARGETARCH" && exit 1 ;; \
    esac \
   	&& wget "https://github.com/adoptium/temurin${JAVA_MAJOR_VERSION}-binaries/releases/download/jdk-${JDK_VERSION}%2B${JDK_RELEASE}/${JDK_FILENAME}" \
   	&& tar zxvf ${JDK_FILENAME}

RUN set -eux \
	&& mv jdk-${JDK_VERSION}+${JDK_RELEASE}-jre jdk-${JDK_VERSION} \
   	&& mv jdk-${JDK_VERSION}/conf/sdp/sdp.conf.template jdk-${JDK_VERSION}/conf/sdp/sdp.conf \
   	&& install -d jdk-${JDK_VERSION}/bin.new \
   	&& echo "#!/bin/sh" > /etc/profile.d/jdk.sh \
   	&& echo "export JAVA_HOME=/usr/local/jdk-${JDK_VERSION}" >> /etc/profile.d/jdk.sh \
   	&& echo "export PATH=\${PATH}:\${JAVA_HOME}/bin" >> /etc/profile.d/jdk.sh


# base image
FROM alpine:3.24

ARG JDK_VERSION=

LABEL maintainer="Yong.Teng <eduosi@163.com>" \
	description="OpenJDK JDK ${JDK_VERSION}." \
	version="${JDK_VERSION}" \
	org.opencontainers.image.title="OpenJDK" \
   	org.opencontainers.image.description="OpenJD ${JDK_VERSION}" \
   	org.opencontainers.image.version="${JDK_VERSION}" \
   	org.opencontainers.image.url="https://hub.docker.com/eduosi/openjdk" \
   	org.opencontainers.image.source="https://jdk.java.net/" \
   	org.opencontainers.image.licenses="GPLv2 AND CE"

COPY --from=builder /app/jdk-${JDK_VERSION}/ /usr/local/jdk-${JDK_VERSION}/
COPY --from=builder /etc/profile.d/jdk.sh /etc/profile.d/jdk.sh

RUN set -eux \
	&& echo "https://mirrors.aliyun.com/alpine/v3.24/main" > /etc/apk/repositories	\
	&& echo "https://mirrors.aliyun.com/alpine/v3.24/community" >> /etc/apk/repositories