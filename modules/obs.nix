{
  flake.nixosModules.obs =
    { config, ... }:
    {
      boot.kernelModules = [ "v4l2loopback" ];
      boot.extraModulePackages = [ config.boot.kernelPackages.v4l2loopback ];
      boot.extraModprobeConfig = ''
        options v4l2loopback devices=1 video_nr=10 card_label="OBS Virtual Camera" exclusive_caps=1
      '';
    };

  flake.homeModules.obs =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      programs.obs-studio = {
        enable = true;
        plugins = with pkgs.obs-studio-plugins; [
          obs-pipewire-audio-capture
          obs-vkcapture
          obs-wayland-hotkeys
        ];
      };

      home.activation.obsProfiles =
        let
          obsDir = "${config.xdg.configHome}/obs-studio";
          recordings = "${config.home.homeDirectory}/Videos/OBS";
          profile = "Aperture-HDR";
          profileDir = "${obsDir}/basic/profiles/${profile}";
          encoder = pkgs.writeText "recordEncoder.json" (
            builtins.toJSON {
              vaapi_device = "/dev/dri/by-path/pci-0000:03:00.0-render";
              rate_control = "CQP";
              qp = 15;
              keyint_sec = 2;
            }
          );

          mergeIni = file: settings: ''
            run ${lib.getExe pkgs.crudini} --merge --ini-options=nospace ${lib.escapeShellArg file} \
              <<< ${lib.escapeShellArg (lib.generators.toINI { } settings)}
          '';

          settings = {
            General.Name = profile;
            Output.Mode = "Advanced";
            AdvOut = {
              RecType = "Standard";
              RecFilePath = recordings;
              RecFormat2 = "mkv";
              RecUseRescale = false;
              RecEncoder = "av1_ffmpeg_vaapi_tex";
              RecAudioEncoder = "ffmpeg_flac";
            };
            SimpleOutput.FilePath = recordings;
            Audio = {
              SampleRate = 48000;
              ChannelSetup = "Stereo";
            };
            Video = {
              BaseCX = 5120;
              BaseCY = 2160;
              OutputCX = 5120;
              OutputCY = 2160;
              FPSType = 1;
              FPSInt = 90;
              ColorFormat = "P010";
              ColorSpace = "2100PQ";
              ColorRange = "Partial";
              SdrWhiteLevel = config.hdr.sdrWhiteLevel;
              HdrNominalPeakLevel = config.hdr.peakLuminance;
            };
          };
        in
        lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          run mkdir -p ${lib.escapeShellArg recordings}
          run mkdir -p ${lib.escapeShellArg profileDir}
          ${mergeIni "${profileDir}/basic.ini" settings}
          run install -m 600 ${encoder} ${lib.escapeShellArg "${profileDir}/recordEncoder.json"}

          if [[ ! -e ${lib.escapeShellArg "${obsDir}/user.ini"} ]]; then
            ${mergeIni "${obsDir}/user.ini" {
              General.FirstRun = true;
              Basic.Profile = profile;
              Basic.ProfileDir = profile;
            }}
          fi
        '';
    };
}
