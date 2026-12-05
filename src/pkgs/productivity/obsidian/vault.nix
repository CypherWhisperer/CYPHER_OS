# ──────────────────────────────────────────────────────────────────────────────
# src/pkgs/productivity/obsidian/vault.nix
# ──────────────────────────────────────────────────────────────────────────────

{
  lib,
  config,
  cypherOsConstants,
  ...
}:
let
  cfg = config.cypher-os.pkgs.productivity;
  # ────────────────────────────────────────────────────────────────────────────
  # NOTE: The assertion related to this is currently in ./defaults.nix but is
  # expected to be moved under ./obsidian/ once ./obsidian.nix is modularized
  # ────────────────────────────────────────────────────────────────────────────
  homeRelativeVaultPath = lib.removePrefix "${cypherOsConstants.homeDirectory}/" cypherOsConstants.obsidianVaultRoot;
in
{
  imports = [ ./options.nix ];
  config = lib.mkIf (cfg.enable && cfg.obsidian.enable) {
    programs.obsidian = {
      # ────────────────────────────────────────────────────────────────────────
      # ── Vault Declaration:
      # ────────────────────────────────────────────────────────────────────────
      # `target` is relative to $HOME. The vault directory will be created by HM
      # if it doesn't exist. Actual notes inside are never touched — only
      # the .obsidian/ subdirectory is managed.
      # notes, .git, .trash, and everything else are never modified.
      # ────────────────────────────────────────────────────────────────────────

      vaults = {
        # ──────────────────────────────────────────────────────────────────────
        # Vault name (the Nix attribute key) is arbitrary — it's just an
        # identifier within the HM module. The `target` is what actually
        # matters: it's the path relative to $HOME that HM will manage
        # .obsidian/ inside.
        #
        # If coming from an already existing vault with hand-crafted .obsidian/
        # (appearance.json, app.json, core-plugins.json, graph.json,
        # workspace.json), switching to the declarative module will OVERWRITE
        # those files with HM-managed symlinks. Back up .obsidian/ before the
        # first `home-manager switch` with this enabled:
        #
        #   cp -r ~/PATH/TO/YOUR/VAULT/.obsidian \
        #          ~/PATH/TO/YOUR/VAULT/.obsidian.bak
        #
        # Then inspect the backed-up JSONs to port your existing appearance/app
        # settings into the `settings` block here if you want to preserve them
        # declaratively.
        # ──────────────────────────────────────────────────────────────────────
        my-obsidian-notes = {
          # ────────────────────────────────────────────────────────────────────
          # NOTE: The assertion related to this is currently in ./defaults.nix
          # but is expected to be moved under ./obsidian/ once ./obsidian.nix is
          # modularized
          # ────────────────────────────────────────────────────────────────────
          target = homeRelativeVaultPath; # "DATA/FILES/PROJECTS/PRIVATE/OBSIDIAN_NOTES";

          # ────────────────────────────────────────────────────────────────────
          # vault-specific overrides — uncomment and adjust if this vault
          # should diverge from defaultSettings above.
          # ────────────────────────────────────────────────────────────────────
          # settings.appearance.cssTheme = "Minimal";
          # settings.corePlugins = [ ... ];
          # settings.{app,appearance,corePlugins,communityPlugins,cssSnippets,themes,hotkeys,extraFiles}
          # ────────────────────────────────────────────────────────────────────
        };
      };
    };
  };
}
