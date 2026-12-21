#!/bin/sh

if [ ! -z "$TIME_ZONE" ]; then
	zone_file_path="/usr/share/zoneinfo/${TIME_ZONE}"

	if [ -f "$zone_file_path" ]; then
		install ${zone_file_path} /etc/localtime
		echo $TIME_ZONE > /etc/timezone
	else
	    echo "Invalid time zone: ${TIME_ZONE}"
	    exit 1;
	fi
fi

ulimit -n 655350
ulimit -u 655350


CONFIG_DIR="/usr/local/tengine/conf"

function replace_variables() {
	VARS=$(printf '${%s} ' $(env | cut -d= -f1))

	find ${CONFIG_DIR} -type f | while read -r file; do
    	# 使用临时文件避免直接重定向导致原文件内容被清空
    	envsubst "$VARS" < "$file" > "$file.tmp" && mv "$file.tmp" "$file"
	done
}


if [ "x$THREAD_THREADS" = 'x' ]; then
	THREADS=`nproc --all`
    THREADS=$(( THREADS * 2 ))
	export THREAD_THREADS=$THREADS
fi

replace_variables

exec "$@"