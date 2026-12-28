{ config, lib, pkgs, ... }:
let
  cfg = config.home.whisper;
  model = pkgs.fetchurl {
    url = "https://huggingface.co/cstr/cohere-transcribe-2.0-nano-GGUF/resolve/main/cohere-transcribe-2-nano-q8_0.gguf";
    hash = "sha256-GQ0XxMxetXzqVdS42uQewcAzxvfop70e/NUm0MxOkDc=";
  };
in
{
  options.home.whisper.enable = lib.mkEnableOption "whisper server on port 29076";

  config = lib.mkIf cfg.enable {
    systemd.user.services.whisper = {
      Unit.Description = "CrispASR Transcription Server";
      Install.WantedBy = [ "default.target" ];
      Service = {
        Environment = [ "PATH=/run/wrappers/bin:/run/current-system/sw/bin" ];
        ExecStart = lib.concatStringsSep " " [
          "${pkgs.podman}/bin/podman run --rm --replace --name crispasr"
          "--device /dev/dri"
          "--group-add keep-groups"
          "-p 29076:29076"
          "-v ${model}:/model.gguf:ro"
          "--entrypoint crispasr"
          "ghcr.io/crispstrobe/crispasr:main-vulkan-c7c452ce549859b03a99a17f300c39f36d64f638"
          "--server --host 0.0.0.0 --port 29076"
          "--gpu-backend vulkan"
          "-m /model.gguf --backend cohere_v2"
        ];
        Restart = "on-failure";
        TimeoutStartSec = 900;
      };
    };
  };
}
