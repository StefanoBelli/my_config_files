#!/bin/bash

ESP="/boot/efi"
PLATFORM=x86_64-efi
SBAT=/usr/share/grub/sbat.csv
GRUB_EFI=$ESP/EFI/Arch/grubx64.efi
CONFIG_GRUB_CFG_LOCATION=/boot/grub/grub.cfg
SB_DIR=/etc/secureboot-keys
NAME=MOK
ESP=/boot/efi
CERT=$SB_DIR/$NAME.crt
KEY=$SB_DIR/$NAME.key
GRUB_MODULES="
	all_video boot btrfs cat chain configfile echo efifwsetup
	efinet ext2 fat font gettext gfxmenu gfxterm
	gfxterm_background gzio halt help hfsplus iso9660 jpeg keystatus
	loadenv loopback linux ls lsefi lsefimmap lsefisystab lssal
	memdisk minicmd normal ntfs part_apple part_msdos part_gpt
	password_pbkdf2 png probe reboot regexp search search_fs_uuid
	search_fs_file search_label sleep smbios squash4 test true video
	xfs zfs zfscrypt zfsinfo cpuid play tpm cryptodisk
	gcry_arcfour gcry_blowfish gcry_camellia gcry_cast5 gcry_crc
	gcry_des gcry_dsa gcry_idea gcry_md4 gcry_md5 gcry_rfc2268
	gcry_rijndael gcry_rmd160 gcry_rsa gcry_seed gcry_serpent
	gcry_sha1 gcry_sha256 gcry_sha512 gcry_tiger gcry_twofish
	gcry_whirlpool luks lvm mdraid09 mdraid1x raid5rec raid6rec"

echo "Generating GRUB cfg $CONFIG_GRUB_CFG_LOCATION..."

grub-mkconfig \
	-o $CONFIG_GRUB_CFG_LOCATION

echo "Generating standalone GRUB bootloader..."

grub-mkstandalone \
    --format=$PLATFORM \
    --install-modules="${GRUB_MODULES}" \
    --sbat $SBAT \
    --output=$GRUB_EFI \
    $CONFIG_GRUB_CFG_LOCATION

echo "Signing GRUB EFI application..."

sbsign \
	--cert $CERT \
	--key $KEY \
	--output $GRUB_EFI \
	$GRUB_EFI

echo ""
echo " *** Don't forget to sign the kernel image! *** "
echo " *** Don't forget to use password for GRUB! *** "
echo ""
