{ ctx, pkgs, ... }:
let
  root = ctx.root;
  inputs = ctx.inputs;
in
  {
  imports = [
    ../../common/default.nix
    ./hardware.nix
  ];
	services.xserver.deviceSection = ''
	    Option "VariableRefresh" "true"
	'';
  boot.initrd.kernelModules = [ "i915" ];
  boot.kernelModules = [
    "i915"
    "nfs"
  ];
	boot.kernelParams = [ "i915.enable_guc=3" ];
  boot.extraModprobeConfig = ''
    options snd_hda_intel power_save=0
  '';
	hardware.enableRedistributableFirmware = true;
  networking.hostName = "Selene";
  sops.age.keyFile = "/home/Stelare/.config/sops/age/keys.txt";
  environment.systemPackages = with pkgs; [
    intel-gpu-tools
  ];
	hardware.graphics = {
		enable = true;
		extraPackages = with pkgs; [
			intel-media-driver
			intel-compute-runtime
			vpl-gpu-rt
			intel-graphics-compiler
			level-zero
		];
	};
  security.wrappers.intel_gpu_top = {
    owner = "root";
    group = "root";
    capabilities = "cap_perfmon+ep";
    source = "${pkgs.intel-gpu-tools}/bin/intel_gpu_top";
  };
  powerManagement.cpuFreqGovernor = "performance";
	services.sunshine = {
		enable = true;
		autoStart = true;
		capSysAdmin = true;	
    openFirewall = true;
    settings = {
      capture = "wlr";
      encoder = "vaapi";
      adapter_name = "/dev/dri/renderD128";
      min_log_level = "debug";
    };
	};
  
  services.displayManager = {
    autoLogin = {
      enable = true;
      user = "Stelare";
    };
    defaultSession = "niri";
  };
  users.users.Stelare = {
    extraGroups = [ "ydotool" "input" ];
  };
  modules = {
    user.extraImports = [ 
      ./users/stelare.nix 
    ];
    wireguard.secretPath = root + /secrets/selene/wireguard/wg0.conf;
  };
  programs.ydotool.enable = true;
  users.users.Stelare.openssh.authorizedKeys.keyFiles = [
    (root + /keys/Crescent.pub)
    (root + /keys/Nocturne.pub)
  ];
}
