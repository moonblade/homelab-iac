# k3s worker node module
# Joins the existing Sirius k3s cluster as a worker-only agent.
# Node is tainted so only pods that explicitly tolerate it get scheduled here.
#
# Taint: tier=low-priority:NoSchedule
# Label: tier=low-priority
#
# To schedule a pod here, add to its spec:
#   nodeSelector:
#     tier: low-priority
#   tolerations:
#     - key: tier
#       value: low-priority
#       effect: NoSchedule
#
# Token: copy from Sirius before deploying:
#   ssh sirius "cat /var/lib/rancher/k3s/server/node-token" | \
#     ssh root@192.168.1.200 "mkdir -p /var/lib/rancher/k3s && cat > /var/lib/rancher/k3s/agent-token"
#   ssh root@192.168.1.200 "chmod 600 /var/lib/rancher/k3s/agent-token"

{ config, pkgs, lib, ... }:

{
  # k3s agent service
  services.k3s = {
    enable = true;
    role = "agent";
    serverAddr = "https://192.168.1.150:6443";
    tokenFile = "/var/lib/rancher/k3s/agent-token";
    extraFlags = lib.concatStringsSep " " [
      # Register node with label and taint so only opted-in pods land here
      "--node-label=tier=low-priority"
      "--node-taint=tier=low-priority:NoSchedule"
      # Use the node's static IP for kubelet (not the loopback)
      "--node-ip=192.168.1.200"
    ];
  };

  # k3s requires kernel modules for networking
  boot.kernelModules = [ "br_netfilter" "overlay" ];
  boot.kernel.sysctl = {
    "net.bridge.bridge-nf-call-iptables"  = 1;
    "net.bridge.bridge-nf-call-ip6tables" = 1;
    "net.ipv4.ip_forward"                 = lib.mkDefault 1;  # also set by tailscale.nix
  };

  # Firewall ports required by k3s agent
  # (networking.nix disables firewall entirely on athena, but listed for documentation)
  # 10250 - kubelet API
  # 8472  - flannel VXLAN overlay (UDP)
  # 51820 - WireGuard (if using encrypted overlay)
  networking.firewall.allowedTCPPorts = [ 10250 ];
  networking.firewall.allowedUDPPorts = [ 8472 51820 ];
}
