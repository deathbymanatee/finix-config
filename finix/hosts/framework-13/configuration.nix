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
      networkmanager
      docker
      brightnessctl
      power-profiles-daemon
      virtualbox
      upower
      bluetooth
      nh
      # eudev
      mdevd
    ]
    ++ communityModules;

  configs.graphical-wlroots.enable = true;
  configs.graphical-wlroots.withNoctalia = true;

  services.dhcpcd.enable = false;
  services.networkmanager.enable = true;
  services.docker.enable = true;
  services.cups.enable = true;
  services.bluetooth.enable = true;
  services.upower.enable = true;
  # services.eudev.enable = true;
  services.mdevd.enable = true;
  services.flatpak.enable = true;
  services.bootchart.enable = true;
  services.bootchart.stop.conditions = [ "service/ly/ready" ];
  services.flatpak.extraGroups = [ config.services.seatd.group ];
  services.power-profiles-daemon.enable = true;
  services.power-profiles-daemon.extraGroups = [
    config.services.seatd.group
  ];
  services.bluetooth.settings = {
    "Policy" = {
      "AutoEnable" = false;
    };
  };

  providers.firewall.allowedTCPPorts = [ 22 ];

  programs.brightnessctl.enable = true;
  # programs.virtualbox.enable = true;
  programs.nh.enable = true;

  # Set your time zone.
  time.timeZone = "America/Chicago";

  # custom modules
  modules.pipewire.enable = true;
  modules.labwc.enable = true;
  modules.dev-tools.enable = true;
  modules.desktop-programs.enable = true;
  modules.steam.enable = true;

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
    extraGroups = [
      "wheel"
      "input"
      "audio"
      "video"
      "render"
      "tty"
      "docker"
      "storage"
      "vboxusers"
      "adbusers"
      "networkmanager"
      config.services.seatd.group
    ];
  };

  users.groups.adbusers = { };

  # extra packages
  environment.systemPackages = with pkgs; [
    # lagniappe
    btop-rocm
    inxi
    libva-utils
    xterm
    impala

    android-tools
  ];
}
