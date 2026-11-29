#!/bin/bash

ESP=/boot/efi
PART=1
DISK=/dev/sdb
BASE_SHIM_SIGNED=/usr/share/shim-signed
SHIMX64EFI=/EFI/Arch/shimx64.efi
MMX64EFI=/EFI/Arch/mmx64.efi
LABEL=Shim

#if [[ $1 != "copy-only" ]]; then
#	yay -S --noconfirm shim-signed-bin
#fi

echo "copying shim EFI executables..."

cp -v $BASE_SHIM_SIGNED/shimx64.efi $ESP$SHIMX64EFI
cp -v $BASE_SHIM_SIGNED/mmx64.efi $ESP$MMX64EFI

if [[ $1 != "copy-only" ]]; then
	ldr=${SHIMX64EFI////\\}

	echo "efibootmgr label: $LABEL, disk: $DISK, part: $PART, loader: $ldr"

	efibootmgr \
		--create \
		--label $LABEL \
		--disk $DISK \
		--part $PART \
		--loader $ldr
fi
