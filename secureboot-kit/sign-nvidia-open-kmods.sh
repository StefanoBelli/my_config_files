#!/bin/bash

SBDIR=/etc/secureboot-keys
MOKNAME=MOK
HASH_ALGO=sha256
MOD_COMP=.zst
KEY=$SBDIR/$MOKNAME.key
CERT=$SBDIR/$MOKNAME.crt
KVER=$(</usr/src/linux/version)

extract() {
	echo "extracting $1..."
	unzstd --rm $1
}

sign() {
	echo "signing $1..."
    /lib/modules/$KVER/build/scripts/sign-file $HASH_ALGO \
        $KEY \
        $CERT \
        $1
}

compress() {
	echo "compressing $1..."
	zstd --rm $1
}

echo "kernel version: $KVER"

cd $(dirname $(modinfo -n nvidia))

for mod in *.ko${MOD_COMP}; do
    base="${mod%${MOD_COMP}}"
    extract $mod
    sign $base
    compress $base
    echo ""
done
