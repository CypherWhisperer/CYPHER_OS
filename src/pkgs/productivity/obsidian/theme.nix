# ──────────────────────────────────────────────────────────────────────────────
# src/pkgs/productivity/obsidian/theme.nix
# ──────────────────────────────────────────────────────────────────────────────
# CATPPUCCIN THEMING:
# ──────────────────────────────────────────────────────────────────────────────
# catppuccin/nix DOES support Obsidian. When catppuccin.enable = true is set
# globally and programs.obsidian.enable = true, catppuccin/nix automatically
# injects a Catppuccin theme derivation into
# programs.obsidian.defaultSettings.themes.
#
# Do NOT also declare defaultSettings.themes manually — the HM obsidian module
# uses findSingle over the themes list and throws "Only one theme can be enabled
# at a time." if more than one entry has enable = true.
# ──────────────────────────────────────────────────────────────────────────────

{
  lib,
  config,
  ...
}:
let
  cfg = config.cypher-os.pkgs.productivity;

  # ────────────────────────────────────────────────────────────────────────────
  # ── Theme helper:
  # ────────────────────────────────────────────────────────────────────────────
  # NOTE: THEME MANAGEMENT DELEGATED TO (catppuccin/nix). Prior implementation:
  # ────────────────────────────────────────────────────────────────────────────
  #mkTheme =
  #  {
  #    pname,
  #    version,
  #    owner,
  #    repo,
  #    rev ? version,
  #    hash,
  #  }:
  #
  #  pkgs.stdenv.mkDerivation {
  #    inherit pname version;
  #
  #    src = pkgs.fetchFromGitHub {
  #      inherit
  #       owner
  #       repo
  #       rev
  #       hash
  #    };
  #
  #    dontBuild = true;
  #    installPhase = ''
  #      mkdir -p $out
  #      cp manifest.json $out/
  #      [ -f obsidian.css ] && cp obsidian.css $out/
  #    '';
  #  };
  #};
  # ────────────────────────────────────────────────────────────────────────────

  # ────────────────────────────────────────────────────────────────────────────
  # ── Theme packages:
  # ────────────────────────────────────────────────────────────────────────────
  # NOTE: THEME MANAGEMENT DELEGATED TO (catppuccin/nix). Prior implementation:
  # ────────────────────────────────────────────────────────────────────────────
  #themeCatppuccin = mkTheme {
  #  pname = "catppuccin";
  #  version = "2.0.4";
  #  owner = "catppuccin";
  #  repo = "obsidian";
  #  rev = "v2.0.4";
  #  hash = "sha256-fbPkZXlk+TTcVwSrt6ljpmvRL+hxB74NIEygl4ICm2U=";
  #};
  # ────────────────────────────────────────────────────────────────────────────
in
{
  imports = [ ./options.nix ];
  config = lib.mkIf (cfg.enable && cfg.obsidian.enable) {
    programs.obsidian = {
      defaultSettings = {
        appearance = {
          # ────────────────────────────────────────────────────────────────────
          # Catppuccin community theme.
          # NOTE: THEME MANAGEMENT DELEGATED TO (catppuccin/nix).
          # Prior implementation:
          # ────────────────────────────────────────────────────────────────────
          # "cssTheme" = "Catppuccin";
          # ────────────────────────────────────────────────────────────────────

          # ────────────────────────────────────────────────────────────────────
          # Font Management.
          # ────────────────────────────────────────────────────────────────────
          # Note textFontFamily — Obsidian has three separate font slots:
          # interface, text (body), and monospace.
          #
          # If you only two are set, the third resets to system default.
          # ────────────────────────────────────────────────────────────────────
          "interfaceFontFamily" = "Courier"; # UI font
          "monospaceFontFamily" = "Courier"; # code/monospace font
          "textFontFamily" = "Courier"; # reading/editor body font
          "baseFontSize" = 14;

          # ────────────────────────────────────────────────────────────────────
          # Theme mode. Obsidian respects the OS setting when set to false/unset
          # force dark explicitly if you want to guarantee Mocha.
          # "theme" = "obsidian";  # "obsidian" = dark, "moonstone" = light
          # ────────────────────────────────────────────────────────────────────
        };

        # ──────────────────────────────────────────────────────────────────────
        # ── Themes:
        # ──────────────────────────────────────────────────────────────────────
        # Declares themes available in Obsidian's Appearance → Themes list.
        # `cssTheme` above selects which one is active.
        # Letting catppuccin/nix take control over theming as it should
        # ──────────────────────────────────────────────────────────────────────
        # themes = [ themeCatppuccin ];
        # ──────────────────────────────────────────────────────────────────────

        # ──────────────────────────────────────────────────────────────────────
        # ── CSS snippets:
        # ──────────────────────────────────────────────────────────────────────
        # Inline snippets (text =) or file references (source =).
        # These are placed in .obsidian/snippets/ and can be toggled in
        # Appearance → CSS Snippets.
        # ──────────────────────────────────────────────────────────────────────
        cssSnippets = [
          {
            name = "stop-blinking-cursor";
            text = ''
              /* Disable blinking cursor in editor */
              .cm-cursorLayer { animation: none !important; }
            '';
          }
          # ────────────────────────────────────────────────────────────────────
          # To add a file-based snippet:
          # { source = ./snippets/my-snippet.css; }
          # ────────────────────────────────────────────────────────────────────
        ];
      };
    };
  };
}
