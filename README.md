# Nixfiles

:snowflake: My personal [NixOS](https://nixos.org/) configuration.
It uses [Flakes](https://wiki.nixos.org/wiki/Flakes) under the hood.

## Features

This configuration includes:

- **Window Manager**: mangowm (Wayland) with Waybar, Swaylock, and Tokyo Night theme
- **Terminal**: Kitty with Zsh, Starship prompt
- **Editor**: Helix with comprehensive language server support
- **Development**: Go, Python, Rust, Node.js, OpenTofu, Kubectl, and more
- **Tools**: Claude Code, GitUI, Yazi file manager, Taskwarrior, Bottom monitor
- **Security**: Secure boot (Lanzaboote), full disk encryption (LUKS), SSH keys stored in the TPM
- **Disks**: Declarative partitioning and formatting with Disko
- **Containers**: Podman with Compose support

See the terminal commands section below for quick access to key tools.

## Prerequisites

- Git installed
- [NixOS](https://nixos.org/) installed (only for the system level part)

## Hardware

This configuration is tailored for a **TUXEDO InfinityBook Pro 14 Gen 7** using nixos-hardware.
If you're using different hardware, update the `nixos-hardware` module in `flake.nix`.

## Directory Structure

- `flake.nix` - Flake configuration with system inputs and outputs
- `flake.lock` - Locked dependency versions
- `system/` - System-level NixOS configuration
- `home/` - Home Manager configuration (user-level)
- `home/theme.nix` - Tokyo Night color scheme definitions
- `Makefile` - Convenience commands for common operations

## Installation

1. Clone this repo
1. Install the system level components (this also installs `nh`)
   - On a fresh install from the NixOS live ISO:
     1. Partition, format and mount the disk with `sudo nix run github:nix-community/disko -- --mode disko ./system/disks.nix`
     1. Regenerate the hardware configuration for the new disk with `sudo nixos-generate-config --root /mnt --no-filesystems --show-hardware-config > system/hardware-configuration.nix`
     1. Install with `sudo nixos-install --flake .#nixos`
   - On an existing NixOS system: `sudo nixos-rebuild switch --flake .#nixos`
1. Install the user level components with `nix run github:nix-community/home-manager -- switch --flake .#lena`

## Update

1. Run `make update` to update the Flake lockfile
1. Run `make system` to update the system level components
1. Run `make home` to update the user level components

## Colors

The whole setup follows the [Tokyo Night](https://github.com/folke/tokyonight.nvim) color scheme as defined in `home/theme.nix`.

| Purpose    | Color                                                                                                       |
| :--------- | :---------------------------------------------------------------------------------------------------------- |
| Foreground | ![#c0caf5](<https://images.placeholders.dev/?width=50&height=50&bgColor=%23c0caf5&textColor=rgba(0,0,0,0)>) |
| Background | ![#1a1b26](<https://images.placeholders.dev/?width=50&height=50&bgColor=%231a1b26&textColor=rgba(0,0,0,0)>) |
| Primary    | ![#bb9af7](<https://images.placeholders.dev/?width=50&height=50&bgColor=%23bb9af7&textColor=rgba(0,0,0,0)>) |
| Success    | ![#9ece6a](<https://images.placeholders.dev/?width=50&height=50&bgColor=%239ece6a&textColor=rgba(0,0,0,0)>) |
| Warning    | ![#e0af68](<https://images.placeholders.dev/?width=50&height=50&bgColor=%23e0af68&textColor=rgba(0,0,0,0)>) |
| Danger     | ![#f7768e](<https://images.placeholders.dev/?width=50&height=50&bgColor=%23f7768e&textColor=rgba(0,0,0,0)>) |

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
