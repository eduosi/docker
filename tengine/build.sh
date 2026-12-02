#!/bin/bash

TENGINE_VERSION=3.2.0-rc6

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

	echo "\
Usage: build.sh [test | build]
"
}

if [ $# -gt 0 ]; then
    COMMAND="$1"
    shift
else
    usage ""
    exit;
fi

if [ "$COMMAND" = "test" ]; then
	test
elif [ "$COMMAND" = "build" ]; then
	build
else
    usage "" "$COMMAND is not a valid command!"
    exit 1;
fi