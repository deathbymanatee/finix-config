{
  pkgs,
  lib,
  config,
  ...
}:

with lib;
let
  cfg = config.modules.desktop-programs;
  helium = pkgs.callPackage ../pkgs/helium.nix { };
  helium-desktop = pkgs.writeTextDir "share/applications/helium.desktop" ''
    [Desktop Entry]
    Actions=new-private-window;new-window;profile-manager-window
    Categories=Network;WebBrowser
    Exec=helium %U
    GenericName=Web Browser
    Icon=helium
    MimeType=text/html;text/xml;application/xhtml+xml;application/vnd.mozilla.xul+xml;x-scheme-handler/http;x-scheme-handler/https
    Name=Helium
    StartupNotify=true
    StartupWMClass=helium
    Terminal=false
    Type=Application
    Version=0.19.4

    [Desktop Action new-incognito-window]
    Exec=helium --incognito %U
    Name=New Incognito Window

    [Desktop Action new-window]
    Exec=helium --new-window %U
    Name=New Window
  '';

in
{
  options.modules.desktop-programs = {
    enable = mkEnableOption "desktop-programs";
  };
  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      librewolf-bin
      libreoffice
      joplin-desktop
      kdePackages.okular
      vlc
      qbittorrent
      thunderbird
      appimage-run
      cheese
      loupe
      tor-browser
      helium
      helium-desktop
    ];
  };
}
