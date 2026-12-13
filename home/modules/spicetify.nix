{ pkgs, inputs, ... }:

  #Spicetify
let
  spicePkgs =
    inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};

  catppuccinFlamingo = {
    src = pkgs.writeTextDir "catppuccin-flamingo.js" ''
      localStorage.setItem("catppuccin-accentColor", "flamingo");
      window.dispatchEvent(new Event("storage"));
    '';
    name = "catppuccin-flamingo.js";
  };
in
{
  programs.spicetify = {
    enable = true;

    theme = spicePkgs.themes.catppuccin;
    colorScheme = "macchiato";

    enabledExtensions = with spicePkgs.extensions; [
      adblock
      beautifulLyrics
      catppuccinFlamingo
    ];
  };
}

