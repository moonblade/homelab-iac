{ config, pkgs, modulesPath, lib, ... }:

let
  vars = import ./variables.nix;
in
{
  imports = [
    (modulesPath + "/profiles/qemu-guest.nix")
  ];

  config = {
    # Hostname
    networking.hostName = "luna";

    # Disable IPv6 — outbound IPv6 is broken on this network (Telegram, etc. unreachable via IPv6)
    networking.enableIPv6 = false;

    # Enable QEMU Guest for Proxmox
    services.qemuGuest.enable = lib.mkDefault true;

    # Use the boot drive for grub
    boot.loader.grub.enable = lib.mkDefault true;
    boot.loader.grub.devices = [ "nodev" ];
    boot.growPartition = lib.mkDefault true;

    # Don't ask for passwords for wheel group
    security.sudo.wheelNeedsPassword = false;
    programs.ssh.startAgent = true;

    # Default filesystem
    fileSystems."/" = lib.mkDefault {
      device = "/dev/disk/by-label/nixos";
      autoResize = true;
      fsType = "ext4";
    };

    # NFS mount to TrueNAS primary drive
    fileSystems."/mnt/nas" = {
      device = "192.168.1.10:/mnt/primary/root";
      fsType = "nfs";
      options = [
        # NFS version
        "nfsvers=4.2"
        # Performance
        "rw"
        "rsize=131072"
        "wsize=131072"
        "noatime"
        # Reliability - soft mount returns errors instead of hanging
        "soft"
        "timeo=50"
        # Systemd automount - mounts on first access, not at boot
        "x-systemd.automount"
        "noauto"
        "nofail"
        "x-systemd.after=network-online.target"
        "x-systemd.mount-timeout=30"
        # No idle-timeout: TrueNAS is on the same Proxmox host, always available.
        # Idle-unmounting caused issues with other services accessing /mnt/nas intermittently.
      ];
    };

    # Dedicated NFS mount for Steam games library.
    # Mounted at /mnt/nas-games (NOT nested under /mnt/nas) to avoid symlink loops
    # with the parent /mnt/nas automount. Uses the storage/games NFS share which maps
    # all access to moonblade (uid=1000) so Steam can write manifests, compatdata,
    # and shadercache without root ownership issues.
    # Steam libraryfolders.vdf must point to /mnt/nas-games.
    fileSystems."/mnt/nas-games" = {
      device = "192.168.1.10:/mnt/primary/root/storage/games";
      fsType = "nfs";
      options = [
        "nfsvers=4.2"
        "rw"
        "rsize=131072"
        "wsize=131072"
        "noatime"
        "soft"
        "timeo=50"
        "x-systemd.automount"
        "noauto"
        "nofail"
        "x-systemd.after=network-online.target"
        "x-systemd.mount-timeout=30"
        # No idle-timeout: TrueNAS is on the same Proxmox host, always available.
        # Idle-unmounting caused Steam to stall (BMainLoop > 15s) when the mount
        # expired mid-session, freezing the whole VM kernel.
      ];
    };

    # NFS mount for Zubin personal storage.
    # Mounted at /home/moonblade/zubin so it appears in the user home directory.
    # NFS share uses mapall_user=moonblade so all reads/writes land as uid=1000.
    # Windows NFS access: mount 192.168.1.10:/mnt/primary/root/storage/zubin
    fileSystems."/home/moonblade/zubin" = {
      device = "192.168.1.10:/mnt/primary/root/storage/zubin";
      fsType = "nfs";
      options = [
        "nfsvers=4.2"
        "rw"
        "rsize=131072"
        "wsize=131072"
        "noatime"
        "soft"
        "timeo=50"
        "x-systemd.automount"
        "noauto"
        "nofail"
        "x-systemd.after=network-online.target"
        "x-systemd.mount-timeout=30"
      ];
    };

    # NFS support
    boot.supportedFilesystems = [ "nfs" "ext4" ];
    services.rpcbind.enable = true;

    # Timezone
    time.timeZone = "Asia/Kolkata";

    # Locale
    i18n.defaultLocale = "en_US.UTF-8";

    # Nix settings
    nix = {
      settings = {
        trusted-users = [ "root" "@wheel" ];
        experimental-features = [ "nix-command" "flakes" ];
        auto-optimise-store = true;
      };
      gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 7d";
      };
      extraOptions = ''
        experimental-features = nix-command flakes
        keep-outputs = true
        keep-derivations = true
      '';
    };

    # Cap systemd journal to 500MB so logs don't accumulate unboundedly
    services.journald.extraConfig = ''
      SystemMaxUse=500M
      RuntimeMaxUse=100M
    '';

    # Root user SSH keys
    users.users.root.openssh.authorizedKeys.keys = [
      vars.sshPubKey
    ];
    users.users.root.initialPassword = "nisham";

    # SSH server
    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = true;
      };
    };

    # Basic system packages
    environment.systemPackages = with pkgs; [
      curl
      gitMinimal
      vim
      wget
      htop
      unzip
      zip
      nfs-utils
    ];

    # System version
    system.stateVersion = lib.mkDefault "26.05";
  };
}
