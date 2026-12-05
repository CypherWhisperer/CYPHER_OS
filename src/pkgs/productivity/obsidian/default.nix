# ──────────────────────────────────────────────────────────────────────────────
# src/pkgs/productivity/obsidian/default.nix
# ──────────────────────────────────────────────────────────────────────────────

{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.cypher-os.pkgs.productivity;
in
{
  imports = [
    ./options.nix
    ./app_settings.nix
    ./keymaps.nix
    ./plugins.nix
    ./theme.nix
    ./vault.nix
  ];

  config = lib.mkIf (cfg.enable && cfg.obsidian.enable) {
    programs.obsidian = {
      enable = true;
      package = pkgs.obsidian;

      # ────────────────────────────────────────────────────────────────────────
      # defaultSettings apply to all vaults. Vault-specific settings.* override
      # these. defaultSettings only has the typed sub-options the module
      #
      # explicitly defines: {
      #  appearance, app, corePlugins, communityPlugins, themes, cssSnippets,
      #  hotkeys, extraFiles
      # }.
      # Defined in multiple files in this directory: separation of concerns.
      # ────────────────────────────────────────────────────────────────────────
    };
  };
}
