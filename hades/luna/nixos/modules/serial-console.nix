# Serial console for qm terminal access (Proxmox)
{ config, lib, pkgs, ... }:

{
  # Enable serial console on ttyS0 for Proxmox qm terminal
  boot.kernelParams = [ "console=ttyS0,115200n8" "console=tty1" ];
  boot.loader.grub.extraConfig = ''
    serial --speed=115200 --unit=0 --word=8 --parity=no --stop=1
    terminal_input serial console
    terminal_output serial console
  '';

  # Getty on serial port
  systemd.services."serial-getty@ttyS0" = {
    enable = true;
    wantedBy = [ "multi-user.target" ];
  };
}
