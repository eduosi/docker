ARG JDK_VERSION=

# base image
FROM alpine:3.25 AS builder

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
  && cat /app/apache-tomcat-${TOMCAT_VERSION}/conf/logging.properties