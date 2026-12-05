# ──────────────────────────────────────────────────────────────────────────────
# src/pkgs/productivity/obsidian/keymaps.nix
# ──────────────────────────────────────────────────────────────────────────────

{
  lib,
  config,
  ...
}:
let
  cfg = config.cypher-os.pkgs.productivity;
in
{
  imports = [ ./options.nix ];
  config = lib.mkIf (cfg.enable && cfg.obsidian.enable) {
    programs.obsidian = {
      defaultSettings = {
        # ──────────────────────────────────────────────────────────────────────
        # ── Hotkeys:
        # ──────────────────────────────────────────────────────────────────────
        # Maps to hotkeys.json. Format:
        #  "plugin-id:command-id" = [ { modifiers = []; key = ""; } ];
        #
        # An empty list removes the default binding for that command.
        # ──────────────────────────────────────────────────────────────────────
        hotkeys = {
          # Quick navigation
          "command-palette:open" = [
            {
              modifiers = [ "Ctrl" ];
              key = "P";
            }
          ];
          "app:open-help" = [ ]; # remove default F1 binding
          "switcher:open" = [
            {
              modifiers = [ "Ctrl" ];
              key = "O";
            }
          ];
          "editor:swap-line-down" = [
            {
              modifiers = [ "Alt" ];
              key = "ArrowDown";
            }
          ];
          "editor:swap-line-up" = [
            {
              modifiers = [ "Alt" ];
              key = "ArrowUp";
            }
          ];
          "editor:toggle-bold" = [
            {
              modifiers = [ "Ctrl" ];
              key = "B";
            }
          ];
          "editor:toggle-italics" = [
            {
              modifiers = [ "Ctrl" ];
              key = "I";
            }
          ];
          # Sidebar toggles
          "app:toggle-left-sidebar" = [
            {
              modifiers = [ "Ctrl" ];
              key = "[";
            }
          ];
          "app:toggle-right-sidebar" = [
            {
              modifiers = [ "Ctrl" ];
              key = "]";
            }
          ];

          # Insert table — requires the Advanced Tables plugin you have declared
          "table-editor-obsidian:insert-table" = [
            {
              modifiers = [
                "Ctrl"
                "Shift"
              ];
              key = "T";
            }
          ];

          # Insert code block — no plugin needed, this is a core editor command
          "editor:insert-code-block" = [
            {
              modifiers = [
                "Ctrl"
                "Shift"
              ];
              key = "K";
            }
          ];

          # Tab management
          "workspace:new-tab" = [
            {
              modifiers = [ "Ctrl" ];
              key = "N";
            }
          ];
          "workspace:close-tab" = [
            {
              modifiers = [ "Ctrl" ];
              key = "W";
            }
          ];

          # tab navigation.
          "workspace:next-tab" = [
            {
              modifiers = [
                "Ctrl"
                "Alt"
              ];
              key = "ArrowRight";
            }
          ];
          "workspace:previous-tab" = [
            {
              modifiers = [
                "Ctrl"
                "Alt"
              ];
              key = "ArrowLeft";
            }
          ];
          "workspace:split-vertical" = [
            {
              modifiers = [
                "Ctrl"
                "Shift"
              ];
              key = "\\";
            }
          ];
          "workspace:split-horizontal" = [
            {
              modifiers = [
                "Ctrl"
                "Shift"
              ];
              key = "-";
            }
          ];

          # History navigation (vi-like keybinding).
          "app:go-back" = [
            {
              modifiers = [
                "Ctrl"
                "Alt"
              ];
              key = "H";
            }
          ];
          "app:go-forward" = [
            {
              modifiers = [
                "Ctrl"
                "Alt"
              ];
              key = "L";
            }
          ];
          "bookmarks:open" = [
            {
              modifiers = [
                "Ctrl"
                "Shift"
              ];
              key = "B";
            }
          ];

          # Graph
          "graph:open" = [
            {
              modifiers = [
                "Ctrl"
                "Shift"
              ];
              key = "G";
            }
          ];
          "graph:open-local" = [
            {
              modifiers = [
                "Ctrl"
                "Alt"
              ];
              key = "G";
            }
          ];

          # Daily note
          "daily-notes:goto-today" = [
            {
              modifiers = [ "Ctrl" ];
              key = "T";
            }
          ];

          # Fold/unfold headings (very useful for navigating structured notes)
          "editor:fold-all" = [
            {
              modifiers = [
                "Ctrl"
                "Shift"
              ];
              key = ".";
            }
          ];
          "editor:unfold-all" = [
            {
              modifiers = [
                "Ctrl"
                "Shift"
              ];
              key = ",";
            }
          ];
          "editor:toggle-fold" = [
            {
              modifiers = [ "Ctrl" ];
              key = ".";
            }
          ];

          # Toggle reading vs editing mode
          "markdown:toggle-preview" = [
            {
              modifiers = [ "Ctrl" ];
              key = "E";
            }
          ];

          # ── Canvas ──────────────────────────────────────────────────────────
          "canvas:new-file" = [
            {
              modifiers = [
                "Ctrl"
                "Shift"
              ];
              key = "C";
            }
          ]; # create new canvas
          "canvas:export-as-image" = [
            {
              modifiers = [
                "Ctrl"
                "Shift"
              ];
              key = "E";
            }
          ]; # export canvas to PNG/SVG

          # ────────────────────────────────────────────────────────────────────
          # canvas:convert-to-file has no default — assign if inline text cards
          # used heavily
          #
          # canvas:zoom-to-fit — already defaults to Shift+1 on most systems
          # override if needed
          # ────────────────────────────────────────────────────────────────────
        };
      };
    };
  };
}
