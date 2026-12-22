{
  flake.homeModules.hdr =
    { config, lib, ... }:
    {
      options.hdr = {
        sdrWhiteLevel = lib.mkOption {
          type = lib.types.ints.positive;
          description = "SDR reference white in nits for HDR output and recording";
        };
        peakLuminance = lib.mkOption {
          type = lib.types.ints.positive;
          description = "Peak HDR luminance in nits for the display and recording";
        };
      };

      config.programs.plasma.configFile.kwinrc.Windows_HDR = {
        Reference = config.hdr.sdrWhiteLevel;
        MaxLuminance = config.hdr.peakLuminance;
      };
    };
}
