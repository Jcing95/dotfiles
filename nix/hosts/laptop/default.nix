# Laptop-specific configuration
{ config, pkgs, lib, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/core.nix
    ../../modules/neovim.nix
    ../../modules/desktop.nix
    ../../modules/fonts.nix
    ../../modules/audio.nix
    ../../modules/nvidia.nix
  ];

  networking.hostName = "laptop";

  # DNS comes from each network. AdGuard (192.168.0.121) is set on the "home"
  # NetworkManager profile, which lives outside this repo.
  networking.nameservers = lib.mkForce [ ];
  networking.networkmanager.insertNameservers = lib.mkForce [ ];
  networking.networkmanager.dns = "default";

  zramSwap.enable = true;

  nix.optimise.dates = [ "weekly" ];

  fileSystems."/mnt/data" = {
    device = "/dev/disk/by-uuid/0fbc8070-9b9d-424d-b32f-3c186f0b7b76";
    fsType = "ext4";
    options = [ "nofail" ];
  };
}
