#!/bin/bash

TOMCAT_VERSION=
JDK_VERSION=
JDK_RELEASE=

function die() {
    printf '%s: error: %s\n' "${0##*/}" "$*" >&2;
    exit 1;
}

function test() {
    JDK_MAJOR_VERSION=${JDK_VERSION%%.*}
	docker build \
        --progress=plain \
        --no-cache \
        --build-arg JDK_VERSION=${JDK_VERSION} \
        --build-arg JDK_RELEASE=${JDK_RELEASE} \
        --build-arg TOMCAT_VERSION=${TOMCAT_VERSION} \
        --force-rm \
        -t eduosi/apache-tomcat:jdk-${JDK_MAJOR_VERSION}-${TOMCAT_VERSION} .
}

function build() {
    TOMCAT_MAJOR_VERSION=${TOMCAT_VERSION%%.*}
    JDK_MAJOR_VERSION=${JDK_VERSION%%.*}
	docker buildx build \
        --platform linux/amd64,linux/arm64 \
        --build-arg JDK_VERSION=${JDK_VERSION} \
        --build-arg JDK_RELEASE=${JDK_RELEASE} \
        --build-arg TOMCAT_VERSION=${TOMCAT_VERSION} \
        -t eduosi/apache-tomcat:jdk-${JDK_MAJOR_VERSION}-${TOMCAT_VERSION} \
        -t eduosi/apache-tomcat:jdk-${JDK_MAJOR_VERSION}-${TOMCAT_MAJOR_VERSION} \
        -t eduosi/apache-tomcat:latest \
        --push .
}

function usage() {
    COMMAND="$1"

    ERROR_MSG="$2"

    if [ "$ERROR_MSG" != "" ]; then
        echo -e "\nERROR: $ERROR_MSG\n"
    fi

    if [ -z "$ACTION" ]; then
        echo "\
Usage: build.sh test | build --version version --jdk-version jdk-version --jdk-release jdk-release
"
    else
       echo "\
Usage: build.sh ${ACTION} --version version --jdk-version jdk-version --jdk-release jdk-release
"
    fi

    exit 1;
}

[ $# -gt 0 ] || usage
ACTION=$1
shift

while [ $# -gt 0 ]; do
    case "$1" in
        --version)      TOMCAT_VERSION=$2; shift 2 ;;
        --jdk-version)  JDK_VERSION=$2; shift 2 ;;
        --jdk-release)  JDK_RELEASE=$2; shift 2 ;;
        -h|--help)      usage 0 ;;
        *)              die "unknown ${ACTION} option: $1" ;;
    esac
done

if [ -z "$TOMCAT_VERSION" ]; then
    usage
fi

if [ -z "$JDK_VERSION" ]; then
    usage
fi

if [ -z "$JDK_RELEASE" ]; then
    usage
fi

case "$ACTION" in
    test)  test ;;
    build)  build ;;
    -h|--help) usage ;;
    *) die "unknown action '$ACTION'; expected test|build" ;;
esac