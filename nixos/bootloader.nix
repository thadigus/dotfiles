{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.efi.efiSysMountPoint = "/boot/efi";
  # Upgrades are staged daily, so keep enough entries that the generation actually running stays bootable
  boot.loader.systemd-boot.configurationLimit = 20;
}
