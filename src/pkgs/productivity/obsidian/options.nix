# ──────────────────────────────────────────────────────────────────────────────
# src/pkgs/productivity/obsidian/options.nix
# ──────────────────────────────────────────────────────────────────────────────

{
  lib,
  ...
}:
{
  options.cypher-os.pkgs.productivity.obsidian = {
    enable = lib.mkEnableOption "Obsidian Desktop Productivity App";
  };
}
