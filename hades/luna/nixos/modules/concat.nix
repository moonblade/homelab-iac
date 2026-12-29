# Concat video editor — free open-source editor (AppImage)
# Source: https://github.com/jub0t/concat
# Version: 0.2.15
# Installed via appimageTools since Concat is not in nixpkgs.
{ config, lib, pkgs, ... }:

let
  concat = pkgs.appimageTools.wrapType2 {
    pname = "concat";
    version = "0.2.15";
    src = pkgs.fetchurl {
      url = "https://github.com/jub0t/Concat/releases/download/v0.2.15/Concat-0.2.15-x86_64.AppImage";
      sha256 = "sha256-gle8eZGS6DDOoO6wNke1ZqHyyzCvi1ER/fLokY5CcLo=";
    };
    extraInstallCommands = let
      extracted = pkgs.appimageTools.extractType2 {
        pname = "concat";
        version = "0.2.15";
        src = pkgs.fetchurl {
          url = "https://github.com/jub0t/Concat/releases/download/v0.2.15/Concat-0.2.15-x86_64.AppImage";
          sha256 = "sha256-gle8eZGS6DDOoO6wNke1ZqHyyzCvi1ER/fLokY5CcLo=";
        };
      };
    in ''
      # Install desktop entry with correct Exec path
      install -Dm644 ${extracted}/usr/share/applications/concat.desktop \
        $out/share/applications/concat.desktop
      sed -i "s|Exec=concat|Exec=$out/bin/concat|" $out/share/applications/concat.desktop
      # Install icon
      install -Dm644 ${extracted}/usr/share/icons/hicolor/256x256/apps/concat.png \
        $out/share/icons/hicolor/256x256/apps/concat.png
    '';
    meta = with lib; {
      description = "Free and open-source video editor for Windows, Mac, Linux and Android";
      homepage = "https://github.com/jub0t/concat";
      license = licenses.agpl3Plus;
      platforms = [ "x86_64-linux" ];
      mainProgram = "concat";
    };
  };
in
{
  environment.systemPackages = [ concat ];
}
