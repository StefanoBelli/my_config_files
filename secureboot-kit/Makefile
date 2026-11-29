PREFIX=/usr/bin
USER_PACMAN_HOOKS=etc/pacman.d/hooks
HOOKS= \
		99-make-grub-standalone-and-sign.hook \
		99-move-shim-signed.hook \
		99-sign-kernel-image.hook \
		99-sign-nvidia-open-on-kernel-image.hook \
		99-sign-nvidia-open.hook
SCRIPTS= \
		generate-mok \
		install-grub-mkstandalone \
		install-shim \
		sign-kernel-image \
		sign-nvidia-open-kmods

install:
	mkdir -p /$(USER_PACMAN_HOOKS)
	for hookfile in $(HOOKS); do \
		cp $(USER_PACMAN_HOOKS)/$$hookfile /$(USER_PACMAN_HOOKS)/$$hookfile; \
	done
	for script in $(SCRIPTS); do \
		cp $$script.sh $(PREFIX)/$$script; \
		chmod 0500 $(PREFIX)/$$script; \
		chown $$USER:$$USER $(PREFIX)/$$script; \
	done

uninstall:
	for hookfile in $(HOOKS); do \
		rm /$(USER_PACMAN_HOOKS)/$$hookfile; \
	done
	for script in $(SCRIPTS); do \
		rm $(PREFIX)/$$script; \
	done
