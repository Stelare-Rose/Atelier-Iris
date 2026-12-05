{ config, lib, ... }:
let
  cfg = config.modules.networking;
in 
  {
  options.modules.networking.enable = lib.mkEnableOption "networking with 1.1.1.1 dns";
  config = lib.mkMerge [
    (lib.mkIf (config.modules.user.enable && cfg.enable) {
      users.users.Stelare.extraGroups = [ "networkmanager" ];
    })
    (lib.mkIf cfg.enable {
      nixpkgs.config.allowUnfree = true;
      hardware.bluetooth.enable = true;
      hardware.bluetooth.powerOnBoot = true;
      services.resolved = {
        enable = true;
        settings.Resolve = {
          DNSSEC = "allow-downgrade";
          DNSOverTLS = "opportunistic";
          FallbackDNS = [ "1.0.0.1" ];
          Domains = [ "~." ];
        };
      };

      networking = {
        networkmanager = {
          enable = true;
          dns = "systemd-resolved";
        };
        usePredictableInterfaceNames = false;
        nameservers = [ 
          "1.1.1.1#one.one.one.one"
          "1.0.0.1#one.one.one.one"
        ];
        useNetworkd = true;
      };
      services.cloudflare-warp = {
        enable = true;
      };
      services.vnstat.enable = true;
      systemd.network.wait-online.enable = lib.mkDefault false;
      systemd.services.NetworkManager-wait-online.enable = lib.mkDefault false;
    })
  ];
}
