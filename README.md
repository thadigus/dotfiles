# dotfiles

This is a typical dotfiles folder for the various configurations that I do in my installations. This will include almost any special configs or ricing I do in any Linux installs, but it will mainly focus on my NixOS installs which utilize dwl, Ghostty, Zsh, and Neovim. On macOS, [Rex](https://www.superlogical.com/rex) is both my terminal and my multiplexer. Linux uses Ghostty, since Rex has no Linux client yet.

> [!NOTE]
> **Canonical source:** This repository lives on our self-hosted (not public) Forgejo instance at **`git.turnerservices.cloud`**. Public mirrors on **GitHub**, **GitLab**, and **Codeberg** are **read-only**. Devcontainer hosts that need a public HTTPS URL can install from `https://github.com/thadigus/dotfiles.git`.

## Ansible Pull

I've created an Ansible Pull playbook to deploy this repo on Arch boxes and MacOS boxes with the following command. This should pretty much set everything up.

```shell
ansible-pull -U https://git.turnerservices.cloud/thadigus/dotfiles ansible_pull.yml -K
```

To keep a Mac reachable while it is on the charger, turn off system sleep for that power source only:

```shell
sudo pmset -c sleep 0
```

## Rex in Coder Workspaces

The Coder dotfiles bootstrap (`script/bootstrap`) installs Rex into `~/.local/bin` and starts a Rex server in the workspace, so sessions keep running when the laptop disconnects. Rex connects over SSH, so there is no Tailscale and no open port. To attach from the Mac, make sure `coder config-ssh` is current, then in the Rex app choose **Add Remote Host…** and enter:

```text
ssh://coder.<workspace>
```

Use the app rather than `rex hosts add`, because hosts added from the CLI don't show up in the app yet.

## NixOS Install Script - ISO -> Full Config

From the NixOS minimal installation ISO you can run the following command to install from scratch and end up with a fully configured endpoint.

```shell
curl -fsSL https://git.turnerservices.cloud/thadigus/dotfiles/raw/branch/main/nixos/install.sh | sudo bash
```

## Updating NixOS

The NixOS hosts track `nixos-unstable` and update themselves:

1. A scheduled workflow (`.forgejo/workflows/update-flake-lock.yml`) runs `nix flake update` every day, checks that both hosts still evaluate and that dwl still builds with `dwl/.dwl/config.h`, then commits `flake.lock`. It is the only thing that should write the lock.
2. `system.autoUpgrade` on each host builds the committed lock four times a day while on mains power and stages it for the next boot. Reboot to apply.
3. The `Updates` line in the fastfetch banner shows how old the running nixpkgs is, whether a newer build is staged, and whether the last upgrade failed.

To apply the latest committed lock right away instead of at the next reboot:

```shell
cd ~/dotfiles && git pull && ./nix-rbs.sh
```

To roll back, pick the previous generation in the boot menu.

## Arch Install Script - ISO Install

From the Arch installation ISO, once a network connection and git are available, the following command can be ran to automate the installation process of Arch for my specific needs.

```shell
curl -fsSL https://git.turnerservices.cloud/thadigus/dotfiles/raw/branch/main/scripts/arch_install.sh | bash
```

## Contributing
This is mainly a repo for my personal configuration tracking and some examples I can give on my [blog](https://thadturner.com/).

## Authors and acknowledgment

### [Thad Turner](https://thadturner.com/) - Cybersecurity Practitioner
