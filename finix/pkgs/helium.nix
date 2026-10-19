{
  lib,
  stdenv,
  fetchurl,
  makeBinaryWrapper,
  wrapGAppsHook3,
  autoPatchelfHook,
  qt6,
  glib,
  gdk-pixbuf,
  gtk3,
  nspr,
  nss,
  dbus,
  atk,
  at-spi2-atk,
  cups,
  expat,
  libxcb,
  libxkbcommon,
  at-spi2-core,
  libx11,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxrandr,
  mesa,
  cairo,
  pango,
  systemdLibs,
  alsa-lib,
  libdrm,
  libGL,
  libva,
  pipewire,
  libpulseaudio,
}:
let
  inherit (lib.strings) makeLibraryPath;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "helium";
  version = "0.19.4.1";

  src = fetchurl {
    url = "https://github.com/imputnet/helium-linux/releases/download/${finalAttrs.version}/helium-${finalAttrs.version}-x86_64_linux.tar.xz";
    hash = "sha256-bKbkoA/vWRaCH7GvipYHzGs4b2eKfrQi5V8ZEWujBGk=";
  };

  nativeBuildInputs = [
    makeBinaryWrapper
    wrapGAppsHook3
    autoPatchelfHook
  ];

  buildInputs = [
    glib
    gdk-pixbuf
    gtk3
    nspr
    nss
    dbus
    atk
    at-spi2-atk
    cups
    expat
    libxcb
    libxkbcommon
    at-spi2-core
    libx11
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxrandr
    mesa
    cairo
    pango
    systemdLibs
    alsa-lib
    libdrm
    qt6.qtbase
  ];

  dontWrapQtApps = true;
  dontWrapGApps = true;

  # Ignore Qt5 shim, qt5webengine is unmaintained & we're using Qt6
  autoPatchelfIgnoreMissingDeps = [
    "libQt5Core.so.5"
    "libQt5Gui.so.5"
    "libQt5Widgets.so.5"
  ];

  installPhase = ''
    runHook preInstall

    mkdir --parents $out/opt/helium
    cp --recursive ./* $out/opt/helium/

    runHook postInstall
  '';

  postFixup = ''
    mkdir --parents $out/bin
    makeWrapper $out/opt/helium/helium-wrapper $out/bin/helium \
      "''${gappsWrapperArgs[@]}" \
      --prefix LD_LIBRARY_PATH : "${
        makeLibraryPath [
          gtk3
          libGL
          libva
          pipewire
          libpulseaudio
        ]
      }" \
      --add-flags "--ozone-platform-hint=auto"
  '';

  meta = {
    platforms = [ "x86_64-linux" ];
    description = "A private, fast, and honest web browser";
    homepage = "https://github.com/imputnet/helium";
    license = lib.licenses.gpl3Only;
    mainProgram = "helium";
  };
})
