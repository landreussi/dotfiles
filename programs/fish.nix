{pkgs, ...}: {
  enable = true;
  interactiveShellInit = ''
    # pure's own conf.d runs before this file and already sets the variable, and
    # _pure_set_default only fills in unset ones -- so it has to be set directly.
    set -g pure_show_prefix_root_prompt true

    set -g fish_greeting
  '';
  shellAliases = rec {
    vim = "nvim";
    vi = "nvim";
    ".." = "cd ..";
    "..." = "cd ../..";
    "...." = "cd ../../..";

    ls = "ls";
    ll = "${ls} -lh";
    la = "${ls} -a";
    lla = "${ls} -lha";
    lt = "${ls} --tree";

    cdot = "cd ~/dotfiles";
    nix-shell = "nix-shell --command fish";
    claudio = "ANTHROPIC_BASE_URL=http://127.0.0.1:8001 ANTHROPIC_MODEL=unsloth/Qwen3.5-9B-GGUF claude --strict-mcp-config --mcp-config ~/.claude/no-mcp.json";
  };
  functions = {
    workon = {
      argumentNames = ["project" "flake"];
      description = "Go to the given project, optionally entering the dev shell from the given nix file";
      body = ''
        set --local prev_dir (pwd)
        set --local projects_dirs ~/projects
        for proj_dir in $projects_dirs
          if test -d $proj_dir/$project
            set --local project_dir $proj_dir/$project
            if test -n "$flake"; and not test -f $project_dir/$flake
              echo "File $flake not found in $project_dir"
              return 1
            end
            cd $project_dir
            if test -d ~/.pyenv/version/$project
              pyenv activate $project
            end
            if test -n "$flake"
              command nix develop -f $project_dir/$flake -c fish
            else if test -f $project_dir/flake.nix
              command nix develop -c fish
            else if test -f $project_dir/shell.nix
              nix-shell
            end
            function __on_exit --on-event fish_exit --inherit-variable prev_dir
              cd $prev_dir
            end
            return 0
          end
        end
        echo "Project $project not found"
        return 1
      '';
    };
    phone = {
      argumentNames = "port";
      description = "Mirror the phone's screen with scrcpy over adb's TCP socket";
      body = ''
        set --local hosts 192.168.68.112 toscanello.tail46787c.ts.net

        set --local target
        for host in $hosts
          if string match --quiet '*connected to *' (adb connect $host:$port 2>&1)
            set target $host:$port
            break
          end
        end

        if test -z "$target"
          echo "phone: no adb on port $port at $hosts" >&2
          return 1
        end

        scrcpy --tcpip=$target $argv[2..] &
      '';
    };
  };
  # nixpkgs builds these into share/fish/vendor_*, but home-manager's loader
  # wants the plugin source tree (functions/, completions/, conf.d/).
  plugins =
    map (p: {
      inherit (p) src;
      name = p.pname;
    })
    (with pkgs.fishPlugins; [pure pisces foreign-env]);
}
