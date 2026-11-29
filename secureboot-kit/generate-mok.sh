#!/bin/bash

SB_MOK_DIR_BASE="/etc"
SB_MOK_DIR_NAME="secureboot-keys"
SB_MOK_DIR="$SB_MOK_DIR_BASE/$SB_MOK_DIR_NAME"
SB_MOK_CERTKEY_NAME="MOK"
SB_MOK_ASYMM_ALGO=rsa:4096
SB_MOK_EXPIRES=3650
SB_MOK_SUBJECT="MOK"

enforce_perms() {
	echo "enforcing correct permissions for $1..."
	chown $USER:$USER $1
	chmod 0400 $1
}

echo "checking for $SB_MOK_DIR_BASE..."

if [ ! -d $SB_MOK_DIR_BASE ]; then
	echo "you need to create $SB_MOK_DIR_BASE"
	exit 2
fi

echo "checking for $SB_MOK_DIR..."

if [ ! -d "$SB_MOK_DIR" ]; then
	echo "creating $SB_MOK_DIR"
	if ! mkdir $SB_MOK_DIR; then
		echo "unable to mkdir $SB_MOK_DIR"
		exit 3
	fi
fi

enforce_perms $SB_MOK_DIR

echo "entering directory: $SB_MOK_DIR"

pushd $SB_MOK_DIR

echo "-- generating MOK --"
echo "  * key: $SB_MOK_CERTKEY_NAME.key"
echo "  * expires: $SB_MOK_EXPIRES days"
echo "  * subject: $SB_MOK_SUBJECT"

openssl req -new \
	-x509 \
	-newkey $SB_MOK_ASYMM_ALGO \
	-keyout $SB_MOK_CERTKEY_NAME.key \
	-outform DER \
	-out $SB_MOK_CERTKEY_NAME.der \
	-nodes \
	-days $SB_MOK_EXPIRES \
	-subj "/CN=$SB_MOK_SUBJECT/"

openssl x509 \
	-inform DER \
	-in $SB_MOK_CERTKEY_NAME.der \
	-outform PEM \
	-out $SB_MOK_CERTKEY_NAME.crt

enforce_perms $SB_MOK_CERTKEY_NAME.key
enforce_perms $SB_MOK_CERTKEY_NAME.der
enforce_perms $SB_MOK_CERTKEY_NAME.crt

echo "importing MOK"
mokutil --import $SB_MOK_CERTKEY_NAME.der

echo "exiting directory: $SB_MOK_DIR"
popd
