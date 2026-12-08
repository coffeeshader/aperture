{ ... }:
{
  flake.homeModules.university =
    { lib, pkgs, ... }:
    let
      visualParadigm = pkgs.callPackage ./_visual-paradigm.nix { };

      sandboxedVisualParadigm = pkgs.writeShellApplication {
        name = "visual-paradigm";
        runtimeInputs = [
          pkgs.bubblewrap
          pkgs.coreutils
        ];
        text = ''
          vp_home="''${XDG_DATA_HOME:-$HOME/.local/share}/visual-paradigm-home"
          uni_dir="$HOME/uni"
          runtime_dir="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
          mkdir -p "$vp_home/.config/VisualParadigm/tmp" "$uni_dir"

          args=()
          for a in "$@"; do
            if [ -e "$a" ]; then
              args+=("$(realpath -- "$a")")
            else
              args+=("$a")
            fi
          done

          xauth_args=()
          xauth_file="''${XAUTHORITY:-$HOME/.Xauthority}"
          if [ -r "$xauth_file" ]; then
            xauth_args+=(
              --ro-bind "$xauth_file" "$runtime_dir/xauthority"
              --setenv XAUTHORITY "$runtime_dir/xauthority"
            )
          fi

          exec bwrap \
            --unshare-user --unshare-pid --unshare-uts --unshare-cgroup \
            --die-with-parent --new-session \
            --ro-bind /nix/store /nix/store \
            --ro-bind /etc/static /etc/static \
            --ro-bind /etc/passwd /etc/passwd \
            --ro-bind /etc/group /etc/group \
            --ro-bind /etc/hosts /etc/hosts \
            --ro-bind /etc/resolv.conf /etc/resolv.conf \
            --ro-bind /etc/fonts /etc/fonts \
            --symlink /etc/static/zoneinfo /etc/zoneinfo \
            --symlink "$(readlink /etc/localtime)" /etc/localtime \
            --ro-bind-try /run/opengl-driver /run/opengl-driver \
            --dev /dev \
            --proc /proc \
            --tmpfs /tmp \
            --ro-bind /tmp/.X11-unix /tmp/.X11-unix \
            --tmpfs "$runtime_dir" \
            "''${xauth_args[@]}" \
            --bind "$vp_home" "$vp_home" \
            --bind "$uni_dir" "$uni_dir" \
            --setenv HOME "$vp_home" \
            --setenv XDG_CONFIG_HOME "$vp_home/.config" \
            --setenv XDG_CACHE_HOME "$vp_home/.cache" \
            --setenv XDG_DATA_HOME "$vp_home/.local/share" \
            --setenv XDG_STATE_HOME "$vp_home/.local/state" \
            --setenv _JAVA_AWT_WM_NONREPARENTING 1 \
            --setenv INSTALL4J_ADD_VM_PARAMS "-Duser.home=$vp_home" \
            -- ${lib.getExe visualParadigm} "''${args[@]}"
        '';
      };

      uni = {
        user = {
          email = "1251034@isep.ipp.pt";
          signingkey = "~/.ssh/id_ed25519_sk_uni.pub";
        };
        github.user = "helder-rodrigues-ISEP";
      };
    in
    {
      home.packages = [ sandboxedVisualParadigm ];

      xdg.desktopEntries.visual-paradigm = {
        name = "Visual Paradigm";
        genericName = "UML Modeling Tool";
        exec = "visual-paradigm %f";
        icon = "${visualParadigm}/share/icons/hicolor/512x512/apps/vpuml.png";
        terminal = false;
        categories = [ "Development" ];
      };

      programs.git.includes = [
        {
          condition = "gitdir:~/uni/";
          contents = uni;
        }
        {
          condition = "hasconfig:remote.*.url:git@github-uni:**";
          contents = uni;
        }
      ];

      xdg.configFile."git/allowed_signers".text =
        "1251034@isep.ipp.pt sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAINN6cFOQv7hat7VHqin7lLAhy7aAGG4czvs6rvt+/WLpAAAAB3NzaDp1bmk=";

      programs.ssh.settings."github-uni" = {
        HostName = "github.com";
        User = "git";
        IdentityFile = "~/.ssh/id_ed25519_sk_uni";
        IdentitiesOnly = "yes";
      };

      accounts.email.accounts.university = {
        flavor = "outlook.office365.com";
        address = "1251034@isep.ipp.pt";
        userName = "1251034@isep.ipp.pt";
        realName = "Hélder Rodrigues";

        thunderbird = {
          enable = true;
          settings = id: {
            "mail.server.server_${id}.authMethod" = 10;
            "mail.server.server_${id}.autosync_max_age_days" = 180;
            "mail.smtpserver.smtp_${id}.authMethod" = 10;
          };
        };
      };
    };
}
