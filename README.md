# NixOS Configuration
>**Warning** These dotfiles were mostly vibecoded, so be careful.

My NixOS configuration uses Hyprland with Caelestia, Fish, and Home Manager.

<p align="center">
  <img src="screenshots/desktop.png" alt="Hyprland desktop with the Caelestia bar and Fastfetch in foot" width="100%">
</p>

## Day-to-day use

| To do this | Run this |
|---|---|
| Open the repo | `dt` |
| Apply edits using the versions in `flake.lock` | `rebuild` |
| Try the config without adding a boot entry | `rbt` |
| Apply the config at the next boot | `rbb` |
| Update dependencies, apply them, and commit the lockfile | `upd` |
| Compare the last two system generations | `ndiff` |
| Reload Hyprland after editing its Lua files | `hr` |

Use `rebuild` for routine settings and package-list edits. `upd` also refreshes the flake inputs. If the upgrade fails, it retries with the previous nixpkgs and Caelestia revisions. Ctrl+C during the upgrade restores the previous lockfile. After a successful switch, `upd` commits any new `flake.lock` changes as `chore:update flakes`.

To see which derivations Nix would build and which paths it would fetch, run this from the repo. Substitute your host name for `pc-1` if needed.

```bash
nix build --dry-run --no-update-lock-file .#nixosConfigurations.pc-1.config.system.build.toplevel
```

If an applied change causes problems, pick the previous NixOS generation from the boot menu.

## Where to make changes

| Setting | File |
|---|---|
| System-wide packages | [system/packages.nix](system/packages.nix) |
| User apps, media, games, and Zed | [home/apps.nix](home/apps.nix), [home/media.nix](home/media.nix), [home/games.nix](home/games.nix), [home/editors.nix](home/editors.nix) |
| Host settings and username | `hosts/<hostname>/default.nix` and `hosts/<hostname>/meta.nix` |
| Monitors, input, window rules, and custom shortcuts | [hypr-user.lua](home/desktop/caelestia/hypr-user.lua) |
| Default apps, gaps, cursor, and blur | [hypr-vars.lua](home/desktop/caelestia/hypr-vars.lua) |
| Caelestia bar, panels, and app toggles | [shell.json](home/desktop/caelestia/shell.json) and [cli.json](home/desktop/caelestia/cli.json) |
| Timezone and locale | [system/locale.nix](system/locale.nix) |
| SSH and firewall | [system/network.nix](system/network.nix) |

Use a `programs.<name>` option when the app has a module you want to configure. For a plain package, use `environment.systemPackages` for everyone or `home.packages` for your user.

Put wallpapers in `~/Pictures/Wallpapers`. Caelestia reads its JSON files through symlinks in `~/.config/caelestia/`.

Put personal settings in the Git-ignored `private/` directory. Fish loads `private/*.fish` and Git includes `private/gitconfig` when present. Copy this directory by hand when moving to another machine.

## Installation

The installer assumes NixOS is already working. Review the config and back up your files before applying it to another machine.

### Requirements

- An x86_64 machine running NixOS.
- 8 GB of RAM or more.
- Around 100 GB of free disk space. The package set includes Steam and DaVinci Resolve.
- The first build can download several gigabytes and compile packages locally. Build time depends on the machine and which packages are cached.

### Run the installer

```bash
nix-shell -p git
git clone https://github.com/kuroleesov/nixos-config.git ~/nixos-config
cd ~/nixos-config
./install.sh
```

Run `install.sh` as your normal user. The script calls `sudo` when needed. The prompts are in Russian.

| Prompt | Answer |
|---|---|
| `Имя хоста [...]` | Lowercase letters, digits and hyphens, starting with a letter or digit. The default is the machine's hostname. |
| `Имя пользователя [...]` | Your existing NixOS user. The default is the current user. |
| `Создать hosts/... для пользователя ...? [y/N]` | `y` to create the host configuration. |
| `[sudo] password` | Your password. It may be asked more than once during the build. |

When it finishes, reboot.

## First login

The login screen is SDDM (SilentSDDM theme), and the default session is Hyprland (UWSM). If Hyprland doesn't start, pick Plasma in the session list.

### Keybindings

`Super` is the Windows key.

| Keys | Action |
|---|---|
| Left `Super` (tap) | App launcher |
| `Super + T` | Terminal (foot) |
| `Super + W` / `Super + E` / `Super + C` | Browser (LibreWolf) / file manager (Nemo) / editor (Zed) |
| `Super + Q` | Close window |
| `Super + F` | Fullscreen |
| `Super + Alt + Space` | Toggle floating |
| `Super + 1` … `Super + 0` | Go to workspace 1-10 |
| `Super + Alt + 1` … `0` / `Super + Shift + 1` … `0` | Move window to workspace / move without following |
| `Super + arrows` / `Super + Shift + arrows` | Focus / move window |
| `Super + S` | Scratchpad workspace for OBS Studio, Claude and ChatGPT |
| `Super + A` / `Super + D` / `Super + R` / `Super + M` | Open or toggle the workspaces for AyuGram / Vesktop / Obsidian / Spotifast |
| `Ctrl + Shift + Esc` | btop |
| `Ctrl + Alt + V` | PipeWire volume controls (pwvucontrol) |
| `Super + N` / `Super + K` | Sidebar with notifications / all panels |
| `Super + V` / `Super + .` | Clipboard history / emoji |
| `Super + L` | Lock |
| `Ctrl + Alt + Delete` | Session menu (log out, reboot, power off) |
| `Print` | Screenshot of the focused monitor |
| `Super + Shift + S` / `Super + Shift + Alt + S` | Region screenshot with / without freezing the screen |
| `Super + Shift + Q` | Region screenshot straight to the clipboard |
| `Super + Shift + C` / `Ctrl + Alt + R` | Color picker / screen recording |
| `Super + Shift + B` | Toggle blur |
| `Super + Space`, `Alt + Shift` | Switch layout (US / RU) |

