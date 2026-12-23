{ config, inputs, ... }:
let
  m = config.flake.nixosModules;

  nativeMessagingModule = {
    key = "aperture#browser-native-messaging";
    imports = [
      (
        { lib, ... }:
        {
          options.browser.nativeMessagingHosts = lib.mkOption {
            type = lib.types.listOf lib.types.package;
            default = [ ];
            description = "Packages providing native messaging hosts to install for Helium and LibreWolf";
          };
        }
      )
    ];
  };
in
{
  flake.nixosModules.desktop = m.browser;

  flake.nixosModules.browser.imports = [
    m.helium
    m.librewolf
    m.ladybird
  ];

  flake.homeModules.helium =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config.browser) nativeMessagingHosts;

      helium = inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
        commandLineArgs = "--password-store=gnome-libsecret";
      };

      manifests = pkgs.symlinkJoin {
        name = "helium-native-messaging-hosts";
        paths = nativeMessagingHosts;
      };

      imageTypes = [
        "image/png"
        "image/jpeg"
        "image/gif"
        "image/webp"
        "image/avif"
        "image/bmp"
        "image/svg+xml"
      ];

      helium-image = pkgs.writeShellApplication {
        name = "helium-image";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.findutils
        ];
        text = ''
          src=$(realpath -- "$1")
          name=$(basename -- "$src")

          ext=''${name##*.}
          if [ "''${ext,,}" = svg ]; then
            img=image.svg; fit="width: 100vw; height: 100vh;"
          else
            img=image; fit="max-width: 100vw; max-height: 100vh;"
          fi

          runtime=''${XDG_RUNTIME_DIR:?helium-image requires XDG_RUNTIME_DIR}
          base="$runtime/helium-image"
          if [[ $runtime != /* || ! -d $runtime || -L $runtime || -L $base ||
                $(stat -c %u:%a -- "$runtime") != "$UID:700" ]]; then
            echo "helium-image: expected a private, user-owned runtime directory (0700)" >&2
            exit 1
          fi

          umask 077
          install -d -m 700 -- "$base"
          # Helium may hand the page to an existing process and exit immediately.
          find "$base" -mindepth 1 -maxdepth 1 -type d -name 'view.??????' -mmin +60 \
            -exec rm -f -- '{}/index.html' '{}/image' '{}/image.svg' \; \
            -exec rmdir --ignore-fail-on-non-empty -- {} \;
          dir=$(mktemp -d "$base/view.XXXXXX")
          ln -s -- "$src" "$dir/$img"

          title=''${name//&/"&amp;"}
          title=''${title//</"&lt;"}
          title=''${title//>/"&gt;"}

          cat > "$dir/index.html" <<EOF
          <!doctype html>
          <title>$title</title>
          <style>
          html, body { margin: 0; height: 100%; background: #${config.theme.paletteOled.crust}; }
          body { display: flex; }
          img { margin: auto; object-fit: contain; $fit }
          </style>
          <img src="$img">
          EOF

          exec ${lib.getExe helium} --incognito "--app=file://$dir/index.html"
        '';
      };
    in
    {
      imports = [ nativeMessagingModule ];

      home.packages = [ helium ];

      xdg.configFile."net.imput.helium/NativeMessagingHosts" = {
        enable = nativeMessagingHosts != [ ];
        source = "${manifests}/etc/chromium/native-messaging-hosts";
        recursive = true;
      };

      xdg.desktopEntries.helium-image = {
        name = "Helium Image Viewer";
        exec = "${lib.getExe helium-image} %f";
        mimeType = imageTypes;
        icon = "image-viewer";
        terminal = false;
        noDisplay = true;
      };

      xdg.mimeApps.defaultApplications = lib.genAttrs imageTypes (_: "helium-image.desktop") // {
        "x-scheme-handler/http" = "helium.desktop";
        "x-scheme-handler/https" = "helium.desktop";
        "text/html" = "helium.desktop";
      };
    };

  flake.homeModules.librewolf =
    { config, ... }:
    {
      imports = [ nativeMessagingModule ];

      programs.librewolf = {
        enable = true;
        inherit (config.browser) nativeMessagingHosts;

        policies = {
          SanitizeOnShutdown = {
            Cache = true;
            Cookies = true;
            Downloads = true;
            FormData = true;
            History = true;
            Sessions = true;
            OfflineApps = true;
            SiteSettings = false;
            Locked = true;
          };

          ExtensionSettings."keepassxc-browser@keepassxc.org" = {
            installation_mode = "force_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/keepassxc-browser/latest.xpi";
            default_area = "navbar";
          };
        };
      };
    };

  flake.homeModules.ladybird =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.ladybird ];
    };
}
