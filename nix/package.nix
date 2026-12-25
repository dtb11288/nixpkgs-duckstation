{ appimageTools, fetchurl, lib }:

let
  version = "preview-2026-12-25-13-10-24";
  src = fetchurl {
    url = "https://github.com/stenzek/duckstation/releases/download/preview/DuckStation-x64.AppImage";
    hash = "sha256-Oe4T5QFxgyTp1WTWryrR6uIsQUBtsWMi7UOWca+++zo=";
  };
  contents = appimageTools.extract {
    pname = "duckstation";
    inherit version src;
  };
in
appimageTools.wrapType2 {
  pname = "duckstation";
  inherit version src;

  extraPkgs = pkgs: [ pkgs.libgpg-error ];
  extraBwrapArgs = [
    "--unsetenv"
    "LD_LIBRARY_PATH"
  ];
  extraInstallCommands = ''
    install -Dm444 \
      ${contents}/usr/share/applications/org.duckstation.DuckStation.desktop \
      $out/share/applications/org.duckstation.DuckStation.desktop
    install -Dm444 \
      ${contents}/usr/share/icons/hicolor/512x512/apps/org.duckstation.DuckStation.png \
      $out/share/icons/hicolor/512x512/apps/org.duckstation.DuckStation.png
    substituteInPlace $out/share/applications/org.duckstation.DuckStation.desktop \
      --replace-fail 'TryExec=duckstation-qt' 'TryExec=duckstation' \
      --replace-fail 'Exec=duckstation-qt %f' 'Exec=duckstation %f'
  '';

  meta = {
    description = "PlayStation emulator from the DuckStation preview channel";
    homepage = "https://github.com/stenzek/duckstation";
    license = lib.licenses.gpl3Only;
    mainProgram = "duckstation";
    platforms = [ "x86_64-linux" ];
  };
}
