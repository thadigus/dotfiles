{ config, pkgs, ... }:
let
  dwlStart = pkgs.writeShellScript "dwl-start" ''
    ${pkgs.swaybg}/bin/swaybg -m fill -i ${../img/.config/desktopwallpaper.png} &
    ${pkgs.kanshi}/bin/kanshi &
    ${pkgs.dbus}/bin/dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP
    ${pkgs.systemd}/bin/systemctl --user start dwl-session.target
  '';

  # One line for the fastfetch banner: age of the running nixpkgs, a staged build, a failed upgrade
  updateStatus = pkgs.writeShellScriptBin "nix-update-status" ''
    stamp=$(cut -d. -f3 /run/current-system/nixos-version)
    case "$stamp" in [0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]) ;; *) exit 0 ;; esac
    age=$(( ($(date +%s) - $(date -d "$stamp" +%s)) / 86400 ))
    [ "$age" -eq 1 ] && unit=day || unit=days
    msg="nixpkgs $age $unit old"
    [ "$(readlink -f /nix/var/nix/profiles/system)" = "$(readlink -f /run/current-system)" ] \
      || msg="$msg, newer build staged: reboot to apply"
    systemctl is-failed --quiet nixos-upgrade.service && msg="$msg, last upgrade FAILED"
    echo "$msg"
  '';

in
{
  imports = [
    ./bootloader.nix
  ];

  system.stateVersion = "25.05";
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  hardware.graphics.enable = true;
  hardware.enableRedistributableFirmware = true; # WiFi and GPU firmware updates
  services.fwupd = {
    enable = true; # BIOS and SSD firmware updates
    package = pkgs.fwupd;
  };
  services.fstrim.enable = true; # SSD trimming to clear empty blocks

  nixpkgs.config.allowUnfree = true; # eventually move away from Nvidia drivers
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.settings.auto-optimise-store = true;
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  # Unattended upgrades: CI commits a fresh flake.lock daily, each machine builds it and stages it for the next boot
  system.autoUpgrade = {
    enable = true;
    flake = "git+https://git.turnerservices.cloud/thadigus/dotfiles";
    operation = "boot"; # staged for the next boot, the running session is left alone
    upgrade = false; # follow the committed flake.lock, no channel update
    dates = "*-*-* 08,12,16,20:00:00"; # several chances a day, a run skipped on battery is not retried
    randomizedDelaySec = "15min";
  };
  systemd.services.nixos-upgrade.unitConfig.ConditionACPower = true; # mains power only, always true on the desktop
  environment.systemPackages = [ updateStatus ]; # nix-update-status, shown in the fastfetch banner

  time.timeZone = "America/Indiana/Indianapolis";

  networking.networkmanager = {
    enable = true;
    wifi.powersave = true;
  };

  # Greeter setup with TUIGreet
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd 'dwl -s ${dwlStart}'";
      user = "greeter";
    };
  };

  # Audio Setup with Pipewire
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
  security.rtkit.enable = true; # enabling realtime scheduling for audio tasks
  security.pam.services.greetd.enableGnomeKeyring = true; # PAM service to unlock Gnome Keyring upon login
  security.pam.services.swaylock = {}; # PAM service so swaylock can authenticate to unlock

  # Font packages
  fonts.packages = with pkgs; [ noto-fonts nerd-fonts.jetbrains-mono ];

  # Docker
  virtualisation.docker = {
    enable = true;
    autoPrune = {
      enable = true;
      dates = "weekly";
      flags = [ "--filter=until=24h" ];  # prune unused images/containers older than 24h
    };
  };

  users.mutableUsers = true;
  users.groups.thadigus = {};
  users.users.thadigus = {
    isNormalUser = true;
    group = "thadigus";
    extraGroups = [ "wheel" "networkmanager" "docker" ];
    shell = pkgs.zsh;
  };
  programs.zsh.enable = true; # Required for system level zsh shell setting
}
