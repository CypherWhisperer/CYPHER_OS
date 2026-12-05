# ──────────────────────────────────────────────────────────────────────────────
# src/pkgs/_temp/system.nix
# ──────────────────────────────────────────────────────────────────────────────
# NixOS (system) Packages deemed temporary either:
#  - During testing/ auditing/ ...
#  - Awaiting proper Declarative configuration while in use
#  -
# ──────────────────────────────────────────────────────────────────────────────

{
  lib,
  #pkgs,
  config,
  ...
}:
{
  imports = [
    ./syncthing_system.nix
  ];

  config = {
    #environment.systemPackages = with pkgs; [];
  };
}
