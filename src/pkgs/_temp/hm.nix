# ──────────────────────────────────────────────────────────────────────────────
# src/pkgs/_temp/hm.nix
# ──────────────────────────────────────────────────────────────────────────────
# Home Manager Packages deemed temporary either:
#  - During testing/ auditing/ ...
#  - Awaiting proper Declarative configuration while in use
#  -
# ──────────────────────────────────────────────────────────────────────────────

{
  lib,
  pkgs,
  config,
  ...
}:
{
  imports = [
    ./qbittorrent.nix
    ./chess.nix
    ./syncthing_hm.nix
  ];

  config = {
    home.packages = with pkgs; [
      zotero
      mendeley

      # ────────────────────────────────────────────────────────────────────────
      # Extra (non-nix-supported) packages support/ tooling.
      # ────────────────────────────────────────────────────────────────────────
      appimage-run
      gearlever

      # ────────────────────────────────────────────────────────────────────────
      # Grok tooling: grok: CYPHEROS_GROK_TOOLING; for more.
      #
      # Grok Bot is currently handled via (appimage-run and/or GearLever);
      # the package is yet to be officially packaged under nixpkgs
      # ────────────────────────────────────────────────────────────────────────
      grok-build
      #grok-cli

      # ────────────────────────────────────────────────────────────────────────
      # Math-related Packages.
      # ────────────────────────────────────────────────────────────────────────
      geogebra6 # plotting (initiated by game dev assignment 2)
    ];
  };
}
