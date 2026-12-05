# ──────────────────────────────────────────────────────────────────────────────
# src/pkgs/_temp/syncthing_system.nix
# ──────────────────────────────────────────────────────────────────────────────
# Syncthing at system level: firewall only. The Home Manager module
# (syncthing_hm.nix) runs the service but cannot open ports. Staging file:
# not yet wired into the cypher-os option namespace.
#
# Verified against: the port numbers in the upstream Syncthing docs and the
# NixOS firewall options, as of 2026-12-05.
#
# Tags used below:
#   [ACTIVE]        declared and in effect
#   [HARDEN LATER]  commented out; enable as experience and need demand
#   [N/A FOR NOW]   commented out; no use case yet
#
# Non-NixOS lenses: open the same ports with that distribution's firewall
# (ufw, firewalld or nftables); this file does not apply there.
# ──────────────────────────────────────────────────────────────────────────────
{
  ...
}:

{
  # ────────────────────────────────────────────────────────────────────────────
  # SYNC AND DISCOVERY PORTS
  # ────────────────────────────────────────────────────────────────────────────
  #   TCP 22000  sync connections
  #   UDP 22000  sync connections over QUIC
  #   UDP 21027  local discovery (LAN broadcast/multicast announcements)
  #
  # Opened on every interface for the initial setup. Peers must still present
  # a certificate matching a device ID in the local config, so an open port
  # does not grant access, but it does make the host visible as a Syncthing
  # endpoint on any network it joins.
  # [ACTIVE]
  # ────────────────────────────────────────────────────────────────────────────
  networking.firewall.allowedTCPPorts = [ 22000 ];
  networking.firewall.allowedUDPPorts = [
    22000
    21027
  ];

  # ────────────────────────────────────────────────────────────────────────────
  # LAN-SCOPED VARIANT  [HARDEN LATER]
  # ────────────────────────────────────────────────────────────────────────────
  # Opens the same ports only on the trusted LAN interface. Replace the two
  # global lines in section 1 with this block; the interface name is a
  # placeholder (see `ip link`).
  # ────────────────────────────────────────────────────────────────────────────
  #networking.firewall.interfaces."<lan_interface>" = {
  #  allowedTCPPorts = [ 22000 ];
  #  allowedUDPPorts = [ 22000 21027 ];
  #};

  # ────────────────────────────────────────────────────────────────────────────
  # MINIMAL VARIANT  [HARDEN LATER, untested reasoning]
  # ────────────────────────────────────────────────────────────────────────────
  # Either peer can dial the other. If the laptop always dials the phone,
  # inbound TCP/UDP 22000 on the laptop is not strictly required, but UDP
  # 21027 is still needed to receive the phone's local announcements. Confirm
  # by testing before relying on it.
  # ────────────────────────────────────────────────────────────────────────────
  #networking.firewall.allowedUDPPorts = [ 21027 ];

  # ────────────────────────────────────────────────────────────────────────────
  # WEB GUI PORT  [N/A FOR NOW]
  # ────────────────────────────────────────────────────────────────────────────
  # TCP 8384 stays closed. The GUI binds to loopback (syncthing_hm.nix,
  # section 4), so remote access would need both a different bind address and
  # an open port; neither is wanted.
  # ────────────────────────────────────────────────────────────────────────────
  #networking.firewall.allowedTCPPorts = [ 8384 ];
}
