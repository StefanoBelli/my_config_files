#!/bin/bash

SBDIR=/etc/secureboot-keys
MOKNAME=MOK
HASH_ALGO=sha256
MOD_COMP=.zst
KEY=$SBDIR/$MOKNAME.key
CERT=$SBDIR/$MOKNAME.crt
KVER=$(</usr/src/linux/version)
SIGN_FILE=/lib/modules/$KVER/build/scripts/sign-file
EXTRA_MODULES=/lib/modules/$KVER/extramodules

# depending on compression algo, change here
extract() {
	echo "extracting $1..."
	unzstd --rm $1 
}

sign() {
	echo "signing $1..."
    $SIGN_FILE $HASH_ALGO \
        $KEY \
        $CERT \
        $1
}

# depending on compression algo, change here
compress() {
	echo "compressing $1..."
	zstd --rm $1
}

echo " -- kernel version: $KVER"
echo "   --> sign-file: $SIGN_FILE"
echo "   --> extramodules: $EXTRA_MODULES"

cd $EXTRA_MODULES

for mod in *.ko${MOD_COMP}; do
    base="${mod%${MOD_COMP}}"
    extract $mod
    sign $base
    compress $base
    echo ""
done
