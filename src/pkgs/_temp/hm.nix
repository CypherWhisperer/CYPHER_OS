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
  ];

  config = {
    home.packages = with pkgs; [
      zotero

      # ────────────────────────────────────────────────────────────────────────
      # Extra (non-nix-supported) packages support/ tooling.
      # ────────────────────────────────────────────────────────────────────────
      appimage-run
      gearlever

      # ────────────────────────────────────────────────────────────────────────
      # Grok tooling: grok: CYPHEROS_GROK_TOOLING; for more
      # ────────────────────────────────────────────────────────────────────────
      grok-build
      #grok-cli
    ];
  };
}
