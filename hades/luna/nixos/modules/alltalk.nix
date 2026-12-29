# AllTalk TTS v2 module for Luna
# GPU-accelerated multi-model TTS server (XTTS-v2, StyleTTS2, F5-TTS, Piper)
# OpenAI-compatible /v1/audio/speech API on port 7851
# Docker image: erew123/alltalk_tts:latest-xtts (CUDA 12)
# Web UI: http://luna.sirius.local:7851
{ config, pkgs, lib, ... }:

{
  # AllTalk systemd service via docker compose
  systemd.services.alltalk-tts = {
    description = "AllTalk TTS v2 — GPU TTS server";
    after = [ "docker.service" "network-online.target" ];
    requires = [ "docker.service" ];
    wantedBy = [ "multi-user.target" ];

    serviceConfig = {
      Type = "simple";
      Restart = "on-failure";
      RestartSec = 15;
      WorkingDirectory = "/root/workspace/alltalk";
      ExecStart = "${pkgs.docker}/bin/docker run --rm \
        --name alltalk-tts \
        --gpus all \
        -p 7851:7851 \
        -p 7852:7852 \
        -v /root/workspace/alltalk/voices:/app/voices \
        -v /root/workspace/alltalk/outputs:/app/outputs \
        -v /root/workspace/alltalk/models:/app/models \
        erew123/alltalk_tts:latest-xtts";
      ExecStop = "${pkgs.docker}/bin/docker stop alltalk-tts";
      ExecStopPost = "${pkgs.docker}/bin/docker rm -f alltalk-tts";
    };

    preStart = ''
      mkdir -p /root/workspace/alltalk/{voices,outputs,models}
      # Pull image if not present
      ${pkgs.docker}/bin/docker pull erew123/alltalk_tts:latest-xtts || true
    '';
  };
}
