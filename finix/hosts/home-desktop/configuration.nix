{
  config,
  pkgs,
  modules,
  inputs,
  ...
}:
let
  communityModules = with inputs.community-modules.nixosModules; [
    cups
    bootchart
  ];
in
{
  imports =
    with modules;
    [
      # Include the results of the hardware scan.
      ./hardware-configuration.nix
      flatpak
      docker
      networkmanager
      bluetooth
      eudev
      virtualbox
    ]
    ++ communityModules;

  configs.graphical-wlroots.enable = true;
  configs.graphical-wlroots.withNoctalia = true;

  # oled woes
  fonts.fontconfig.hinting.style = "full";

  services.flatpak.enable = true;
  services.flatpak.extraGroups = [ config.services.seatd.group ];
  services.docker.enable = true;
  services.eudev.enable = true;
  services.cups.enable = true;
  services.bootchart.enable = true;
  services.bootchart.stop.conditions = [ "service/ly/ready" ];
  providers.devices.udev.packages = [ pkgs.android-tools ];
  services.dhcpcd.enable = false;
  services.networkmanager.enable = true;
  services.bluetooth.enable = true;
  services.bluetooth.settings = {
    "Policy" = {
      "AutoEnable" = false;
    };
  };

  programs.virtualbox.enable = true;

  # Set your time zone.
  time.timeZone = "America/Chicago";

  /*
    trying to do nixos-enter 'passwd' will result in 'command passwd not found',
    so we need to do something different for initial account setup.
    you will need to include a password hash here on first setup. example:
    `password = "some password hash";`
    generate this hash with: `mkpasswd -m sha-512 password`
    don't commit the password hash to git for the love of god
    this issue will probably be fixed later
  */
  users.users.ryan = {
    isNormalUser = true;
    description = "test user";
    extraGroups = [
      "wheel"
      "input"
      "audio"
      "video"
      "render"
      "docker"
      "storage"
      "adbusers"
      "networkmanager"
      config.services.seatd.group
    ];
  };

  users.groups.adbusers = { };

  providers.firewall.allowedTCPPorts = [ 22 ];

  # custom modules
  modules.labwc.enable = true;
  modules.steam.enable = true;
  modules.pro-audio.enable = true;
  modules.dev-tools.enable = true;
  modules.desktop-programs.enable = true;

  # lagniappe packages
  environment.systemPackages = with pkgs; [
    btop-rocm
    inxi
    libva-utils
    xterm

    gnupg
    pinentry-all
  ];
}
