{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  wrapGAppsHook3,
  dbus,
  xz,
  openssl,
  gtk3,
  webkitgtk_4_1,
  libayatana-appindicator,
}:
stdenv.mkDerivation {
  pname = "debriddownloader";
  version = "1.8.0";

  src = fetchurl {
    url = "https://github.com/CasaVargas/DebridDownloader/releases/download/v1.8.0/DebridDownloader_1.8.0_amd64.deb";
    hash = "sha256-F661xqyRfutALhC3kQn6c8xtEYQXqFhRzJMtX9HtMRU=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    wrapGAppsHook3
  ];
  buildInputs = [
    dbus
    xz
    openssl
    gtk3
    webkitgtk_4_1
    stdenv.cc.cc.lib
  ];
  # The tray library is loaded dynamically by Tauri.
  runtimeDependencies = [ libayatana-appindicator ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x "$src" .
    runHook postUnpack
  '';
  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    cp -r usr/bin usr/share "$out/"
    substituteInPlace "$out/share/applications/DebridDownloader.desktop" \
      --replace-fail "Exec=debriddownloader" "Exec=$out/bin/debriddownloader %u" \
      --replace-fail "Categories=" "Categories=Network;FileTransfer;"
    runHook postInstall
  '';

  meta = {
    description = "Desktop download manager for Real-Debrid, TorBox, and Premiumize";
    homepage = "https://github.com/CasaVargas/DebridDownloader";
    license = lib.licenses.gpl3Only;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "debriddownloader";
  };
}
