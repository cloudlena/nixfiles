# Nixfiles

:snowflake: My personal [NixOS](https://nixos.org/) configuration.
It uses [Flakes](https://wiki.nixos.org/wiki/Flakes) under the hood.

## Features

- **Window Manager**: mangowm (Wayland) with Waybar, Vicinae, and Swaylock
- **Terminal**: Kitty with Zsh, Starship prompt
- **Editor**: Helix with comprehensive language server support
- **Development**: Go, Python, Rust, Node.js, OpenTofu, Kubectl, and more
- **Tools**: Claude Code, GitUI, Yazi file manager, Taskwarrior, Bottom monitor
- **Security**: Secure boot (Lanzaboote), full disk encryption (LUKS), SSH keys stored in the TPM
- **Disks**: Declarative partitioning and formatting with Disko
- **Containers**: Podman with Compose support

## Hardware

This configuration is tailored for a **TUXEDO InfinityBook Pro 14 Gen 7**.
On different hardware:

- Change the `nixos-hardware` module in `flake.nix`
- Set the target disk in `system/disks.nix` (`/dev/nvme0n1` by default), which the installation erases

## Directory Structure

- `flake.nix` - Flake inputs and outputs
- `system/` - System-level NixOS configuration
- `home/` - User-level Home Manager configuration
- `Makefile` - Shortcuts for common operations

## Installation

The repo belongs in `~/.nixfiles`, where `nh`, `pacu` and the Waybar update indicator expect it.

### Fresh Install

1. Put Secure Boot into Setup Mode in the firmware settings
1. Boot the NixOS live ISO, clone this repo and enter it
1. Check that `system/disks.nix` targets the right disk, as the next step erases it
1. Partition, format and mount the disk with `sudo nix run github:nix-community/disko -- --mode disko ./system/disks.nix`
1. Regenerate the hardware configuration for the new disk with `sudo nixos-generate-config --root /mnt --no-filesystems --show-hardware-config > system/hardware-configuration.nix`
1. Create the Secure Boot keys with `sudo nix run nixpkgs#sbctl -- create-keys` and copy them to the new system with `sudo mkdir -p /mnt/var/lib && sudo cp -a /var/lib/sbctl /mnt/var/lib/`
1. Install with `sudo nixos-install --flake .#nixos`
1. Copy the repo to the new system with `sudo mkdir -p /mnt/home/lena && sudo cp -r . /mnt/home/lena/.nixfiles`
1. Reboot and log in as `lena` with the password `changeme`, then change it with `passwd`
1. Enroll the Secure Boot keys in the firmware with `sudo sbctl enroll-keys --microsoft` and reboot
1. Take ownership of the repo with `sudo chown -R lena:users ~/.nixfiles`
1. Install the user level components with `nix run github:nix-community/home-manager -- switch --flake ~/.nixfiles#lena`
1. Let the TPM unlock the disk with `sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=7+15:sha256=0000000000000000000000000000000000000000000000000000000000000000 /dev/disk/by-partlabel/disk-main-root`. Binding PCR 15 to zero means the key is only released before any disk has been unlocked
1. Create an SSH key in the TPM with `ssh-tpm-keygen -b 384` and add `~/.ssh/id_ecdsa.pub` to GitHub as an authentication and a signing key

### Existing NixOS System

This only works if the disk already uses the layout from `system/disks.nix`, as the system won't boot otherwise.
For any other layout, follow the fresh install instead, which erases the disk.

1. Check that `ls /dev/disk/by-partlabel` lists both `disk-main-ESP` and `disk-main-root`, and stop here if it doesn't
1. Clone this repo to `~/.nixfiles`
1. Generate the hardware configuration for this machine with `sudo nixos-generate-config --no-filesystems --show-hardware-config > ~/.nixfiles/system/hardware-configuration.nix`
1. Create the Secure Boot keys with `sudo nix run nixpkgs#sbctl -- create-keys`
1. Install the system level components with `sudo nixos-rebuild switch --flake ~/.nixfiles#nixos`
1. Put Secure Boot into Setup Mode in the firmware settings, then enroll the keys with `sudo sbctl enroll-keys --microsoft` and reboot
1. Install the user level components with `nix run github:nix-community/home-manager -- switch --flake ~/.nixfiles#lena`

## Update

Run `pacu` to update the Flake inputs, the system and user level components, and the firmware in one go.
To skip the firmware, run `make update system home` instead.

`make check` builds both configurations and `make fmt` formats the Nix files.

## Colors

The whole setup follows the [Tokyo Night](https://github.com/folke/tokyonight.nvim) color scheme, defined in `home/theme.nix`.

| Purpose    | Hex       | Color                                                                                                       |
| :--------- | :-------- | :---------------------------------------------------------------------------------------------------------- |
| Foreground | `#c0caf5` | ![#c0caf5](<https://images.placeholders.dev/?width=50&height=50&bgColor=%23c0caf5&textColor=rgba(0,0,0,0)>) |
| Background | `#1a1b26` | ![#1a1b26](<https://images.placeholders.dev/?width=50&height=50&bgColor=%231a1b26&textColor=rgba(0,0,0,0)>) |
| Primary    | `#bb9af7` | ![#bb9af7](<https://images.placeholders.dev/?width=50&height=50&bgColor=%23bb9af7&textColor=rgba(0,0,0,0)>) |
| Success    | `#9ece6a` | ![#9ece6a](<https://images.placeholders.dev/?width=50&height=50&bgColor=%239ece6a&textColor=rgba(0,0,0,0)>) |
| Warning    | `#e0af68` | ![#e0af68](<https://images.placeholders.dev/?width=50&height=50&bgColor=%23e0af68&textColor=rgba(0,0,0,0)>) |
| Danger     | `#f7768e` | ![#f7768e](<https://images.placeholders.dev/?width=50&height=50&bgColor=%23f7768e&textColor=rgba(0,0,0,0)>) |

## Key Bindings

| Function                        | Keys                                                    |
| :------------------------------ | :------------------------------------------------------ |
| Open App Launcher               | `Super + Space`                                         |
| Open Terminal                   | `Super + Enter`                                         |
| Open Web Browser                | `Super + W`                                             |
| Open Clipboard History          | `Super + C`                                             |
| Open Emoji Picker               | `Super + E`                                             |
| Lock Screen                     | `Super + Ctrl + Q`                                      |
| Focus Previous Window           | `Super + Tab`                                           |
| Toggle Window Overview          | `Super + A` or `Three-Finger Swipe Up/Down`             |
| Kill Active Window              | `Super + Q`                                             |
| Toggle Fullscreen Window        | `Super + F`                                             |
| Toggle Floating Window          | `Super + V`                                             |
| Pin Window to All Tags          | `Super + Y`                                             |
| Switch to Window                | `Super + [hjkl]` or `Move Mouse`                        |
| Move Window                     | `Super + Shift + [hjkl]` or `Super + Left Mouse Button` |
| Resize Window                   | `Super + Right Mouse Button`                            |
| Switch to Tag                   | `Super + [1-9]`                                         |
| Move Window to Empty Tag        | `Super + Shift + N`                                     |
| Move Window to Tag              | `Super + Shift + [1-9]`                                 |
| Open Empty Tag                  | `Super + N`                                             |
| Switch to Next Tag              | `Super + Scroll Up` or `Three-Finger Swipe Left`        |
| Switch to Previous Tag          | `Super + Scroll Down` or `Three-Finger Swipe Right`     |
| Switch to Scratchpad            | `Super + S`                                             |
| Move Window to Scratchpad       | `Super + Shift + S`                                     |
| Focus Previous Monitor          | `Super + [`                                             |
| Focus Next Monitor              | `Super + ]`                                             |
| Move Window to Previous Monitor | `Super + Shift + [`                                     |
| Move Window to Next Monitor     | `Super + Shift + ]`                                     |
| Mirror Built-in Display         | `Super + M`                                             |
| Take Screenshot                 | `Print`                                                 |
| Take and Annotate Screenshot    | `Shift + Print`                                         |
| Dismiss Notification            | `Super + D`                                             |
| Toggle Do-Not-Disturb Mode      | `Super + Shift + D`                                     |
| Toggle Dictation                | `Super + Backspace`                                     |
| Cancel Dictation                | `Super + Shift + Backspace`                             |

## Terminal Commands

| Function                    | Command          |
| :-------------------------- | :--------------- |
| Open Agentic Coding Tool    | `a`              |
| Open Text Editor            | `e`              |
| Open File Manager           | `f`              |
| Open Git Browser            | `g`              |
| List Directory Contents     | `l`              |
| Open System Monitor         | `m`              |
| Open File                   | `o`              |
| Open Task Manager           | `t`              |
| Enable Do-Not-Disturb Mode  | `do-not-disturb` |
| Disable Do-Not-Disturb Mode | `do-disturb`     |
| Update Project Dependencies | `depu`           |
| Switch Git Branch (Fuzzy)   | `fco`            |
| Create and Enter Directory  | `mkcd`           |
| Update System and Firmware  | `pacu`           |
| Show Generation Changes     | `gen-diff`       |
