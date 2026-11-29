#!/bin/bash

SB_DIR=/etc/secureboot-keys
NAME=MOK
ESP=/boot/efi
CERT=$SB_DIR/$NAME.crt
KEY=$SB_DIR/$NAME.key
KERNEL_IMAGE=/boot/vmlinuz-linux

echo "Signing kernel image: $KERNEL_IMAGE..."

sbsign \
	--cert $CERT \
	--key $KEY \
	--output $KERNEL_IMAGE \
	$KERNEL_IMAGE

echo ""
echo " *** Don't forget to lockdown the kernel! *** "
echo " *** Don't forget to sign the out-of-tree kernel modules! *** "
echo ""
