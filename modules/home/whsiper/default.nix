{ config, nixcfg, ctx, lib, pkgs, ... }:
let
  cfg = config.home.whisper;
  unstable = ctx.unstable;
in
  {
  options.home.whisper.enable = lib.mkEnableOption "whisper server on port 29076";
  config = lib.mkIf cfg.enable {
    systemd.user.services.whisper = {
      Unit = {
        Description = "Whisper Transcription Server";
      };
      Install = {
        WantedBy = [ "default.target" ];
      };
      Service = {
        ExecStart = "${unstable.llama-cpp}/bin/llama-server --host 0.0.0.0 --port 29076 -hf ggml-org/cohere-transcribe-2.0-nano-GGUF:Q8_0 -np 1";
      };
    };

  };
}

