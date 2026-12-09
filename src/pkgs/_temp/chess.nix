# ──────────────────────────────────────────────────────────────────────────────
# src/pkgs/_temp/chess.nix
# ──────────────────────────────────────────────────────────────────────────────

{
  lib,
  pkgs,
  config,
  ...
}:
# ──────────────────────────────────────────────────────────────────────────────
#let
#  cfg = config.cypher-os.pkgs.gaming.chess;
#in
# ──────────────────────────────────────────────────────────────────────────────
{
  # ────────────────────────────────────────────────────────────────────────────
  #options.cypher-os.pkgs.gaming.chess = {
  #  enable = lib.mkEnableOption ''
  #    offline desktop chess (Stockfish engine + GUI (En Croissant, Gnome Chess, PyChess))
  #  '';
  #}
  # ────────────────────────────────────────────────────────────────────────────

  config = {
    home.packages = with pkgs; [
      # ────────────────────────────────────────────────────────────────────────
      # UCI engine; registered manually in the GUI as a local engine
      # ────────────────────────────────────────────────────────────────────────
      stockfish
      
      # ────────────────────────────────────────────────────────────────────────
      # GUI Applications:
      # ────────────────────────────────────────────────────────────────────────
      en-croissant
      gnome-chess

      # ────────────────────────────────────────────────────────────────────────
      # DATABASES:
      # ────────────────────────────────────────────────────────────────────────
      scid-vs-pc
 
      # ────────────────────────────────────────────────────────────────────────
      # NOTE: pychess broken as of writting this (2026_11_16_0254):
      # (see nixpkgs#442080)
      # ────────────────────────────────────────────────────────────────────────
      #pychess
     
      # ────────────────────────────────────────────────────────────────────────
      # alternative fork of en-croissant; swap in rather than add alongside
      # ────────────────────────────────────────────────────────────────────────
      #pawn-appetit
    ];
    
    # ──────────────────────────────────────────────────────────────────────────
    # OPTIONAL: WebKitGTK blank-window workaround (seen on some NVIDIA setups).
    # Enable only if the window renders blank.
    # ──────────────────────────────────────────────────────────────────────────
    # home.packages = [
    #   (pkgs.symlinkJoin {
    #     name = "en-croissant-wrapped";
    #     paths = [ pkgs.en-croissant ];
    #     nativeBuildInputs = [ pkgs.makeWrapper ];
    #     postBuild = ''
    #       wrapProgram $out/bin/en-croissant --set WEBKIT_DISABLE_DMABUF_RENDERER 1
    #     '';
    #   })
    # ];
  };
}
