{ user, ... }:

{
  services.tailscale = {
    enable = true;
    openFirewall = true;
    useRoutingFeatures = "none";
    extraDaemonFlags = [ "--no-logs-no-support" ];
    extraSetFlags = [ "--operator=${user}" ];
  };
}
