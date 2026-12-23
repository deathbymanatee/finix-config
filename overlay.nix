{
  lib ? import <nixpkgs/lib>,
  infuse,
  ...
}:
final: prev:
let
  modifyScope =
    scope: infusion:
    let
      modified = infuse scope {
        __output = _: qprev: infuse qprev infusion;
      };
    in
    modified
    // {
      override = args: modifyScope (scope.override args) infusion;
    };
in
infuse prev {

  appstream.__input.withSystemd = _: false;

  at-spi2-core.__input.systemdSupport = _: false;

  colord.__input.enableSystemd = _: false;
  colord.__input.udev.__assign = final.libudev-zero;

  cosmic-comp.__input.useSystemd = _: false;
  cosmic-greeter.__input.withSystemd = _: false;
  cosmic-session.__input.withSystemd = _: false;

  cups.__input.enableSystemd = _: false;

  # complicated... we want dbus as a dependency to not depend on systemd... but as a service we do: systemdMinimal = final.systemdLibs;
  dbus.__input.enableSystemd = _: false;

  flatpak.__input.withSystemd = _: false;

  gnome-settings-daemon48.__input.withSystemd = _: false;
  gnome-settings-daemon.__input.withSystemd = _: false;

  htop.__input.systemdSupport = _: false;

  hyprland.__input.withSystemd = _: false;

  ibus.__input.withSystemd = _: false;

  libajantv2.__input.udev.__assign = final.libudev-zero;

  libcamera.__input.udev.__assign = final.libudev-zero;

  libcanberra.__input.withSystemd = _: false;

  libei.__input.systemdLibs.__assign = final.basu;

  libfido2.__input.udev.__assign = final.libudev-zero;

  libgudev.__input.udev.__assign = final.libudev-zero;
  libgudev.__input.withIntrospection = _: false;
  libgudev.__output.doCheck = _: false;

  libinput.__input.udev.__assign = final.libudev-zero;
  libinput.__input.wacomSupport = _: false;

  libqmidev.__input.withIntrospection = _: false;

  libusb1.__input.udev.__assign = final.libudev-zero;

  linux-pam.__input.withLogind = _: false;

  lvm2.__input.udevSupport = _: false;

  modemmanager.__input.withSystemd = _: false;

  networkmanager.__input.withSystemd = _: false;

  niri.__input.withSystemd = _: false;

  # TODO: consider switching to `withSystemd = false`
  openldap.__input.systemdMinimal.__assign = final.finit;

  ostree.__input.withSystemd = _: false;

  packagekit.__input.enableSystemd = _: false;

  pcsclite.__input.systemdSupport = _: false;
  pcsclite.__input.udev.__assign = final.libudev-zero;

  polkit.__input.useConsoleKit = _: true;
  polkit.__input.useSystemd = _: false;

  ppp.__input.withSystemd = _: false;

  procps.__input.withSystemd = _: false;

  # qt5 =
  #   let
  #     modify =
  #       scope:
  #       (scope.overrideScope (
  #         qfinal: qprev: {
  #           qtbase = qprev.qtbase.override {
  #             udev = final.libudev-zero;
  #           };
  #         }
  #       ))
  #       // {
  #         override = args: modify (scope.override args);
  #       };
  #   in
  #   modify prev.qt5;

  qt5.__assign = modifyScope prev.qt5 {
    qtbase.__input.udev.__assign = final.libudev-zero;
  };

  # qt6 =
  #   let
  #     modify =
  #       scope:
  #       (scope.overrideScope (
  #         qfinal: qprev: {
  #           qtbase = qprev.qtbase.override {
  #             systemdSupport = false;
  #             udev = final.libudev-zero;
  #           };

  #           qtserialport = (qprev.qtserialport.override { udev = null; }).overrideAttrs (old: {
  #             cmakeFlags = (old.cmakeFlags or [ ]) ++ [ "-DQT_FEATURE_libudev=OFF" ]; # TODO: could add a udevSupport option, its basically already the
  #           });
  #         }
  #       ))
  #       // {
  #         override = args: modify (scope.override args);
  #       };
  #   in
  #   modify prev.qt6;

  qt6.__assign = modifyScope prev.qt6 {
    qtbase.__input = {
      systemdSupport = _: false;
      udev.__assign = final.libudev-zero;
    };

    qtserialport.__input.udev.__assign = null;

    qtserialport.__output.cmakeFlakgs.__append = [ "-DQT_FEATURE_libudev=OFF" ];
  };

  rdma-core.__input.udev.__assign = final.libudev-zero;

  sdl3.__input.systemdLibs.__assign = final.libudev-zero;

  seatd.__input.systemdSupport = _: false;

  sway-unwrapped.__input.systemdSupport = _: false;

  upower.__input.withIntrospection = _: false;
  upower.__input.udev.__assign = final.libudev-zero;

  util-linux.__input.systemdSupport = _: false;

  v4l-utils.__input.udev.__assign = final.libudev-zero;

  weston.__output.mesonFlags.__append = [ "-Dsystemd=false" ];

  xwayland-satellite.__input.withSystemd = _: false;

  # TODO: requires some upstream work
  bluez.__output.configureFlags.__append = [
    (final.lib.enableFeature false "udev")
    (final.lib.enableFeature false "systemd")
  ];

  fwupd.__output.mesonFlags.__append = [
    (final.lib.mesonEnable "logind" false)
    (final.lib.mesonEnable "systemd" false)
  ];

  gvfs.__output.mesonFlags.__append = [ "-Dlogind=false" ];

  libmanette.__output.mesonFlags.__append = [ (final.lib.mesonEnable "gudev" false) ];

  pipewire.__input.enableSystemd = _: false;
  pipewire.__input.udev.__assign = final.libudev-zero;
  pipewire.__output.mesonFlags.__append = [ (final.lib.mesonEnable "logind" false) ];

  smartmontools.__output.buildInputs.__assign = [ ];

  wireplumber.__output.mesonFlags.__append = [ (final.lib.mesonEnable "systemd" false) ];

  xdg-desktop-portal.__input.enableSystemd = _: false;
  xdg_desktop-portal.__output.postPatch.__append = ''
    sed -i "/'test_usb.py',/d" tests/meson.build
  '';

  tmux.__input.withSystemd = _: false;
}
