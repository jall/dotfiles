# dotfiles

My personal dotfiles repo.

The setup is for OSX, although many tools/config files are environment agnostic.

If you want to copy it, feel free!

## Usage

First install Xcode to get git and some basic bits

```sh
xcode-select --install
```

Pull this repo

```sh
git clone https://github.com/jall/dotfiles.git "${HOME}/.dotfiles"
cd ${HOME}/.dotfiles
```

Run make from a terminal, as it will ask for your password and an SSH key passphrase

```sh
make base
```

### Git

My git setup accepts an (optional) `~/.gitconfig_local` file which can be used for machine specific overrides. `make ssh_key` uses it to turn on commit signing. It can also swap out the email.

E.g. adding

```sh
[user]
    email = someone@example.com
```

will override the email my commits are signed with on this machine.

### SSH and signing keys

`make base` generates an SSH key if there isn't one, and signs commits with it. Add it to [GitHub](https://github.com/settings/keys) twice: once as an authentication key, once as a signing key.

The key is ECDSA P-384. 256-bit curves (Ed25519, P-256) were [deprecated by NIST in December 2026](https://postquantum.com/security-pqc/nist-deprecates-p256-ed25519/), and GitHub doesn't accept post-quantum keys yet. Once it does, replace the key with `ssh-keygen -t mldsa44-ed25519`. Connections to GitHub already use post-quantum key exchange.

**Store the passphrase in a password manager.**

### GPG

GPG isn't used for commits any more, and GnuPG can't make post-quantum signing keys yet. If you need a key for something else, run `make gpg_key` and pick RSA 4096 or NIST P-384.

## Todo

- Move the SSH key to `mldsa44-ed25519` once GitHub accepts it
- [Look into using GNU Stow for managing symlinks](https://alexpearce.me/2016/02/managing-dotfiles-with-stow/)
- Use `add_to_path` function for .path?

## Improvements

- [brew services](https://github.com/Homebrew/homebrew-services) - automatically start things on login!
- Harvest nice bits from people
  - https://github.com/mattbrictson/dotfiles
  - https://github.com/jessfraz/dotfiles
- Tests
- Add OSX defaults
  - Desktop view 'snap to grid'
  - Login items (will brew services do this?)
  - Docker for Mac
  - Slack
- Add `GH_TOKEN` notes, or add generator to Makefile

## Notes

- LaTeX
  - brew does not provide the simpler CLI tools like pdflatex - you have to get the whole MacTex cask, which is a 2GB install & a lot more than I currently want.

## Inspirations

- [Getting started with dotfiles](https://medium.com/@webprolific/getting-started-with-dotfiles-43c3602fd789)
- [Mathias Bynens OSX settings list](https://github.com/mathiasbynens/dotfiles/blob/master/.macos)
