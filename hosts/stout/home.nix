super @ {
  pkgs,
  lib,
  config,
  ...
}: let
  user = "landreussi";
  home = "/home/${user}";
in {
  home-manager.users.landreussi = {
    home = {
      username = user;
      homeDirectory = home;
      packages = with pkgs; [
        jq
        git
        brave
        tor-browser
        btop
        fastfetch
        fd
        fzf
        go
        gh
        obsidian
        pass
        tree
        scrot
        ripgrep
        xclip
        lxappearance
        feh
        gruvbox-dark-gtk
        adwaita-icon-theme
        spotify-player
        pavucontrol
        bluetui
        libnotify
        obs-studio
        codex
        claude-code
        llama-cpp
        unzip
        discord
        concord-tui
        nchat
        slk
        sharex
        atlcli
        kdePackages.dolphin
        # google-calendar-tui reads GNOME Online Accounts by default, which i3
        # doesn't run, so feed it the calendar's "Secret address in iCal
        # format" from pass instead (`pass insert gcal`).
        (writeShellScriptBin "gcal" ''
          exec ${lib.getExe google-calendar-tui} --ics "$(${lib.getExe pass} gcal)" "$@"
        '')
        pritunl-client
        awscli2
        android-tools
        scrcpy
        # C/C++
        gcc
        # Rust
        rust-analyzer
        # TS/Node
        nodejs
        yarn
        # Python
        pyright
        # Nix
        nil
        nixfmt
        # Lua
        lua-language-server
      ];

      file = {
        bg = {
          source = ./.background-image;
          target = "${home}/.background-image";
        };
        # The en_US compose table maps us-intl's ' + c to ć; make it ç instead.
        xcompose = {
          target = "${home}/.XCompose";
          text = ''
            include "%L"
            <dead_acute> <c> : "ç" ccedilla
            <dead_acute> <C> : "Ç" Ccedilla
          '';
        };
      };

      sessionPath = ["$HOME/.cargo/bin"];

      stateVersion = "26.11";
    };
    xdg = {
      enable = true;
      userDirs = {
        enable = true;
        setSessionVariables = true;
      };
    };

    # These span several option trees (aerc: programs.aerc + accounts.email;
    # rust: home.file + xdg.configFile + sessionVariables), so they come in as
    # modules rather than a single `programs.<x> = import ...` like the rest.
    imports = [
      ../../programs/aerc.nix
      ../../programs/sccache.nix
    ];

    manual.manpages.enable = false;
    # programs.alacritty = import ../../programs/alacritty.nix;
    programs.delta = import ../../programs/delta.nix;
    programs.fish = import ../../programs/fish.nix super;
    programs.git = import ../../programs/git.nix super;
    programs.helix = import ../../programs/helix.nix super;
    programs.kitty = import ../../programs/kitty.nix;
    # programs.zellij = import ../../programs/zellij.nix;
    # programs.tmux = import ../../programs/tmux.nix;
    # programs.firefox = import ../../programs/firefox.nix (super // {bottomToolbox = true;});
    # programs.nvchad = import ../../programs/nvchad.nix super;
    programs.direnv = import ../../programs/direnv.nix;
    programs.ssh = import ../../programs/ssh.nix;
    programs.gpg = import ../../programs/gpg.nix super;
    programs.i3status-rust = import ../../programs/i3status-rust.nix;
    xsession.windowManager.i3 = import ../../programs/i3.nix super;
    services.dunst = import ../../services/dunst.nix;
    services.gpg-agent = import ../../services/gpg-agent.nix super;

    # No [Install] section: start it on demand with `systemctl --user start llama-cpp`.
    # The first start downloads the two UD-IQ2_XS shards and the F16 mmproj
    # into ~/.cache/huggingface/hub.
    # Sized for 15 GiB RAM + 8 GiB VRAM (RTX 3060 Ti):
    # - Shard 2 is only the 10.7 GiB n-gram table (per_layer_token_embd);
    #   --lazy-mode on reads its rows from SSD on demand instead of keeping it in RAM.
    # - UD-IQ2_XS is the largest quant whose 9.8 GiB of MoE experts fit in what
    #   the GPU and free RAM can hold; IQ4_XS has 16.8 GiB and pages from SSD.
    # - No -ngl / --n-cpu-moe / -ot: --fit (on by default, and disabled by any
    #   of those) puts as many expert layers on the GPU as fit, leaving
    #   --fit-target MiB free for the desktop; the rest stay mmapped in RAM.
    # - 131072 ctx and -ub 512 keep KV (~900 MiB) and compute (~570 MiB) small
    #   so more experts fit on the GPU; --cache-ram 0 and --ctx-checkpoints 8
    #   (default 32 x ~63 MiB recurrent state) cap host RAM.
    systemd.user.services.llama-cpp = {
      Unit = {
        Description = "llama.cpp server";
        After = ["network.target"];
      };
      Service = {
        ExecStart = ''
          ${pkgs.llama-cpp}/bin/llama-server \
            --hf-repo unsloth/Qwen4-35B-A3B-GGUF:UD-IQ2_XS \
            --mmproj-url https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/mmproj-F16.gguf \
            --no-mmproj-offload \
            --load-mode mmap \
            --lazy-mode on \
            --cache-ram 0 \
            --ctx-checkpoints 8 \
            --fit on \
            --fit-target 768 \
            -c 131072 \
            -fa on \
            --jinja \
            -np 1 \
            --cache-type-k q4_0 \
            --cache-type-v q4_0 \
            -b 2048 \
            -ub 512 \
            --temp 1.0 \
            --top-p 0.95 \
            --top-k 20 \
            --min-p 0.0 \
            --presence-penalty 0.0 \
            --repeat-penalty 1.0 \
            --reasoning on \
            --host 127.0.0.1 \
            --port 8001
        '';
        Restart = "on-failure";
        RestartSec = 5;
      };
    };
    programs.home-manager.enable = true;
  };

  services.hardware.openrgb = {
    enable = true;
    package = pkgs.openrgb-with-all-plugins;
    startupProfile = "theme";
  };

  # The upstream module runs openrgb as a long-lived SDK server. We only want it
  # to apply the profile once at boot and exit, so drop --server and turn the
  # unit into a oneshot. Profile name resolves inside /var/lib/OpenRGB.
  systemd.services.openrgb.serviceConfig = let
    cfg = config.services.hardware.openrgb;
  in {
    Type = "oneshot";
    RemainAfterExit = true;
    ExecStart = lib.mkForce (lib.escapeShellArgs [
      (lib.getExe cfg.package)
      "--profile"
      cfg.startupProfile
    ]);
    Restart = lib.mkForce "no";
  };

  systemd = {
    packages = [pkgs.pritunl-client];
    targets.multi-user.wants = ["pritunl-client.service"];
  };

  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [user];
  };

  environment.variables = {
    EDITOR = "hx";
    XCURSOR_SIZE = "16";
  };

  users.users.landreussi = {
    isNormalUser = true;
    useDefaultShell = true;
    shell = pkgs.fish;
    extraGroups = ["wheel" "docker" "dialout" "i2c" "vboxusers"];
    name = user;
    home = home;
  };
}
