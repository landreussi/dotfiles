super @ {pkgs, ...}: {
  # Preserve existing files (for example Firefox's profiles.ini) when adopting
  # them, so a collision does not block package installation during activation.
  home-manager.backupFileExtension = "hm-backup";

  users.users.landreussi = {
    name = "landreussi";
    home = "/Users/landreussi";
  };

  home-manager.users.landreussi = {
    home = {
      username = "landreussi";
      homeDirectory = "/Users/landreussi";
      packages = with pkgs; [
        fd
        gh
        btop
        jq
        nixfmt
        fastfetch
        pass
        ripgrep
        spotify-player
        awscli2
        glow
        nchat
        slk
        sharex
        atlcli
        tree
        wget
        # Android
        android-tools
        scrcpy
        # Docker
        colima
        docker
        # Rust
        rust-analyzer
        # TS/Node
        nodejs
        typescript-language-server
        yarn
        # Python
        pyright
        # Nix
        nil
        # Lua
        lua-language-server
      ];

      # Prepended to PATH for every shell home-manager manages, instead of being
      # hammered in by fish's shellInit. The system profile arrives via
      # nix-darwin's programs.fish.
      sessionPath = [
        "/opt/homebrew/bin"
        "$HOME/.cargo/bin"
      ];

      stateVersion = "25.05";
    };

    # These span several option trees (aerc: programs.aerc + accounts.email;
    # rust: home.file + xdg.configFile + sessionVariables), so they come in as
    # modules rather than a single `programs.<x> = import ...` like the rest.
    imports = [
      ../../programs/aerc.nix
      ../../programs/sccache.nix
    ];

    manual.manpages.enable = false;

    programs.fish = import ../../programs/fish.nix super;
    programs.git = import ../../programs/git.nix super;
    programs.gpg = import ../../programs/gpg.nix super;
    programs.kitty = import ../../programs/kitty.nix;
    # programs.firefox = import ../../programs/firefox.nix (super // {bottomToolbox = true;});
    programs.nvchad = import ../../programs/nvchad.nix super;
    programs.ssh = import ../../programs/ssh.nix;
    programs.helix = import ../../programs/helix.nix super;
    programs.direnv = import ../../programs/direnv.nix;
    programs.aerospace = import ../../programs/aerospace.nix super;
    programs.home-manager.enable = true;
  };
}
