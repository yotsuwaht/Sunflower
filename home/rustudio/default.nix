
{ pkgs, lib, ... }:

let
  rustudio = pkgs.writeShellScriptBin "rustudio" ''
    export LD_LIBRARY_PATH="${
      lib.makeLibraryPath [
        pkgs.stdenv.cc.cc.lib
        pkgs.alsa-lib
        pkgs.systemd
        pkgs.wayland
        pkgs.libxkbcommon
        pkgs.libglvnd
        pkgs.vulkan-loader
        pkgs.libffi
      ]
    }:/run/opengl-driver/lib"

    export XKB_CONFIG_ROOT="${pkgs.xkeyboard-config}/share/X11/xkb"

    exec "$HOME/.local/lib/rustudio/rustudio" "$@"
  '';
in
{
  home.packages = [ rustudio ];

  xdg.desktopEntries.rustudio = {
    name = "Rustudio";
    genericName = "Roblox Studio";
    exec = "rustudio %U";
    icon = "applications-development";
    terminal = false;
    categories = [ "Development" "IDE" ];
  };
}

