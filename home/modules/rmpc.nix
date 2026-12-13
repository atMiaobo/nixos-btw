{ pkgs, inputs, config, ... }:

let
  unstable =
    inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system};

  musicDir =
    "${config.home.homeDirectory}/Music/Spotify downloads/spotify-downloader/liked-songs";
in
{
  programs.rmpc = {
    enable = true;
    package = unstable.rmpc;

    config = ''
      (
        address: "127.0.0.1:6600",
        lyrics_dir: Some("${musicDir}"),
        enable_lyrics_index: true,
        enable_lyrics_hot_reload: false,
        enable_mouse: true,
        max_fps: 30,
        browser_song_sort: [Disc, Track, Artist, Title],
        album_art: (
          method: Kitty,
        ),
      )
    '';
  };

  services.mpd = {
    enable = true;
    musicDirectory = musicDir;

    network = {
      startWhenNeeded = true;
      listenAddress = "127.0.0.1";
      port = 6600;
    };

    extraConfig = ''
      auto_update "yes"
      max_playlist_length "100000"

      audio_output {
        type "pipewire"
        name "PipeWire"
        mixer_type "software"
      }
    '';
  };

  home.packages = with pkgs; [
    mpc
    playerctl
  ];
}
