# ──────────────────────────────────────────────────────────────────────────────
# src/pkgs/_temp/qbittorrent.nix
# ──────────────────────────────────────────────────────────────────────────────

{ 
  lib,
  pkgs,
  config,
  ...
}:
let
  #parent = config.cypher-os.pkgs.networking;
  #cfg = parent.qbittorrent;
  
  vpnInterface = "proton_ca2";

  savePath = "${config.home.homeDirectory}/torrents";
    #if cfg.savePath != null
    #then cfg.savePath
    #else "${config.home.homeDirectory}/torrents";

  # ────────────────────────────────────────────────────────────────────────────
  # Seed config. qBittorrent rewrites its own conf at runtime, so a
  # read-only /nix/store symlink (xdg.configFile) would break it.
  # Same limitation as the Logseq custom.css case: seed once via activation.
  # ────────────────────────────────────────────────────────────────────────────
  seedConf = pkgs.writeText "qBittorrent.seed.conf" ''
    [LegalNotice]
    Accepted=true

    [BitTorrent]
    Session\DefaultSavePath=${savePath}
    Session\Interface=${vpnInterface}
    Session\InterfaceName=${vpnInterface}
    Session\AnonymousModeEnabled=true
    Session\DHTEnabled=true
    Session\PeXEnabled=true
    Session\LSDEnabled=false
    Session\Encryption=0
    Session\GlobalMaxRatio=2

    [Preferences]
    General\Locale=en
    Downloads\SavePath=${savePath}
  '';
in
{
  #options.cypher-os.pkgs.networking.qbittorrent = {
  #  enable = lib.mkEnableOption "qBittorrent BitTorrent client";
  #
  #  vpnInterface = lib.mkOption {
  #    type = lib.types.str;
  #    #default = "wg0-mullvad";
  #    description = ''
  #      Network interface qBittorrent binds to. All torrent traffic goes
  #      through this interface only; if it disappears (VPN down), the
  #      client has no route and stops, which acts as a kill switch.
  #      Must match the kernel interface name of the active tunnel
  #      (`ip -br link` while connected). No default on purpose.
  #    '';
  #  };
  #
  #  savePath = lib.mkOption {
  #    type = lib.types.nullOr lib.types.str;
  #    default = null;
  #    description = ''
  #      Absolute download directory. Null resolves to ~/Downloads/torrents.
  #    '';
  #  };
  #};
  
  config = { # lib.mkIf (parent.enable && cfg.enable) {
    # ──────────────────────────────────────────────────────────────────────────
    # GUI client. Use pkgs.qbittorrent-nox instead for a headless/ web-UI-only
    # setup.
    # ──────────────────────────────────────────────────────────────────────────
    home.packages = [ pkgs.qbittorrent ];

    home.activation.qbittorrentSeedConfig =
      lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        conf="${config.xdg.configHome}/qBittorrent/qBittorrent.conf"
        run mkdir -p "${savePath}"
        if [ ! -e "$conf" ]; then
          run mkdir -p "$(dirname "$conf")"
          run install -m 0644 ${seedConf} "$conf"
        fi
      '';
  }; 
}
