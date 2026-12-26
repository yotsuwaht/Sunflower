{ pkgs, inputs, ... }:

let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  home.packages = with pkgs; [
    discord
    vlc
    mpv
    steam
    spicetify-cli
    (python3.withPackages (ps: [ ps.websocket-client ]))
    gh
    obs-studio
    obs-cli
  ];

  xdg.desktopEntries.spotify = {
  name = "Spotify";
  genericName = "Music Player";
  exec = "spotify --remote-debugging-port=9222 --remote-debugging-address=127.0.0.1 %U";
  icon = "spotify-client";
  terminal = false;
  categories = [ "Audio" "Music" "Player" "AudioVideo" ];
  mimeType = [ "x-scheme-handler/spotify" ];
};

  programs.spicetify = {
    enable = true;

    enabledExtensions = with spicePkgs.extensions; [
      adblock
    ];
    theme = {
      name = "Sunflower";
      src = ./spicetify-theme;
    };
  };

     systemd.user.services.spicetify-css-server = {
        Unit = {
        Description = "Sunflower Spotify CSS server";
      };

      Service = {
        ExecStart = "${pkgs.python3}/bin/python3 -m http.server 8765 --bind 127.0.0.1 --directory %h/.config/sunflower/spotify";
       Restart = "on-failure";
      };

      Install.WantedBy = [ "default.target" ];
    };

    systemd.user.services.spicetify-theme-watcher = {
  Unit = {
    Description = "Watch Sunflower Spotify theme changes";
    After = [ "spicetify-css-server.service" ];
    Requires = [ "spicetify-css-server.service" ];
  };

  Service = {
    ExecStart = "${pkgs.spicetify-cli}/bin/spicetify watch -s";
    Restart = "on-failure";
  };

  Install.WantedBy = [ "default.target" ];
};
}
