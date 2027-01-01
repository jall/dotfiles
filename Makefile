.PHONY: base symlinks brew brew_bundle osx terminal icons gpg_key ssh_key

# Absolute path, as brew isn't on the PATH until a new shell starts after install
BREW := /opt/homebrew/bin/brew

base: symlinks brew_bundle terminal osx ssh_key icons

symlinks:
	# Ensure required directories exist before copying into them
	mkdir -p ${HOME}/.config/me
	mkdir -p ${HOME}/.gnupg
	mkdir -p -m 700 ${HOME}/.ssh
	mkdir -p ${HOME}/.vim
	mkdir -p ${HOME}/bin

	# Symlink dotfiles
	@ln -svfn $(CURDIR)/system/.zshrc ${HOME}
	@ln -svfn $(CURDIR)/system/.zshenv ${HOME}
	@ln -svfn $(CURDIR)/system/.inputrc ${HOME}
	@ln -svfn $(CURDIR)/system/.editorconfig ${HOME}

	@ln -svfn $(CURDIR)/git/.gitconfig ${HOME}
	@ln -svfn $(CURDIR)/git/.gitattributes ${HOME}
	@ln -svfn $(CURDIR)/git/.gitignore_global ${HOME}

	@ln -svfn $(CURDIR)/vim/.vimrc ${HOME}
	@ln -svfn $(CURDIR)/vim/colors/ ${HOME}/.vim

	@ln -svfn $(CURDIR)/.prettierrc ${HOME}

	@ln -svfn $(CURDIR)/ssh/config ${HOME}/.ssh/config

	@ln -svfn $(CURDIR)/gpg/gpg-agent.conf ${HOME}/.gnupg

	# Fix gpg permissions
	chmod 600 ~/.gnupg/*
	chmod 700 ~/.gnupg

brew:
	@[ -x $(BREW) ] || /bin/bash -c "$$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

brew_bundle: brew
	$(BREW) update
	$(BREW) bundle --file=$(CURDIR)/Brewfile

# Apps kept in the Dock, in order. Finder is always there.
DOCK_APPS := "Zen" "Claude" "Visual Studio Code" "iTerm" "Spotify"
MAC_NAME := terra

osx:
	# Save screenshots to Downloads
	defaults write com.apple.screencapture location -string ${HOME}/Downloads

	# Save screenshots in PNG format (other options: BMP, GIF, JPG, PDF, TIFF)
	defaults write com.apple.screencapture type -string "png"

	# Finder: show hidden files by default
	defaults write com.apple.finder AppleShowAllFiles -bool true
	# The 'open' dialog from other programs isn't covered by the
	# above, so this global change is needed.
	defaults write -g AppleShowAllFiles -bool true

	# Finder: show all filename extensions
	defaults write NSGlobalDomain AppleShowAllExtensions -bool true

	# Finder: Display full POSIX path as window title
	defaults write com.apple.finder _FXShowPosixPathInTitle -bool true

	# Avoid creating .DS_Store files on network or USB volumes
	defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
	defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

	# Show icons for hard drives, servers, and removable media on the desktop
	defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
	defaults write com.apple.finder ShowHardDrivesOnDesktop -bool true
	defaults write com.apple.finder ShowMountedServersOnDesktop -bool true
	defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool true

	# Dock positioning
	defaults write com.apple.Dock orientation -string left
	defaults write com.apple.Dock pinning -string middle
	defaults write com.apple.Dock autohide -bool TRUE
	defaults write com.apple.dock tilesize -int 32

	# Disable bouncing dock icons
	defaults write com.apple.dock no-bouncing -bool true

	# Stop recent apps leaving icons in the Dock
	defaults write com.apple.dock show-recents -bool false

	# Only keep the apps I use in the Dock
	defaults write com.apple.dock persistent-apps -array
	defaults write com.apple.dock persistent-others -array
	@for app in $(DOCK_APPS); do \
		url=$$(echo "/Applications/$$app.app/" | sed 's/ /%20/g'); \
		defaults write com.apple.dock persistent-apps -array-add "<dict><key>tile-type</key><string>file-tile</string><key>tile-data</key><dict><key>file-data</key><dict><key>_CFURLString</key><string>file://$$url</string><key>_CFURLStringType</key><integer>15</integer></dict></dict></dict>"; \
	done
	killall Dock

	# Light mode by day, dark mode by night
	defaults write -g AppleInterfaceStyleSwitchesAutomatically -bool true

	# Scroll down to go down the page (turns off "natural" scrolling)
	defaults write -g com.apple.swipescrolldirection -bool false
	# Apply the scroll direction now rather than at next login
	/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u

	# Night Shift from sunset to sunrise, as warm as it goes
	$(CURDIR)/bin/night-shift 2700

	# Touch ID for sudo. This file survives macOS updates, unlike /etc/pam.d/sudo
	@[ -f /etc/pam.d/sudo_local ] || sudo sh -c "sed 's/^#auth/auth/' /etc/pam.d/sudo_local.template > /etc/pam.d/sudo_local"

	# Name of this Mac, as shown in Finder, on the network and in the shell
	sudo scutil --set ComputerName $(MAC_NAME)
	sudo scutil --set LocalHostName $(MAC_NAME)
	sudo scutil --set HostName $(MAC_NAME)

	# Battery / Power Adapter - turn display off after 15 min
	sudo pmset -b displaysleep 15
	sudo pmset -c displaysleep 15

	# Battery - computer sleep after 30 min
	sudo pmset -b sleep 30

	# Power Adapter - never sleep when display is off
	sudo pmset -c sleep 0

	# Disable the sound effects on boot (requires sudo)
	sudo nvram StartupMute=%01

	# Disable UI sound effects
	defaults write 'Apple Global Domain' com.apple.sound.uiaudio.enabled -bool false

	# Firewall: block unsolicited incoming connections & don't answer probes
	sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on
	sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setstealthmode on

terminal:
	# Add iTerm shell integration
	@[ -f ${HOME}/.config/.iterm2_shell_integration.zsh ] || curl -fL https://iterm2.com/shell_integration/zsh -o ${HOME}/.config/.iterm2_shell_integration.zsh

	# Load iTerm preferences from this repo
	defaults write com.googlecode.iterm2 PrefsCustomFolder -string $(CURDIR)/iterm
	defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true

# macOS asks to let your terminal manage other apps the first time. Run this again
# if an app update brings its old icon back.
icons:
	$(CURDIR)/bin/set-app-icon /Applications/Zen.app $(CURDIR)/icons/zen.png
	killall Dock

# Not part of base: commits are signed with the SSH key instead.
# GnuPG can't make post-quantum signing keys yet, so if you do need a key pick
# RSA 4096 or NIST P-384. Avoid Curve 25519 and NIST P-256.
gpg_key:
	gpg --full-generate-key --expert

# ECDSA P-384 is what GitHub recommends while it doesn't accept post-quantum keys.
# It's a stopgap: move to "-t mldsa44-ed25519" once GitHub takes it.
SSH_KEY := ${HOME}/.ssh/id_ecdsa
ssh_key:
	@[ -f $(SSH_KEY) ] || /usr/bin/ssh-keygen -t ecdsa -b 384 -f $(SSH_KEY)
	/usr/bin/ssh-add --apple-use-keychain $(SSH_KEY)
	git config --file ${HOME}/.gitconfig_local user.signingkey $(SSH_KEY).pub
	git config --file ${HOME}/.gitconfig_local commit.gpgsign true
	# Lets git check my own signatures locally
	echo "$$(git config user.email) namespaces=\"git\" $$(cat $(SSH_KEY).pub)" > ${HOME}/.ssh/allowed_signers
	@echo 'If you have not yet, add this key at https://github.com/settings/keys twice, as an authentication key and as a signing key:'
	@cat $(SSH_KEY).pub
