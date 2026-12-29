# Bluetooth module: TP-Link USB BT dongle (2357:0604) passed through from Hades host
# Chip: RTL8761BU — firmware rtl8761bu_fw.bin + rtl8761bu_config.bin from linux-firmware
# USB passthrough configured in Proxmox: qm set 401 --usb0 host=2357:0604
# Old built-in adapter (IMC Networks 13d3:3571 / RTL8852BU) removed — dongle is default
# Provides blueman-manager GUI for pairing mouse/keyboard via Moonlight
{ config, lib, pkgs, ... }:

{
  # Realtek RTL8852BU firmware (required for hci0 to initialise)
  # Without this: "firmware file rtl_bt/rtl8852bu_fw.bin not found" and no controller
  hardware.firmware = [ pkgs.linux-firmware ];

  # Enable BlueZ bluetooth stack
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        # Enable experimental features (battery level reporting, etc.)
        Experimental = true;
      };
    };
  };

  # Re-probe btusb after firmware is available on disk.
  # On first boot the kernel loads btusb before linux-firmware is mounted,
  # so the RTL8852BU firmware load fails. The oneshot service re-probes the
  # driver once the filesystem is up, so bluetoothd finds a live hci0.
  systemd.services.btusb-reprobe = {
    description = "Re-probe btusb driver so RTL8852BU firmware is loaded";
    after = [ "systemd-udevd.service" ];
    before = [ "bluetooth.service" ];
    wantedBy = [ "bluetooth.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.kmod}/bin/modprobe -r btusb; ${pkgs.kmod}/bin/modprobe btusb";
    };
  };

  # Blueman - GTK bluetooth manager GUI + system tray applet
  services.blueman.enable = true;

  # Ensure blueman applet is available
  environment.systemPackages = with pkgs; [
    blueman       # GUI bluetooth manager (blueman-manager, blueman-applet)
    bluez         # Bluetooth protocol stack
    bluez-tools   # bt-device, bt-adapter CLI tools
  ];
}
