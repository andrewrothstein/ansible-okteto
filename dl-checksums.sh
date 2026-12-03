#!/bin/sh
set -e
readonly MIRROR=https://github.com/okteto/okteto/releases/download

dl () {
    ver=$1
    os=$2
    arch=$3
    platform="${os}-${arch}"

    url="${MIRROR}/${ver}/okteto-${platform}.sha256"
    sum=$(curl -fsSL --proto '=https' --tlsv1.2 "$url" | awk 'NR == 1 {print $1}')
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "no valid sha256 at ${url}" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver() {
    ver=$1
    printf "  '%s':\n" "$ver"
    dl "$ver" Darwin arm64
    dl "$ver" Darwin x86_64
    dl "$ver" Linux arm64
    dl "$ver" Linux x86_64
}

for v in "${@:-3.25.0}"; do
    dl_ver "$v"
done
