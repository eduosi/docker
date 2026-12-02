#!/bin/sh

set -eux

SELF_DIR=$(cd "$(dirname "$0")" && pwd)
OUT_DIR="/app"

function die() {
	printf '%s: error: %s\n' "${0##*/}" "$*" >&2;
	exit 1;
}
function info() {
	printf '\033[1;34m==>\033[0m %s\n' "$*";
}
function warn() {
	printf '\033[1;33m==>\033[0m %s\n' "$*" >&2;
}

ONLY=""
DOWNLOAD_TRIES=3
DOWNLOAD_DELAY=3

if command -v curl >/dev/null 2>&1; then
    # $3 carries the per-attempt options chosen by download(); it is deliberately
    # unquoted so that an empty value adds no argument at all.
    # shellcheck disable=SC2086
    fetch_to() { curl -fsSL --connect-timeout 20 --retry 2 --retry-delay 2 ${3:-} -o "$2" "$1"; }
elif command -v wget >/dev/null 2>&1; then
    # wget only speaks HTTP/1.1, so it ignores $3.
    fetch_to() { wget -q --timeout=20 --tries=2 --waitretry=2 -O "$2" "$1"; }
else
    die "neither curl nor wget found"
fi

. "$SELF_DIR/deps.env"

function download() {
    _try=1
    while :; do
        # Networks that truncate HTTP/2 streams are usually fine over HTTP/1.1,
        # so retries drop to it.  The first attempt keeps HTTP/2, which is
        # faster where it works.
        if [ "$_try" = 1 ]; then
            _opt=""
        else
            _opt="--http1.1"
        fi
        if fetch_to "$1" "$2" "$_opt"; then
            return 0
        fi
        rm -f "$2"
        if [ "$_try" -ge "$DOWNLOAD_TRIES" ]; then
            return 1
        fi
        warn "download failed, retrying in ${DOWNLOAD_DELAY}s ($_try/$DOWNLOAD_TRIES)"
        _try=$((_try + 1))
        sleep "$DOWNLOAD_DELAY"
    done
}

ids=${ONLY:-$TENGINE_DEP_IDS}

for id in $ids; do
    eval "spec=\${dep_$id:-}"
    [ -n "$spec" ] || die "unknown dependency id '$id' (not in deps.env)"

    # shellcheck disable=SC2086  # deliberate word splitting of the 4 fields
    set -- $spec
    repo=$1
    tag=$2

    tarball="$OUT_DIR/$id-$tag.tar.gz"
    url="https://github.com/$repo/archive/refs/tags/$tag.tar.gz"

    if [ ! -f "$tarball" ]; then
        info "fetching $repo@$tag"
        download "$url" "$tarball" || die "download failed: $url"
    fi
done

info "dependencies verified in $OUT_DIR"