Bindings come from the Caelestia dotfiles (`~/.config/hypr/hyprland/keybinds.lua`, key names in `~/.config/hypr/variables.lua`). Your own go in `home/desktop/caelestia/hypr-user.lua`.

## More shell commands

| Command | Action |
|---|---|
| `nclean` | Delete old generations (keeps 5 and anything from the last 7 days) |
| `nconf` / `ncode` | Open the repo in `$EDITOR` / VS Code |
| `hconf` | Open `hypr-user.lua` in `$EDITOR` |
| `nfmt` | Run the flake's Nix formatter |
| `blur` / `eco` | Fish functions to toggle Hyprland blur or disable blur and shadows and select the power-saver profile. `eco off` reloads the config and selects the balanced profile. |

## Troubleshooting

`скрипт работает только на NixOS` means you need to run the installer from NixOS.

`запусти без sudo` means you should start the installer as `./install.sh` from your own account.

`некорректное имя хоста` means the hostname must start with a lowercase letter or digit and contain only lowercase letters, digits and hyphens.

The install got interrupted: run `./install.sh` again. It reuses the existing `hosts/<hostname>/`.

SSH login requires a public key in `~/.ssh/authorized_keys` for your user. The server disables password and root logins.

Black screen after reboot: usually NVIDIA. Boot the previous generation, or log into Plasma.

For a Kepler GPU, set `hardware.nvidia.package` to `config.boot.kernelPackages.nvidiaPackages.legacy_470` in `hosts/<hostname>/default.nix` and run `rebuild`. That driver may require an older kernel.

Virtual machine: Hyprland needs 3D acceleration enabled in the VM settings. Use Plasma if it still fails.

`error while loading shared libraries: libXXX.so` from a downloaded binary: find the package with `nix-locate libXXX.so`, add it to `programs.nix-ld.libraries` in `system/compat.nix`, rebuild and log in again.

AppImages: right-click in Nemo and choose "Добавить в меню приложений" to get a menu entry. The file stays where it is. From a terminal, run `appimage-run <file>`.

## How install.sh works

It inspects the hardware and writes `hosts/<hostname>/`:

- GPU detection imports the matching module from `system/hardware/`. The installer uses a PCI device ID cutoff to select open NVIDIA modules for Turing and newer cards or the proprietary `legacy_580` driver for older cards. A laptop with NVIDIA and an iGPU gets PRIME offload (`nvidia-offload <program>`). A desktop with both a discrete GPU and an iGPU uses the discrete GPU.
- Bootloader: systemd-boot on UEFI, GRUB on BIOS, installed to the disk that holds `/` (resolved through LUKS/LVM/btrfs).
- Bluetooth is enabled if an adapter is found.
- Guest tools for QEMU/KVM, VirtualBox or VMware when running in a VM.
- The installer runs `nixos-generate-config` for `hardware-configuration.nix`. It reads `system.stateVersion` from `/etc/nixos/configuration.nix` if it finds an explicit value there and uses `nixos-version` as a fallback. With `--root`, it looks for the config under the mounted root.

The installer stages the host files so the flake can read them, then applies the configuration. It copies the repository to `/home/<user>/nixos-config` if that path is free. On an existing system, it prompts for a password if the account has no password or its password is locked. With `--root`, it prompts for the new account's password after installation.

An existing `hosts/<hostname>/` is kept as is. `hardware-configuration.nix` is only regenerated with `--root`.

| Flag | Effect |
|---|---|
| `--host <name>` | Hostname, no prompt |
| `--user <name>` | Username, no prompt |
| `--root /mnt` | Install into a mounted system via `nixos-install` |
| `--dry-run` | Print the planned files for a new host without writing them |
| `--no-apply` | Generate and stage the host files without building or applying the configuration |
| `--yes` | No confirmation |

`scripts/test-install.sh` tests the installer with simulated hardware and evaluates the generated NixOS configurations. Set `SKIP_EVAL=1` to run just the installer tests.

`nix develop -c ./scripts/update.sh` updates the inputs, runs `nix flake check` and asks before applying the configuration.

## Layout

```text
flake.nix              inputs and host outputs
hosts/<hostname>/      default.nix, meta.nix (username), hardware-configuration.nix
system/                NixOS modules
  hardware/            GPU drivers
  boot.nix             kernel, boot log on tty12, journal size limit (5 GB)
  desktop.nix          SDDM, Hyprland, Plasma, portals
  compat.nix           nix-ld, AppImage support
  network.nix          firewall, SSH, Avahi/UxPlay, Throne, Keqdroid
  packages.nix         system packages
  ...                  audio, fonts, games, apps, locale, users, shell, nix
home/                  Home Manager
  shell/               Fish, aliases, Starship, Git
  desktop/             Caelestia (shell, Hyprland, foot), fastfetch, Nemo, cursor
  browsers/            LibreWolf, ungoogled-chromium
  ...                  terminals, editors, apps, media, games, cli
pkgs/                  local packages (il2cpp-inspector-redux)
scripts/               update.sh, test-install.sh
private/               gitignored personal files
```
