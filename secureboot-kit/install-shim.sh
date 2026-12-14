#!/bin/bash

ESP=/boot/efi
PART=1
DISK=/dev/nvme0n1
BASE_SHIM_SIGNED=/usr/share/shim-signed
EFIDIR="/EFI/Shim"
SHIMX64EFI=$EFIDIR/shimx64.efi
MMX64EFI=$EFIDIR/mmx64.efi
LABEL="yessecboot Shim"

#if [[ $1 != "copy-only" ]]; then
#	yay -S --noconfirm shim-signed-bin
#fi

echo "making sure $ESP$EFIDIR exists..."

mkdir -pv $ESP$EFIDIR

echo "copying shim EFI executables..."

cp -v $BASE_SHIM_SIGNED/shimx64.efi $ESP$SHIMX64EFI
cp -v $BASE_SHIM_SIGNED/mmx64.efi $ESP$MMX64EFI

if [[ $1 != "copy-only" ]]; then
	ldr=${SHIMX64EFI////\\}

	echo "efibootmgr label: $LABEL, disk: $DISK, part: $PART, loader: $ldr"

	efibootmgr \
		--create \
		--label "$LABEL" \
		--disk $DISK \
		--part $PART \
		--loader "$ldr"
fi
