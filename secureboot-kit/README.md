# SecureBoot Kit

Stuff I use to setup secure boot manually.

 * **Shim**
 * **GRUB standalone**
 * **Signed kernel image**
 * **Signed NVIDIA drivers**

 ```# make install``` installs the scripts and the pacman hooks.
 
 ```# make unistall``` does the exact opposite.

 | Component       | Who checks    | Key                      | Description                                                       |
 | --------------- | ------------- | ------------------------ | ----------------------------------------------------------------- |
 | Shim            | UEFI firmware | Microsoft signing key    | none                                                              |
 | GRUB standalone | Shim          | Machine Owner Key (MOK)  | none                                                              |
 | Kernel image    | GRUB/Shim     | Machine Owner Key (MOK)  | GRUB signature checking enforced through Shim (```shim_lock```)   |
 | NVIDIA drivers  | Linux kernel  | Machine Owner Key (MOK)  | Kernel-specific signing infrastructure, same key as for MOK       |

## ```generate-mok.sh```

Generates and enrolls MOK, requires restart in order for Shim to complete the operation.

**This has to be run only once (at secure boot setup)**.

## ```install-grub-mkstandalone.sh```

Generates a grub config (```/boot/grub/grub.cfg```) according to ```/etc/defaults/grub``` specifications,
then the standalone GRUB EFI executable (comprising both the config and the modules) and finally signs (with the MOK) the
EFI executable which will be run by Shim.

**This has to be run at secure boot setup, when changing the GRUB config (e.g. kernel cmdline changes) and upon GRUB updates**.

## ```install-shim.sh```

This script can be run in two modes:
 * Setup mode: using yay (an AUR helper), installs ```shim-signed-bin```, then copies the ```shimx64.efi``` 
 (and its MOK manager, ```mmx64.efi```) executable in the ESP, then configures EFI boot entries (using ```efibootmgr```).

 * Updates mode: only copies the ```shimx64.efi``` and ```mmx64.efi``` into the ESP. Assumes EFI boot settings are already ok.

## ```sign-kernel-image.sh```

Signs the ```/boot/vmlinuz-linux``` kernel image. Relies on ```sbsign```.

**This has to be run at secure boot setup and when there is a kernel image reinstall/update**.

## ```sign-nvidia-open-kmods.sh```

Signs the kernel NVIDIA kernel modules. Relies on the ```sign-file``` script (provided along with the kernel sources).

Works by referencing ```/lib/modules/$(uname -r)/...``` or by specifying the kernel version manually (useful on linux package upgrades)
via STDIN, rather than cmdline upgrades (caused by ```NeedsTargets```).

**This has to be run at secure boot setup, when there is a driver update/reinstall**.

### Check signatures

Use ```sbverify --cert </path/to/MOK.crt> <image>```

### Pacman hooks

Pacman hooks allow us to implement the above explained behavior. 

**NOTE**: there should be no need to re-sign out-of-tree modules when the kernel itself upgrades, since the oot modules packages are aligned
to the linux package version.

### Kernel lockdown

Ensure kernel lockdown is enabled: this ensures, among other things, that only signed modules can be loaded into the kernel.

## Unified Kernel Images (UKIs)

Mainly I don't use UKIs, but a script is provided to allow ```mkinitcpio``` to move and sign the UKI to ```$esp/EFI/Shim/grubx64.efi``` to
let Shim chainload it. 

This requires you to change the default ```linux.preset``` to tell ```mkinitcpio``` to generate the UKI
(see ```/etc/mkinitcpio.d/linux.preset```), and don't forget to specify the kernel cmdline (I do it by editing ```/etc/kernel/cmdline```).

**NOTE**: every time the Linux kernel is updated (Arch ```linux``` package), the initramfs is regenerated!

**NOTE1**: You'll need to install UKI support manually.
