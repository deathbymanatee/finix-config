{
  pkgs,
  config,
  lib,
  modules,
  ...
}:
with lib;
let
  cfg = config.modules.labwc;
  fix-gtk-buttons = pkgs.writeShellScriptBin "fix-gtk-buttons" ''
    dconf write /org/gnome/desktop/wm/preferences/button-layout '":minimize,maximize,close"'
  '';
in
{
  imports = with modules; [
    labwc
    pmount
    gvfs
  ];

  options.modules.labwc = {
    enable = mkEnableOption "labwc";
  };

  config = lib.mkIf cfg.enable (
    let
      thunar = pkgs.thunar.override {
        thunarPlugins = [
          pkgs.thunar-volman
          pkgs.thunar-media-tags-plugin
          pkgs.thunar-archive-plugin
        ];
      };
    in
    {
      programs.labwc.enable = true;
      programs.pmount.enable = true;

      environment.systemPackages = with pkgs; [
        # desktop utilities
        kdePackages.breeze
        kdePackages.breeze-icons
        kdePackages.breeze-gtk
        kdePackages.qttools
        kdePackages.ark
        thunar

        # appearance
        papirus-icon-theme
        labwc-tweaks
        labwc-gtktheme
        nwg-look
        qt6Packages.qt6ct
        dconf
        xfconf
        gsettings-desktop-schemas
        fix-gtk-buttons
        android-tools
      ];

      services.gvfs.enable = true;
      providers.devices.udev.packages = [
        pkgs.libmtp.out
        (pkgs.callPackage ./android-udev-rules.nix { })
      ];
      services.dbus.packages = with pkgs; [
        thunar
        xfconf
      ];

      # gvfs polkit shenanigans
      services.polkit.extraConfig = ''
        polkit.addRule(function(action, subject) {
          if ((subject.isInGroup("disk") || subject.isInGroup("storage")) &&
            (
              action.id == "org.freedesktop.udisks2.filesystem-mount" ||
              action.id == "org.freedesktop.udisks2.filesystem-mount-system" ||
              action.id == "org.freedesktop.udisks2.filesystem-unmount-others" ||
              action.id == "org.freedesktop.udisks2.eject-media" ||
              action.id == "org.freedesktop.udisks2.encrypted-unlock" ||
              action.id == "org.freedesktop.udisks2.power-off-drive")
            ) {
            return polkit.Result.YES;
          }
          // networkmanager polkit
          if ((action.id == "org.freedesktop.NetworkManager.settings.modify.system" ||
               action.id == "org.freedesktop.NetworkManager.wifi.share.open" ||
               action.id == "org.freedesktop.NetworkManager.wifi.share.protected" ||
               action.id == "org.freedesktop.NetworkManager.enable-disable-wifi") &&
              subject.isInGroup("networkmanager")) {
              return polkit.Result.YES;
          }
        });
      '';

      users.groups.storage = { };
      users.groups.netdev = { };
    }
  );
}
