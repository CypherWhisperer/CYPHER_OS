# ──────────────────────────────────────────────────────────────────────────────
# src/pkgs/productivity/obsidian/plugins.nix
# ──────────────────────────────────────────────────────────────────────────────
# ──────────────────────────────────────────────────────────────────────────────
# ARCHITECTURE:
# ──────────────────────────────────────────────────────────────────────────────
# HM writes symlinks into <vault>/.obsidian/ from the Nix store.
# Obsidian cannot write back to those files at runtime — any plugin that
# persists to data.json must have its settings declared here under `settings`
# (mapped to its data.json).
#
# Any plugin desired active MUST be declared here.
# Do not mix declarative and manual plugin management for the same vault.
#
# ──────────────────────────────────────────────────────────────────────────────
# COMMUNITY PLUGINS:
# ──────────────────────────────────────────────────────────────────────────────
# communityPlugins accepts a list of Nix derivations (packages), not plain
# strings. Each plugin is a stdenv.mkDerivation that fetches the plugin source
# from GitHub. There is no pkgs.obsidianPlugins.* attribute set in nixpkgs —
# plugins are defined locally as callPackage expressions.
#
# ──────────────────────────────────────────────────────────────────────────────

{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.cypher-os.pkgs.productivity;
  catppuccinAccent = config.cypher-os.theme.accent;
  catppuccinFlavor = config.cypher-os.theme.flavor;
  d2Cfg = config.cypher-os.pkgs.dev.languages.d2;

  # ────────────────────────────────────────────────────────────────────────────
  # ── Plugin helper:
  # ────────────────────────────────────────────────────────────────────────────
  # Inline mkDerivation for small plugins. For larger ones, move to a
  # separate file and use pkgs.callPackage.
  #
  # Obsidian community plugins are Electron extensions loaded at runtime via
  # Node's require(): each plugin is a directory three files:
  #  - main.js - compiled JS bundle (actual plugin code)
  #  - manifest.json - plugin metadat (id, version, minAppVersion, etc.)
  #  - styles.css - Opional UI styles
  #
  # Obsidian loads main.js at runtime via Node's require().The compiled main.js
  # is NOT present in the plugin's git repository — it is a build artifact
  # published to GitHub Releases.
  #
  # Fetching the source tree via fetchFromGitHub therefore produces a derivation
  # with no main.js, and Obsidian throws "failed to load plugin" silently at
  # startup despite the symlink existing.
  #
  # Each file is fetched individually from the release page with fetchurl.
  # stylesHash is optional — pass null for plugins that don't ship styles.css.
  #
  # ────────────────────────────────────────────────────────────────────────────
  # To get hashes for a new plugin or version:
  # ────────────────────────────────────────────────────────────────────────────
  # nix-prefetch-url \
  #  https://github.com/<owner>/<repo>/releases/download/<version>/main.js
  #
  # nix-prefetch-url \
  #  https://github.com/<owner>/<repo>/releases/download/<version>/manifest.json
  #
  # nix-prefetch-url \
  #  https://github.com/<owner>/<repo>/releases/download/<version>/styles.css
  #
  # ────────────────────────────────────────────────────────────────────────────
  # Convert raw base32 output to SRI format:
  # ────────────────────────────────────────────────────────────────────────────
  #   nix hash convert --hash-algo sha256 --to sri <raw-hash>
  # ────────────────────────────────────────────────────────────────────────────
  mkPlugin =
    {
      pname,
      version,
      owner,
      repo,
      mainJsHash,
      manifestHash,
      stylesHash ? null,
    }:
    pkgs.stdenv.mkDerivation {
      inherit pname version;
      dontUnpack = true;
      dontBuild = true;
      installPhase =
        let
          mainJs = pkgs.fetchurl {
            url = "https://github.com/${owner}/${repo}/releases/download/${version}/main.js";
            hash = mainJsHash;
          };
          manifest = pkgs.fetchurl {
            url = "https://github.com/${owner}/${repo}/releases/download/${version}/manifest.json";
            hash = manifestHash;
          };
        in
        ''
          mkdir -p $out
          cp ${mainJs}   $out/main.js
          cp ${manifest} $out/manifest.json
          ${lib.optionalString (stylesHash != null) ''
            cp ${
              pkgs.fetchurl {
                url = "https://github.com/${owner}/${repo}/releases/download/${version}/styles.css";
                hash = stylesHash;
              }
            } $out/styles.css
          ''}
        '';
    };

  # ────────────────────────────────────────────────────────────────────────────
  # ── Plugin packages:
  # ────────────────────────────────────────────────────────────────────────────
  # Hashes are for compiled release assets fetched from GitHub Releases.
  # To update after nix flake update, re-run nix-prefetch-url for each file at
  # the new version tag, and convert with (check header comment block above).
  # ────────────────────────────────────────────────────────────────────────────
  pluginStyleSettings = mkPlugin {
    pname = "obsidian-style-settings";
    version = "1.0.9";
    owner = "mgmeyers";
    repo = "obsidian-style-settings";
    mainJsHash = "sha256-GCirqs2rTFV4twWmJcWFswUS+O+tTHz8WhjnDMNVdGg=";
    manifestHash = "sha256-nP/cIM8qoTVIIOAFC2lLD5tXZEbj1dRKNq6LAYflv7g=";
    stylesHash = "sha256-7nk30r5QZTqJzLMK5fBXKyNQfVt/EyjQBScaNjB1v9g=";
  };

  pluginObsidianGit = mkPlugin {
    pname = "obsidian-git";
    version = "2.32.1";
    owner = "Vinzent03";
    repo = "obsidian-git";
    mainJsHash = "sha256-S/dWc0TeclfCEQwoLRgMddZTjTKIdrKBFfYewls9qRU=";
    manifestHash = "sha256-j/iozkUHdWlnfFrqt7JsQvuNF9HQLU4ZmgY0t306JF8=";
    stylesHash = "sha256-Yao7ujEWP4kxzbhphGFPBy7atgE1uApuRe28zmB9MwA=";
  };

  pluginDataview = mkPlugin {
    pname = "dataview";
    version = "0.5.67";
    owner = "blacksmithgu";
    repo = "obsidian-dataview";
    mainJsHash = "sha256-YyYDb51+5z2yJtXKUeB3Sx4YG+gJZWcn/xvQSDovY2s=";
    manifestHash = "sha256-P1XnPUPruazBaKbXsguFS29EXcvoVwWIVLHbhLgkqBw=";
    stylesHash = "sha256-z8T/vXpQffcNan0khWGks5v2y1RbuEeKWoCsju4YxGw=";
  };

  pluginTemplater = mkPlugin {
    pname = "templater-obsidian";
    version = "2.9.0";
    owner = "SilentVoid13";
    repo = "Templater";
    mainJsHash = "sha256-XgFb/QNzwwG/EImvGKdg6m52ObKNDrON6lAmd7pBkjs=";
    manifestHash = "sha256-yVvGyxFPW8Bw0ZMWnvTSniaCnY+ry5AipoxJ6Ew9KiI=";
    stylesHash = "sha256-Gg1JMSz6ZWamB6HkN6VyoAsWQ79EOpNI2Wpo12s9mas=";
  };

  pluginRecentFiles = mkPlugin {
    pname = "recent-files-obsidian";
    version = "1.7.4";
    owner = "tgrosinger";
    repo = "recent-files-obsidian";
    mainJsHash = "sha256-Ro5wlq6PpwwUnkSEgxpWvZU9JAD6EDYklxFKReHckls=";
    manifestHash = "sha256-nc6Z5vD6zBonFVc6ybK0Rvy1XZ8wwwlOkGyCCovQ6lQ=";
    # no styles.css in this release
  };

  pluginCalendar = mkPlugin {
    pname = "calendar";
    version = "1.5.10";
    owner = "liamcain";
    repo = "obsidian-calendar-plugin";
    mainJsHash = "sha256-f7M56c+f2+WoAforirhbNmtbN3f70ZPLyHKLwncR0SU=";
    manifestHash = "sha256-8+lYEzhkhRK6oS1bRYSQ9/02eRj3vba9hhcc5Xvn0Is=";
    # no styles.css in this release
  };

  # ────────────────────────────────────────────────────────────────────────────
  # CANVAS RELATED.
  # ────────────────────────────────────────────────────────────────────────────
  pluginAdvancedCanvas = mkPlugin {
    pname = "advanced-canvas";
    version = "6.2.1";
    owner = "Developer-Mike";
    repo = "obsidian-advanced-canvas";
    mainJsHash = "sha256-J2wnJ5P6oVkxXf+s9SdpfcuV4KDeNswy2aipZfFqWr8=";
    manifestHash = "sha256-WzUcGP0bFHokKXghYbEq4HfOVM6oOs/mqtABjoNUNyw=";
    stylesHash = "sha256-WBiZf6PInCdKzJpH9yTrlJGNZnHG9JnYXXN2aW52PAs=";
  };

  pluginOptimizeCanvasConnections = mkPlugin {
    pname = "optimize-canvas-connections";
    version = "1.0.0";
    owner = "felixchenier";
    repo = "obsidian-optimize-canvas-connections";
    mainJsHash = "sha256-sadDBFF7K6ENah9b2DQedM28TIugCqTBcMp5m1f0F/M=";
    manifestHash = "sha256-0z5SO0QjQw86i0T4s5usT6pfudq+Esa5uoYK9wDzjcI=";
    # no styles.css in releases
  };

  pluginCanvasFilter = mkPlugin {
    pname = "obsidian-canvas-filter";
    version = "0.9.4";
    owner = "IKoshelev";
    repo = "Obsidian-Canvas-Filter";
    mainJsHash = "sha256-b2y/XCRr3V413n/D5B//cJ0WbSbw188YDorRb7h7UMI=";
    manifestHash = "sha256-ZtgWYcJ/wcnXo+/wE1TfAQ1tSuvWq2WZTbp/mC4LtPc=";
    stylesHash = "sha256-NNq6X4QF/nehZymrFYosSvXBk008n+N2/Yw59bxrryw=";
  };

  pluginD2 = mkPlugin {
    pname = "d2-obsidian";
    version = "1.1.4";
    owner = "terrastruct";
    repo = "d2-obsidian";
    mainJsHash = "sha256-lYD4oxlGYk0+DaQO9zidd7Aey8oBTyrJ2lPf/OxzY80=";
    manifestHash = "sha256-P9rRA18GNmoVEabILnhASOlhWKkJPWB0BASWNWmRhzg=";
    stylesHash = "sha256-j+WA+FnGzyrW+81gC9ObWfkJCWzogRWNDFjRfB+zYYU=";
  };

  # ────────────────────────────────────────────────────────────────────────────
  # PDF++ — link-based and file-embedded PDF annotation.
  # Releases: https://github.com/RyotaUshio/obsidian-pdf-plus/releases
  # ────────────────────────────────────────────────────────────────────────────
  pluginPdfPlus = mkPlugin {
    pname = "obsidian-pdf-plus";
    version = "0.40.31";
    owner = "RyotaUshio";
    repo = "obsidian-pdf-plus";
    mainJsHash = "sha256-P9OVygFf+BLfikjnXaDsenq1pvWUBtN1RwiYsfcqrJM=";
    manifestHash = "sha256-3KUBZbdDFs2yt2ySCEN0mXvnlJ0hazHvzswrgv9KCGw=";
    stylesHash = "sha256-TZRNbqeqWB/c2DZ8nYqwnzfFqMWU4zZUd5X3ny7eQGY=";
  };
in
{
  imports = [ ./options.nix ];
  config = lib.mkIf (cfg.enable && cfg.obsidian.enable) {
    programs.obsidian = {
      defaultSettings = {
        # ──────────────────────────────────────────────────────────────────────
        # ── Core Plugins:
        # ──────────────────────────────────────────────────────────────────────
        # These are Obsidian's built-in plugins. All are enabled by default in
        # the HM module — listed explicitly here allowing commenting out what
        # isn't used and have an auditable record.
        # ──────────────────────────────────────────────────────────────────────
        corePlugins = [
          # ────────────────────────────────────────────────────────────────────
          # ── Navigation & UI:
          # ────────────────────────────────────────────────────────────────────
          "file-explorer" # left-panel file tree
          "global-search" # vault-wide full-text search
          "switcher" # Ctrl+O (quick open palette) quick note switcher
          "command-palette" # Ctrl+P quick command launcher
          "bookmarks" # persisitent notes, headings, searches to sidebar
          "outline" # heading tree of current note (ease of in-note navigation)
          "page-preview" # hover popover preview on internal links
          "backlink" # shows which notes link to the current note
          "outgoing-link" # panel showing links from current note
          "tag-pane" # tag browser (sidebar listing all tags)
          "word-count" # document word count in status bar

          # ────────────────────────────────────────────────────────────────────
          # ── Editing:
          # ────────────────────────────────────────────────────────────────────
          "editor-status" # cursor position in status bar
          "templates" # basic templating (use Templater plugin for power use)
          "note-composer" # merge/split/extract note operations.
          "slash-command" # / trigger for commands inline

          # ────────────────────────────────────────────────────────────────────
          # ── Knowledge graph & canvas:
          # ────────────────────────────────────────────────────────────────────
          "graph" # knowledge graph visualisation (local + global)
          "canvas" # infinite spatial canvas.

          # ────────────────────────────────────────────────────────────────────
          # ── Daily workflow:
          # ────────────────────────────────────────────────────────────────────
          "file-recovery" # snapshot-based file recovery — always keep this on.

          # ────────────────────────────────────────────────────────────────────
          # one-note-per-day journaling / scratchpad
          # Each entry in defaultSettings.corePlugins accepts a settings field
          # of type nullOr (attrsOf anything) — core plugin settings are
          # declared inline on the plugin entry itsel.
          # ────────────────────────────────────────────────────────────────────
          {
            name = "daily-notes";
            settings = {
              "folder" = "THE_CHAMBER_OF_SECRETS/00_MASTER_JOURNAL/DAILY_NOTES";
              "format" = "YYYY_MM_DD";
              "template" = ""; # path to a template note if needed;

              # ────────────────────────────────────────────────────────────────
              # true = opens today's note automatically on Obsidian launch
              # ────────────────────────────────────────────────────────────────
              "autorun" = false;
            };
          }

          # ────────────────────────────────────────────────────────────────────
          # ── Data & structure:
          # ────────────────────────────────────────────────────────────────────

          # ────────────────────────────────────────────────────────────────────
          # Obsidian's native database/property system (new in 1.8)
          # ────────────────────────────────────────────────────────────────────
          "bases"

          # ────────────────────────────────────────────────────────────────────
          # (frontmatter properties panel) surfaces YAML frontmatter as visual
          # property panel.
          # ────────────────────────────────────────────────────────────────────
          "properties"

          # ────────────────────────────────────────────────────────────────────
          # built-in browser pane — needed for webpage cards on canvas
          # ────────────────────────────────────────────────────────────────────
          "webviewer"

          # ────────────────────────────────────────────────────────────────────
          # ..:
          # ────────────────────────────────────────────────────────────────────
          "audio-recorder" # record audio notes from within Obsidian
          "markdown-importer"
          "slides" # presentation mode for notes
          "workspaces"
          "zk-prefixer"

          # "footnotes"
          # "publish"
          # "random-note"
          # "sync"
        ];

        # ──────────────────────────────────────────────────────────────────────
        # ── Community plugins:
        # ──────────────────────────────────────────────────────────────────────
        # Each entry is either a bare derivation (pkg only) or a submodule:
        #   { pkg = <drv>; enable = true; settings = { ... }; }
        #
        # `settings` maps directly to the plugin's
        # .obsidian/plugins/<id>/data.json.
        #
        # ──────────────────────────────────────────────────────────────────────
        communityPlugins = [
          # ────────────────────────────────────────────────────────────────────
          # Style Settings — REQUIRED for Catppuccin flavor/accent selection.
          # Without this, the Catppuccin options panel in Preferences →
          # Appearance is empty and the theme renders with its default palette
          # only.
          # ────────────────────────────────────────────────────────────────────
          {
            pkg = pluginStyleSettings;
            # ──────────────────────────────────────────────────────────────────
            # settings here become data.json for the style-settings plugin.
            # ──────────────────────────────────────────────────────────────────
            settings = {
              "catppuccin@@accent" = catppuccinAccent;
              "catppuccin@@flavor" = catppuccinFlavor;
            };
          }

          # ────────────────────────────────────────────────────────────────────
          # Obsidian Git — auto-commit vault to a git remote.
          # ────────────────────────────────────────────────────────────────────
          {
            pkg = pluginObsidianGit;
            settings = {
              "autoSaveInterval" = 15; # commit every 15 minutes
              "autoPushInterval" = 0; # 0 = push on each commit
              "commitMessage" = "vault: auto-commit {{date}}";
              "disablePopups" = false;
              "showStatusBar" = true;
            };
          }

          # ────────────────────────────────────────────────────────────────────
          # Dataview — query vault frontmatter like a database.
          # ────────────────────────────────────────────────────────────────────
          {
            pkg = pluginDataview;
            settings = {
              "enableDataviewJs" = true;
              "enableInlineDataviewJs" = false; # enable only if inline DQL used
              "warnOnEmptyResult" = false;
              "defaultDateFormat" = "dd/MM/yyyy";
              "defaultDateTimeFormat" = "HH:mm - dd/MM/yyyy";
            };
          }

          # ────────────────────────────────────────────────────────────────────
          # Templater — advanced dynamic templating.
          # Supersedes the built-in Templates plugin for anything non-trivial.
          # ────────────────────────────────────────────────────────────────────
          {
            pkg = pluginTemplater;
            settings = {
              "trigger_on_file_creation" = false;
              "auto_jump_to_cursor" = true;
              "templates_folder" = "TEMPLATES"; # adjust to your vault layout
            };
          }

          {
            pkg = pluginD2;
            settings = {
              "layoutEngine" = d2Cfg.layoutEngine;
              "themeID" = d2Cfg.themeId;
              "pad" = d2Cfg.pad;
              "sketch" = d2Cfg.sketch;

              # ────────────────────────────────────────────────────────────────
              # px cap before the render scrolls; tune to taste
              # ────────────────────────────────────────────────────────────────
              "containerHeight" = 800;

              # ────────────────────────────────────────────────────────────────
              # ms after last keystroke before re-render (plugin min: 100)
              # ────────────────────────────────────────────────────────────────
              "debounce" = 500;

              # ────────────────────────────────────────────────────────────────
              # "path" left unset deliberately: Obsidian on NixOS/Home Manager
              # inherits $PATH from the session, and home.sessionVariables in
              # `pkgs/dev/languages/d2.nix` already puts `d2` on it — so the
              # plugin's own PATH probing (it checks common install locations +
              # $PATH) finds it without help. Only set this if Obsidian is
              # sandboxed/launched with a stripped PATH
              # (e.g. a .desktop entry that doesn't source our shell env).
              # ────────────────────────────────────────────────────────────────
            };
          }

          # ────────────────────────────────────────────────────────────────────
          # PDF++ — settings map to .obsidian/plugins/pdf-plus/data.json
          # Docs: https://ryotaushio.github.io/obsidian-pdf-plus/
          # ────────────────────────────────────────────────────────────────────
          {
            pkg = pluginPdfPlus;
            settings = {
              # ────────────────────────────────────────────────────────────────
              # ── Updates ─────────────────────────────────────────────────────
              # ────────────────────────────────────────────────────────────────
              # The plugin version is pinned by Nix. The built-in 24h update
              # checker would only produce notifications that cannot be acted on.
              # ────────────────────────────────────────────────────────────────
              "autoCheckForUpdates" = false;

              # ────────────────────────────────────────────────────────────────
              # ── Writing annotations into the PDF file ───────────────────────
              # ────────────────────────────────────────────────────────────────
              # Master switch for the file-embedded mode (highlights, links and
              # comments written into the PDF itself, visible in other viewers).
              # This mutates the file, so it should only ever touch working
              # copies.
              # ────────────────────────────────────────────────────────────────
              "enablePDFEdit" = true;
              # ────────────────────────────────────────────────────────────────
              # Author name stamped on embedded annotations.
              # ────────────────────────────────────────────────────────────────
              "author" = "Cypher Whisperer";
              # ────────────────────────────────────────────────────────────────
              # false = highlights are link-only by default; embedding is opt-in
              # per highlight through the write-to-file toggle in the toolbar.
              # ────────────────────────────────────────────────────────────────
              "defaultWriteFileToggle" = false;
              # ────────────────────────────────────────────────────────────────
              # Opacity of highlights written into the file.
              # ────────────────────────────────────────────────────────────────
              "writeHighlightToFileOpacity" = 0.2;
              # ────────────────────────────────────────────────────────────────
              # Keep confirmation prompts for destructive actions. Deleting an
              # annotation that has backlinks asks first.
              # ────────────────────────────────────────────────────────────────
              "enableAnnotationDeletion" = true;
              "warnEveryAnnotationDelete" = false;
              "warnBacklinkedAnnotationDelete" = true;

              # ────────────────────────────────────────────────────────────────
              # ── Backlink highlighting (link-based mode) ─────────────────────
              # ────────────────────────────────────────────────────────────────
              # Every vault link that targets a PDF selection is drawn as a
              # highlight in the viewer. This is the core two-way trace.
              # ────────────────────────────────────────────────────────────────
              "highlightBacklinks" = true;
              "selectionBacklinkVisualizeStyle" = "highlight";
              # ────────────────────────────────────────────────────────────────
              # Highlight the matching passage in the PDF when hovering a
              # backlink in the backlinks pane, and the reverse.
              # ────────────────────────────────────────────────────────────────
              "highlightBacklinksPane" = true;
              "highlightOnHoverBacklinkPane" = true;
              # ────────────────────────────────────────────────────────────────
              # Canvas cards that link into a PDF also produce highlights.
              # ────────────────────────────────────────────────────────────────
              "highlightBacklinksInCanvas" = true;
              # ────────────────────────────────────────────────────────────────
              # Backlinks pane shows only links to the page currently open.
              # ────────────────────────────────────────────────────────────────
              "filterBacklinksByPageDefault" = true;
              # ────────────────────────────────────────────────────────────────
              # Double-clicking a highlight opens its backlink.
              # ────────────────────────────────────────────────────────────────
              "doubleClickHighlightToOpenBacklink" = true;
              # ────────────────────────────────────────────────────────────────
              # Hovering a highlight shows a preview of the linking note.
              # ────────────────────────────────────────────────────────────────
              "hoverHighlightAction" = "preview";

              # ────────────────────────────────────────────────────────────────
              # ── Note ↔ PDF association ──────────────────────────────────────
              # ────────────────────────────────────────────────────────────────
              # Frontmatter property that ties a markdown note to a PDF
              # (e.g. `PDF: "[[book.pdf]]"`), giving each book a home note.
              # Use a real Obsidian property, not a Dataview inline field;
              # the plugin warns about the latter.
              # ────────────────────────────────────────────────────────────────
              "proxyMDProperty" = "PDF";

              # ────────────────────────────────────────────────────────────────
              # ── Copy formats ────────────────────────────────────────────────
              # ────────────────────────────────────────────────────────────────
              # Copied links are wrapped in a callout of this type, which
              # carries the highlight colour in its metadata.
              # ────────────────────────────────────────────────────────────────
              "useCallout" = true;
              "calloutType" = "PDF";
              "calloutIcon" = "highlighter";
              # ────────────────────────────────────────────────────────────────
              # Collapse line breaks in copied text and clean up hyphenation.
              # ────────────────────────────────────────────────────────────────
              "copyAsSingleLine" = true;

              # ────────────────────────────────────────────────────────────────
              # ── Highlight palette (Catppuccin Mocha) ────────────────────────
              # ────────────────────────────────────────────────────────────────
              # Names are the colour keys used in link metadata (lower-cased).
              # ────────────────────────────────────────────────────────────────
              "colors" = {
                "Yellow" = "#f9e2af";
                "Red" = "#f38ba8";
                "Note" = "#89b4fa";
                "Important" = "#cba6f7";
                "Green" = "#a6e3a1";
              };

              # ────────────────────────────────────────────────────────────────
              # ── Viewer behaviour ────────────────────────────────────────────
              # ────────────────────────────────────────────────────────────────
              "defaultZoomValue" = "page-width";
              # ────────────────────────────────────────────────────────────────
              # Reuse one tab per PDF instead of opening duplicates.
              # ────────────────────────────────────────────────────────────────
              "singleTabForSinglePDF" = true;
              "usePageUpAndPageDown" = true;

              # ────────────────────────────────────────────────────────────────
              # ── Obsidian compatibility ──────────────────────────────────────
              # ────────────────────────────────────────────────────────────────
              # Workaround for the text-selection bug introduced in Obsidian 1.9
              # (links to selections could not be copied). Keep on.
              # ────────────────────────────────────────────────────────────────
              "fixObsidianTextSelectionBug" = true;

              # ────────────────────────────────────────────────────────────────
              # ── Optional: Vim keybindings in the PDF viewer ─────────────────
              # ────────────────────────────────────────────────────────────────
              # "vim" = true;

              # ────────────────────────────────────────────────────────────────
              # ── Optional: copy → focus → paste automation ───────────────────
              # ────────────────────────────────────────────────────────────────
              # Selecting text copies a link, focuses the target note and pastes
              # it. Powerful, but it changes how selections behave.
              # ────────────────────────────────────────────────────────────────
              # "autoCopy" = true;
              # "autoFocus" = true;
              # "autoPaste" = true;
            };
          }

          # ────────────────────────────────────────────────────────────────────
          # Recent Files — sidebar panel of recently opened notes.
          # ────────────────────────────────────────────────────────────────────
          pluginRecentFiles # bare derivation — no settings needed

          pluginCalendar # bare derivation — no settings needed
          pluginAdvancedCanvas
          pluginOptimizeCanvasConnections
          pluginCanvasFilter
        ];
      };
    };
  };
}
