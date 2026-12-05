# ──────────────────────────────────────────────────────────────────────────────
# src/pkgs/_temp/syncthing_hm.nix
# ──────────────────────────────────────────────────────────────────────────────
# Verified against: Home Manager `master` (module source read 2026-12-05,
# revision not pinned) and the upstream Syncthing docs of the same date. If
# needed, re-verify option names against pinned Home Manager revision.
#
# Policy: loose start with every option present. Tags used below:
#   - [ACTIVE]        declared and in effect
#   - [HARDEN LATER]  commented out; enable as experience and need demand
#   - [EXCLUDED]      commented out by design; would-be code kept as reference
#   - [N/A FOR NOW]   commented out; no use case yet
#
# Declarative boundary: behaviour is declared here. Identity (key pair),
# devices and folder sharing are runtime state, managed in the GUI.
# ──────────────────────────────────────────────────────────────────────────────
{
  #config,
  ...
}:

{
  # ────────────────────────────────────────────────────────────────────────────
  # SERVICE
  # ────────────────────────────────────────────────────────────────────────────
  # Home Manager runs the daemon as the `syncthing` systemd user service and a
  # oneshot, `syncthing-init`, that pushes the declarative settings through the
  # REST API. State (keys, config.xml, index database) lives in
  # ~/.local/state/syncthing. The module passes --no-upgrade, so updates arrive
  # only through nixpkgs.
  # [ACTIVE]
  # ────────────────────────────────────────────────────────────────────────────
  services.syncthing.enable = true;

  # ────────────────────────────────────────────────────────────────────────────
  # Pin a different Syncthing build (add `pkgs` to the module
  # arguments first). Very old peers, such as an outdated Android client,
  # may lack protocol features.
  # [N/A FOR NOW]
  # ────────────────────────────────────────────────────────────────────────────
  #services.syncthing.package = pkgs.syncthing;

  # ────────────────────────────────────────────────────────────────────────────
  # OVERRIDE POLICY
  # ────────────────────────────────────────────────────────────────────────────
  # With override enabled, every init run deletes the devices/folders that are
  # not declared in this file, so GUI-made pairings disappear. With it
  # disabled, the GUI owns devices and folders and this file never touches
  # them.
  #
  # The module POSTs each declared device/folder, and the REST API replaces an
  # existing object on POST. Declaring a folder therefore also enforces its
  # `devices` list and wipes sharing made in the GUI. This is why devices and
  # folders are excluded in section 7 instead of being half-declared.
  # [ACTIVE] Devices are runtime state (pairing, device churn).
  # ────────────────────────────────────────────────────────────────────────────
  services.syncthing.overrideDevices = false;

  # ────────────────────────────────────────────────────────────────────────────
  # [ACTIVE] Folders are runtime state (they carry the device sharing).
  # ────────────────────────────────────────────────────────────────────────────
  services.syncthing.overrideFolders = false;

  # ────────────────────────────────────────────────────────────────────────────
  # [HARDEN LATER] Set both to true once devices and folders are declared
  # below (DEVICE AND FOLDERS)
  # ────────────────────────────────────────────────────────────────────────────

  # ────────────────────────────────────────────────────────────────────────────
  # IDENTITY (KEY PAIR)  [EXCLUDED]
  # ────────────────────────────────────────────────────────────────────────────
  # key.pem (private) and cert.pem (public) define the Device ID. Syncthing
  # generates them on first start in ~/.local/state/syncthing. The private
  # key never enters the repository. Custody is Proton Pass (one secure note
  # per device); to keep an identity across a wipe, restore both files into
  # the state directory before the first start.
  #
  # Would-be code for a declarative identity with sops-nix. The module copies
  # the files into the state directory at service start (mode 0400), so the
  # decrypted key still ends up on disk.
  # ────────────────────────────────────────────────────────────────────────────
  #services.syncthing.key = config.sops.secrets."syncthing/key".path;
  #services.syncthing.cert = config.sops.secrets."syncthing/cert".path;

  # ────────────────────────────────────────────────────────────────────────────
  # The sops-nix Home Manager module decrypts through the `sops-nix` user
  # service; Syncthing has to start after it.
  # ────────────────────────────────────────────────────────────────────────────
  #systemd.user.services.syncthing.Unit.After = [ "sops-nix.service" ];

  # ────────────────────────────────────────────────────────────────────────────
  # WEB GUI
  # ────────────────────────────────────────────────────────────────────────────
  # The GUI listens on loopback by default. Without credentials, any local
  # account or process that can reach the port gets read/write access to
  # everything the service user can read and write.
  # [ACTIVE] Explicit loopback bind. A Unix socket path (leading "/") is
  # also accepted.
  # ────────────────────────────────────────────────────────────────────────────
  services.syncthing.guiAddress = "127.0.0.1:8384";

  # ────────────────────────────────────────────────────────────────────────────
  # [HARDEN LATER] First hardening step. The file holds the password or a
  # bcrypt hash. It must exist before the init service runs; a missing file
  # makes the init service fail before any setting is applied. Keep it out
  # of the repository and the Nix store (mode 0600).
  # ────────────────────────────────────────────────────────────────────────────
  #services.syncthing.guiCredentials = {
  #  username = config.home.username;
  #  passwordFile = "${config.xdg.configHome}/syncthing_gui_password";
  #};

  # ────────────────────────────────────────────────────────────────────────────
  # PROCESS-LEVEL OPTIONS
  # ────────────────────────────────────────────────────────────────────────────

  # ────────────────────────────────────────────────────────────────────────────
  # [N/A FOR NOW] Route all outbound Syncthing traffic through a SOCKS5 proxy.
  # ────────────────────────────────────────────────────────────────────────────
  #services.syncthing.allProxy = "socks5://127.0.0.1:1080";

  # ────────────────────────────────────────────────────────────────────────────
  # [N/A FOR NOW] Extra CLI flags for `syncthing serve`. The module already
  # passes --no-browser --no-restart --no-upgrade.
  # ────────────────────────────────────────────────────────────────────────────
  #services.syncthing.extraOptions = [ "--reset-deltas" ];

  # ────────────────────────────────────────────────────────────────────────────
  # [N/A FOR NOW] Tray indicator. GNOME needs an AppIndicator extension;
  # the browser GUI covers everything.
  # ────────────────────────────────────────────────────────────────────────────
  #services.syncthing.tray.enable = true;
  #services.syncthing.tray.command = "syncthingtray --wait";

  # ────────────────────────────────────────────────────────────────────────────
  # GLOBAL OPTIONS  (settings.options)
  # ────────────────────────────────────────────────────────────────────────────
  # Stance: LAN-only. Global discovery, relays and NAT traversal off; local
  # discovery on; telemetry off.
  #
  # The init service sends this set with PUT, which replaces the whole options
  # object, and the API applies no defaults to a partial object. Every option
  # of interest is therefore declared explicitly, with unchanged defaults
  # restated. Keys follow the REST JSON schema, not the XML (for example
  # `listenAddresses`). After the first apply, compare the result with
  # GUI > Actions > Advanced > Options; a rejected value makes the whole PUT
  # fail silently.
  # ────────────────────────────────────────────────────────────────────────────
  services.syncthing.settings.options = {
    # ──────────────────────────────────────────────────────────────────────────
    # CONNECTIVITY AND DISCOVERY
    # ──────────────────────────────────────────────────────────────────────────

    # ──────────────────────────────────────────────────────────────────────────
    # Listen on all interfaces, default port 22000 (TCP and QUIC).
    # ──────────────────────────────────────────────────────────────────────────
    listenAddresses = [ "default" ];

    # ──────────────────────────────────────────────────────────────────────────
    # [ACTIVE] Global discovery off: no announcements of device ID and
    # external IP to the public discovery servers, and no lookups. Cost:
    # peers outside the LAN need a fixed `addresses` entry or a VPN.
    # ──────────────────────────────────────────────────────────────────────────
    globalAnnounceEnabled = false;
    globalAnnounceServers = [ "default" ]; # unused while disabled

    # ──────────────────────────────────────────────────────────────────────────
    # [ACTIVE] Local discovery on: a broadcast/multicast every 30 s carrying
    # device ID and port. Visible to anyone on the same LAN, which matters
    # on public Wi-Fi.
    # ──────────────────────────────────────────────────────────────────────────
    localAnnounceEnabled = true;
    localAnnouncePort = 21027;
    localAnnounceMCAddr = "[ff12::8384]:21027";

    # ──────────────────────────────────────────────────────────────────────────
    # [ACTIVE] Relays off: a relay learns both device IDs of a relayed
    # connection. Cost: no fallback when a direct connection is blocked.
    # ──────────────────────────────────────────────────────────────────────────
    relaysEnabled = false;
    relayReconnectIntervalM = 10;

    # ──────────────────────────────────────────────────────────────────────────
    # [ACTIVE] UPnP/NAT-PMP port mapping off: nothing asks the router to
    # open ports.
    # ──────────────────────────────────────────────────────────────────────────
    natEnabled = false;
    natLeaseMinutes = 60;
    natRenewalMinutes = 30;
    natTimeoutSeconds = 10;

    # ──────────────────────────────────────────────────────────────────────────
    # STUN (external address detection). [UNVERIFIED] Believed to be inert
    # while natEnabled is false; defaults restated.
    # ──────────────────────────────────────────────────────────────────────────
    stunServers = [ "default" ];
    stunKeepaliveStartS = 180;
    stunKeepaliveMinS = 20;

    reconnectionIntervalS = 60;

    # ──────────────────────────────────────────────────────────────────────────
    # TELEMETRY AND UPDATES
    # ──────────────────────────────────────────────────────────────────────────

    # ──────────────────────────────────────────────────────────────────────────
    # [ACTIVE] Usage reporting: -1 means declined.
    # ──────────────────────────────────────────────────────────────────────────
    urAccepted = -1;

    # ──────────────────────────────────────────────────────────────────────────
    # [ACTIVE] Crash reporting off.
    # ──────────────────────────────────────────────────────────────────────────
    crashReportingEnabled = false;

    # ──────────────────────────────────────────────────────────────────────────
    # [ACTIVE] Inert here (the module passes --no-upgrade); restated so the
    # PUT does not zero them.
    # ──────────────────────────────────────────────────────────────────────────
    autoUpgradeIntervalH = 12;
    upgradeToPreReleases = false;

    # ──────────────────────────────────────────────────────────────────────────
    # BEHAVIOR
    # ──────────────────────────────────────────────────────────────────────────

    # ──────────────────────────────────────────────────────────────────────────
    # [ACTIVE] Never open a browser from the daemon.
    # ──────────────────────────────────────────────────────────────────────────
    startBrowser = false;

    # ──────────────────────────────────────────────────────────────────────────
    # [HARDEN LATER] Bandwidth caps in KiB/s; 0 means unlimited.
    # ──────────────────────────────────────────────────────────────────────────
    maxSendKbps = 0;
    maxRecvKbps = 0;
    limitBandwidthInLan = false;

    # ──────────────────────────────────────────────────────────────────────────
    # 0 lets Syncthing choose how many folders scan or sync concurrently.
    # ──────────────────────────────────────────────────────────────────────────
    maxFolderConcurrency = 0;

    # ──────────────────────────────────────────────────────────────────────────
    # 0 means no limit on peer connections.
    # ──────────────────────────────────────────────────────────────────────────
    connectionLimitEnough = 0;
    connectionLimitMax = 0;

    # ──────────────────────────────────────────────────────────────────────────
    # Pause folders when free space on the home volume drops below 1 %.
    # ──────────────────────────────────────────────────────────────────────────
    minHomeDiskFree = {
      unit = "%";
      value = 1;
    };

    # ──────────────────────────────────────────────────────────────────────────
    # Keep interrupted temporary files for 24 h before cleanup.
    # ──────────────────────────────────────────────────────────────────────────
    keepTemporariesH = 24;

    # ──────────────────────────────────────────────────────────────────────────
    # Default parent path suggested for new folders in the GUI.
    # ──────────────────────────────────────────────────────────────────────────
    defaultFolderPath = "~";

    # ──────────────────────────────────────────────────────────────────────────
    # Reject legacy TLS versions.
    # ──────────────────────────────────────────────────────────────────────────
    insecureAllowOldTLSVersions = false;
  };

  # ────────────────────────────────────────────────────────────────────────────
  # DEVICES AND FOLDERS  (settings.devices, settings.folders)  [EXCLUDED]
  #
  # Excluded by the declarative boundary:
  #  - device IDs must not be published in a public repository, and they
  #    change whenever a device is replaced, reflashed or has its key
  #    regenerated; that should not require a rebuild;
  #
  #  - a folder's `devices` entries resolve from `settings.devices` at
  #    evaluation time, and a declared folder replaces the runtime object on
  #    every init run, discarding sharing done in the GUI.
  #
  # Runtime workflow: pair and share in the GUI (see the workflow document).
  # The would-be code below is the reference for a declarative mode; set both
  # overrides in section 2 to true at that point.
  # ────────────────────────────────────────────────────────────────────────────
  # services.syncthing.settings.devices = {
  #   phone = {
  #     id = "PHONE_DEVICE_ID";
  #
  #     # ──────────────────────────────────────────────────────────────────────
  #     # Display name; defaults to the attribute name.
  #     # ──────────────────────────────────────────────────────────────────────
  #     name = "phone";
  #
  #     # ──────────────────────────────────────────────────────────────────────
  #     # Fixed addresses. Required for off-LAN peers while global
  #     # discovery is off; "dynamic" means "use discovery".
  #     # ──────────────────────────────────────────────────────────────────────
  #     addresses = [ "dynamic" ];
  #
  #     # ──────────────────────────────────────────────────────────────────────
  #     # Auto-create folders this peer advertises, at the default path. A
  #     # compromised peer could then add folders on this disk.
  #     # ──────────────────────────────────────────────────────────────────────
  #     autoAcceptFolders = false;
  #
  #     # ──────────────────────────────────────────────────────────────────────
  #     # Let this peer introduce further devices (transitive trust).
  #     # ──────────────────────────────────────────────────────────────────────
  #     introducer = false;
  #
  #     # ──────────────────────────────────────────────────────────────────────
  #     # Folders shared with an untrusted peer must be encrypted.
  #     # ──────────────────────────────────────────────────────────────────────
  #     untrusted = false;
  #
  #     # ──────────────────────────────────────────────────────────────────────
  #     # "metadata" (default), "always" or "never".
  #     # ──────────────────────────────────────────────────────────────────────
  #     compression = "metadata";
  #   };
  # };

  # services.syncthing.settings.folders = {
  #   phone_backup = {
  #     # ──────────────────────────────────────────────────────────────────────
  #     # Whether this machine shares the folder at all.
  #     # ──────────────────────────────────────────────────────────────────────
  #     enable = true;
  #
  #     # ──────────────────────────────────────────────────────────────────────
  #     # The ID must match on every peer; both default to the attribute
  #     # name.
  #     # ──────────────────────────────────────────────────────────────────────
  #     id = "phone_backup";
  #     label = "Phone backup";
  #
  #     # ──────────────────────────────────────────────────────────────────────
  #     # Placeholder. Must start with "/" or "~/".
  #     # ──────────────────────────────────────────────────────────────────────
  #     path = "~/phone_backup";
  #
  #     # ──────────────────────────────────────────────────────────────────────
  #     # sendreceive | sendonly | receiveonly | receiveencrypted.
  #     # Receive-only: the phone is the source of truth and local edits
  #     # never propagate back. The phone side uses sendonly.
  #     # ──────────────────────────────────────────────────────────────────────
  #     type = "receiveonly";
  #
  #     # ──────────────────────────────────────────────────────────────────────
  #     # Names from settings.devices. For an untrusted peer use
  #     # { name = "vps"; encryptionPasswordFile = "/path/to/file"; }.
  #     # ──────────────────────────────────────────────────────────────────────
  #     devices = [ "phone" ];
  #
  #     # ──────────────────────────────────────────────────────────────────────
  #     # Deletions on the phone propagate here. The trashcan keeps removed
  #     # files in .stversions. Retention is a placeholder. Alternatives:
  #     # simple, staggered, external.
  #     # ──────────────────────────────────────────────────────────────────────
  #     versioning = {
  #       type = "trashcan";
  #       params.cleanoutDays = "90";
  #     };
  #
  #     # ──────────────────────────────────────────────────────────────────────
  #     # Android storage carries no Unix permissions.
  #     # ──────────────────────────────────────────────────────────────────────
  #     ignorePerms = true;
  #
  #     # ──────────────────────────────────────────────────────────────────────
  #     # Example patterns. When defined, they replace patterns set in the
  #     # GUI.
  #     # ──────────────────────────────────────────────────────────────────────
  #     ignorePatterns = [ ".trashed-*" ".thumbnails" ];
  #
  #     # ──────────────────────────────────────────────────────────────────────
  #     # Filesystem watcher and periodic rescan (seconds).
  #     # ──────────────────────────────────────────────────────────────────────
  #     fsWatcherEnabled = true;
  #     rescanIntervalS = 3600;
  #
  #     # ──────────────────────────────────────────────────────────────────────
  #     # Needs CAP_CHOWN, which the module's sandbox does not grant;
  #     # inert at user level.
  #     # ──────────────────────────────────────────────────────────────────────
  #     copyOwnershipFromParent = false;
  #   };
  # };

  # ────────────────────────────────────────────────────────────────────────────
  # settings.gui  [HARDEN LATER, blocked]
  # ────────────────────────────────────────────────────────────────────────────
  # Reason: the init service PUTs this set, replacing the whole gui object. A
  # partial set can drop fields the service depends on (it reads the API key
  # back from config.xml for later calls) and the credentials. Use
  # `guiAddress` and `guiCredentials` (section 4), which are applied with
  # PATCH. A complete object is only safe after comparing against
  # GET /rest/config/gui on the running instance.
  # ────────────────────────────────────────────────────────────────────────────
  #services.syncthing.settings.gui = {
  #  theme = "default"; # default | light | dark | black
  #  useTLS = false;
  #  insecureAdminAccess = false;
  #  # ─────────────────────────────────────────────────────────────────────────
  #  # ...plus every other field returned by GET /rest/config/gui.
  #  # ─────────────────────────────────────────────────────────────────────────
  #};

  # ────────────────────────────────────────────────────────────────────────────
  # settings.defaults  [HARDEN LATER, blocked]
  # ────────────────────────────────────────────────────────────────────────────
  # Templates applied to folders and devices created later in the GUI. The
  # module PUTs the whole `defaults` key to /rest/config/defaults, while the
  # REST documentation lists only /defaults/folder, /defaults/device and
  # /defaults/ignores. Whether the combined route exists is unverified, and a
  # failed PUT would be silent. Until tested, set these once in the GUI
  # (Actions > Settings; the menu label may vary by version), where they
  # persist in config.xml.
  # ────────────────────────────────────────────────────────────────────────────
  #services.syncthing.settings.defaults = {
  #  folder = {
  #    type = "sendreceive";
  #    fsWatcherEnabled = true;
  #    rescanIntervalS = 3600;
  #    ignorePerms = false;
  #    versioning = {
  #      type = "trashcan";
  #      params.cleanoutDays = "90";
  #    };
  #  };
  #  device = {
  #    autoAcceptFolders = false;
  #    introducer = false;
  #    compression = "metadata";
  #  };
  #  ignores.lines = [ ".trashed-*" ];
  #};

  # ────────────────────────────────────────────────────────────────────────────
  # settings.ldap  [N/A FOR NOW]
  # ────────────────────────────────────────────────────────────────────────────
  # LDAP authentication for the GUI. No use case on a single-user machine.
  # ────────────────────────────────────────────────────────────────────────────
  # services.syncthing.settings.ldap = { };
  # ────────────────────────────────────────────────────────────────────────────
}
