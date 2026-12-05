# ──────────────────────────────────────────────────────────────────────────────
# src/pkgs/productivity/obsidian/app_settings.nix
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
        # ── App settings:
        # ──────────────────────────────────────────────────────────────────────
        app = {
          # ────────────────────────────────────────────────────────────────────
          # ── Reading & editor behaviour:
          # ────────────────────────────────────────────────────────────────────
          # Constrains line width in reading/source view — reduces eye-tracking
          # fatigue on wide monitors.
          # ────────────────────────────────────────────────────────────────────
          "readableLineLength" = true; # constrain line width in reading mode

          # ────────────────────────────────────────────────────────────────────
          # Hides line numbers — cleaner prose environment; enable if heavy
          # structural editing is part of a workflow.
          # ────────────────────────────────────────────────────────────────────
          "showLineNumber" = false;

          # ────────────────────────────────────────────────────────────────────
          # Opens files in Live Preview by default — immediate rendered feedback
          # without a split pane.
          # ────────────────────────────────────────────────────────────────────
          "defaultViewMode" = "live"; # source | preview | live-preview

          # ────────────────────────────────────────────────────────────────────
          # Enables the hybrid source+preview editor engine; required for
          # defaultViewMode = "live".
          # ────────────────────────────────────────────────────────────────────
          "livePreview" = true;

          # ────────────────────────────────────────────────────────────────────
          # Indentation width — aligns with your repo and devenv tab conventions
          # ────────────────────────────────────────────────────────────────────
          "tabSize" = 2;

          # ────────────────────────────────────────────────────────────────────
          # Uses spaces rather than hard tab characters — consistent with
          # tabSize above.
          # ────────────────────────────────────────────────────────────────────
          "useTab" = false;

          # ────────────────────────────────────────────────────────────────────
          # Collapses indented list items — useful in long structured notes;
          # toggle per note as needed.
          # ────────────────────────────────────────────────────────────────────
          "foldIndent" = true;

          # ────────────────────────────────────────────────────────────────────
          # Collapses headings on open — reduces visual noise in long docs.
          # ────────────────────────────────────────────────────────────────────
          "foldHeading" = false;

          # ────────────────────────────────────────────────────────────────────
          # Hides YAML frontmatter block in reading mode — cleaner output for
          # prose-heavy notes.
          # ────────────────────────────────────────────────────────────────────
          "showFrontmatter" = false;

          # ────────────────────────────────────────────────────────────────────
          # Single newline renders as a line break (GFM-compatible) — keeps repo
          # docs portable across renderers.
          # ────────────────────────────────────────────────────────────────────
          "strictLineBreaks" = false;

          # ────────────────────────────────────────────────────────────────────
          # Enables spell checking — useful for journal and prose entries across
          # all vault concerns.
          # ────────────────────────────────────────────────────────────────────
          "spellcheck" = true;

          # ────────────────────────────────────────────────────────────────────
          # Spell check language set — extend if your vault spans multiple
          # written languages.
          # ────────────────────────────────────────────────────────────────────
          "spellcheckLanguages" = [ "en" ];

          # ────────────────────────────────────────────────────────────────────
          # Auto-indents continuation of list items on Enter — prevents manual
          # re-indenting in nested lists.
          # ────────────────────────────────────────────────────────────────────
          "smartIndentList" = true;

          # ────────────────────────────────────────────────────────────────────
          # Converts pasted HTML to Markdown on paste — reduces cleanup when
          # pulling content from browsers.
          # ────────────────────────────────────────────────────────────────────
          "autoConvertHtml" = true;

          # ────────────────────────────────────────────────────────────────────
          # Vim keybindings — disabled; toggle if modal editing ever becomes
          # preferable.
          # ────────────────────────────────────────────────────────────────────
          "vimMode" = false;

          # ────────────────────────────────────────────────────────────────────
          # Canvas: snap cards to grid by default — cleaner spatial layout,
          # especially for research boards where structure matters.
          # Toggle off per canvas at runtime.
          # ────────────────────────────────────────────────────────────────────
          "canvasSnap" = true;

          # ────────────────────────────────────────────────────────────────────
          # ── Links & navigation:
          # ────────────────────────────────────────────────────────────────────

          # ────────────────────────────────────────────────────────────────────
          # Writes standard Markdown links instead of [[wikilinks]] — critical
          # for portability outside Obsidian.
          # ────────────────────────────────────────────────────────────────────
          "useMarkdownLinks" = true;

          # ────────────────────────────────────────────────────────────────────
          # Relative link paths — keeps links valid in any renderer
          # (GitHub, mdBook, VSCode preview).
          # ────────────────────────────────────────────────────────────────────
          "newLinkFormat" = "relative";

          # ────────────────────────────────────────────────────────────────────
          # Auto-updates links when a file is renamed — prevents silent broken
          # references across the vault.
          # ────────────────────────────────────────────────────────────────────
          "alwaysUpdateLinks" = true;

          # ────────────────────────────────────────────────────────────────────
          # Opens new tabs adjacent to the active one — preserves spatial
          # context while navigating.
          # ────────────────────────────────────────────────────────────────────
          "openNextToActiveLeaf" = true;

          # ────────────────────────────────────────────────────────────────────
          # New tab steals focus on open — direct navigation flow without manual
          # click-to-focus.
          # ────────────────────────────────────────────────────────────────────
          "focusNewTab" = true;

          # ────────────────────────────────────────────────────────────────────
          # Allows Obsidian to traverse symlinks into directories outside the
          # vault root.
          # ────────────────────────────────────────────────────────────────────
          "followSymlinks" = true;

          # ────────────────────────────────────────────────────────────────────
          # ── File watcher exclusions:
          # ────────────────────────────────────────────────────────────────────
          # Applied during vault traversal at startup — prevents Obsidian from
          # placing inotify watches on directories that either contain
          # permission-restricted files (e.g. .git/objects/pack at 444) or would
          # generate excessive noise.
          #
          # Matches against path *components* (substring match on each directory
          # name). A filter of ".git" blocks any directory named exactly ".git"
          # at any depth.
          #
          # ────────────────────────────────────────────────────────────────────
          # Sources:
          # ────────────────────────────────────────────────────────────────────
          #   - ignore-by-default (nodemon/AVA canonical list)
          #   - standard .gitignore templates per language ecosystem
          #   - NixOS/devenv specific artifacts
          # ────────────────────────────────────────────────────────────────────
          "userIgnoreFilters" = [
            # ──────────────────────────────────────────────────────────────────
            # ── Version control:
            # ──────────────────────────────────────────────────────────────────
            # Git internals — pack objects are 444 read-only; EACCES root cause
            # ──────────────────────────────────────────────────────────────────
            ".git"

            # ──────────────────────────────────────────────────────────────────
            # ── Node / JavaScript / TypeScript:
            # ──────────────────────────────────────────────────────────────────
            ".yarn" # Yarn PnP cache and install state
            "bower_components" # Legacy Bower packages (unlikely but defensive)
            ".nyc_output" # nyc/Istanbul coverage raw data
            ".sass-cache" # node-sass compilation cache
            "dist" # Compiled/bundled output (TS, Vite, webpack, etc.)
            "build" # Generic build output dir
            ".next" # Next.js build cache and output
            ".nuxt" # Nuxt build cache
            ".svelte-kit" # SvelteKit build output
            ".turbo" # Turborepo cache
            ".parcel-cache" # Parcel bundler cache
            ".cache" # Generic cache dir (Babel, Gatsby, etc.)
            "coverage" # Jest/Vitest/Istanbul HTML coverage reports

            # ──────────────────────────────────────────────────────────────────
            # npm/yarn/pnpm deps — can contain thousands of .md files
            # ──────────────────────────────────────────────────────────────────
            "node_modules"

            # ──────────────────────────────────────────────────────────────────
            # ── PHP / Composer:
            # ──────────────────────────────────────────────────────────────────
            "vendor" # Composer packages — can be enormous

            # ──────────────────────────────────────────────────────────────────
            # ── Python:
            # ──────────────────────────────────────────────────────────────────
            "__pycache__" # Compiled bytecode (.pyc files)
            ".venv" # Python virtualenv (common convention)
            "venv" # Python virtualenv (alternate convention)
            ".pytest_cache" # pytest run cache
            ".mypy_cache" # mypy type-checker cache
            ".ruff_cache" # ruff linter cache

            # ──────────────────────────────────────────────────────────────────
            # ── Rust:
            # ──────────────────────────────────────────────────────────────────
            "target" # Cargo build artifacts — can be gigabytes with binaries

            # ──────────────────────────────────────────────────────────────────
            # ── Go:
            # ──────────────────────────────────────────────────────────────────
            # Go outputs to named binaries; no standard ignored dir beyond build/

            # ──────────────────────────────────────────────────────────────────
            # ── Java / JVM:
            # ──────────────────────────────────────────────────────────────────
            ".gradle" # Gradle build cache and wrapper
            ".m2" # Maven local repository cache

            # ──────────────────────────────────────────────────────────────────
            # ── Nix / NixOS:
            # ──────────────────────────────────────────────────────────────────

            # ──────────────────────────────────────────────────────────────────
            # nix build symlink output — points into /nix/store (read-only)
            # ──────────────────────────────────────────────────────────────────
            "result"

            # ──────────────────────────────────────────────────────────────────
            # devenv state dir — contains symlinks into Nix store + DB files
            # ──────────────────────────────────────────────────────────────────
            ".devenv"

            # ──────────────────────────────────────────────────────────────────
            # direnv cache — nix-direnv writes shell env here
            # ──────────────────────────────────────────────────────────────────
            ".direnv"

            # ──────────────────────────────────────────────────────────────────
            # ── Docker / Containers:
            # ──────────────────────────────────────────────────────────────────
            ".docker" # Docker context and config fragments

            # ──────────────────────────────────────────────────────────────────
            # ── IDEs and editors:
            # ──────────────────────────────────────────────────────────────────
            ".idea" # JetBrains IDE project files

            # ──────────────────────────────────────────────────────────────────
            # VS Code workspace settings (unlikely in vault but defensive)
            # ──────────────────────────────────────────────────────────────────
            ".vscode"

            # ──────────────────────────────────────────────────────────────────
            # ── OS and system:
            # ──────────────────────────────────────────────────────────────────
            ".DS_Store" # macOS metadata (irrelevant on NixOS; harmless to list)
            "Thumbs.db" # Windows thumbnail cache

            # ──────────────────────────────────────────────────────────────────
            # ── Logs:
            # ──────────────────────────────────────────────────────────────────
            ".log" # Log output directories named .log (tsserver, etc.)
          ];

          # ────────────────────────────────────────────────────────────────────
          # ── Files & attachments:
          # ────────────────────────────────────────────────────────────────────

          # ────────────────────────────────────────────────────────────────────
          # Dropped/pasted attachments land in ./assets relative to the current
          # note — keeps repos clean.
          # ────────────────────────────────────────────────────────────────────
          "attachmentFolderPath" = "./assets";

          # ────────────────────────────────────────────────────────────────────
          # New notes are created in the same folder as the currently active
          # note — contextually appropriate.
          # ────────────────────────────────────────────────────────────────────
          "newFileLocation" = "current";

          # ────────────────────────────────────────────────────────────────────
          # ── Safety:
          # ────────────────────────────────────────────────────────────────────

          # ────────────────────────────────────────────────────────────────────
          # Confirms before deleting — essential guard when editing files that
          # are symlinked into live repos.
          # ────────────────────────────────────────────────────────────────────
          "promptDelete" = true;

          # ────────────────────────────────────────────────────────────────────
          # Sends deleted files to the system trash — recoverable and keeps the
          # vault directory clean.
          # ────────────────────────────────────────────────────────────────────
          "trashOption" = "system";
        };
      };
    };
  };
}
