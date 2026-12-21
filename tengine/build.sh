#!/bin/bash

TENGINE_VERSION=

function die() {
    printf '%s: error: %s\n' "${0##*/}" "$*" >&2;
    exit 1;
}

function test() {
	docker build --build-arg TENGINE_VERSION=${TENGINE_VERSION} --force-rm -t eduosi/tengine:${TENGINE_VERSION} .
}

function build() {
	docker buildx build --platform linux/amd64,linux/arm64 --build-arg TENGINE_VERSION=${TENGINE_VERSION} -t eduosi/tengine:${TENGINE_VERSION} -t eduosi/tengine:latest --push .
}

function usage() {
    COMMAND="$1"

    ERROR_MSG="$2"

    if [ "$ERROR_MSG" != "" ]; then
        echo -e "\nERROR: $ERROR_MSG\n"
    fi

    if [ -z "$ACTION" ]; then
        echo "\
Usage: build.sh test | build --version version
"
    else
       echo "\
Usage: build.sh ${ACTION} --version version
"
    fi

    exit 1;
}

[ $# -gt 0 ] || usage
ACTION=$1
shift

while [ $# -gt 0 ]; do
    case "$1" in
        --version)  TENGINE_VERSION=$2; shift 2 ;;
        -h|--help)  usage 0 ;;
        *)          die "unknown option: $1" ;;
    esac
done

if [ -z "$TENGINE_VERSION" ]; then
    usage
fi

case "$ACTION" in
    test)  test ;;
    build)  build ;;
    -h|--help) usage ;;
    *) die "unknown action '$ACTION'; expected test|build" ;;
esac