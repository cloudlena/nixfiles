{
  config,
  lib,
  pkgs,
  ...
}:

let
  git = lib.getExe config.programs.git.package;
  fzf = lib.getExe config.programs.fzf.package;
  make = lib.getExe pkgs.gnumake;
in
{
  home.shellAliases = {
    ".." = "cd ..";
    "..." = "cd ../..";
    a = lib.getExe config.programs.claude-code.package;
    e = lib.getExe config.programs.helix.package;
    f = lib.getExe config.programs.yazi.package;
    g = lib.getExe config.programs.gitui.package;
    m = lib.getExe config.programs.bottom.package;
    o = lib.getExe' pkgs.xdg-utils "xdg-open";
    t = lib.getExe config.programs.taskwarrior.package;
  };

  programs = {
    # Shell
    zsh = {
      enable = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      completionInit = # shell
        ''
          autoload -Uz compinit && compinit
          zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
          zstyle ':completion:*:*:make:*:*' tag-order 'targets'
        '';
      defaultKeymap = "viins";
      history.ignoreAllDups = true;
      historySubstringSearch = {
        enable = true;
        searchDownKey = "^N";
        searchUpKey = "^P";
      };
      localVariables = {
        HISTORY_SUBSTRING_SEARCH_PREFIXED = "true";
      };
      loginExtra = # shell
        ''
          if [ -z "$WAYLAND_DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
            exec mango
          fi
        '';
      initContent = # shell
        ''
          # Create a directory and enter it
          mkcd() {
            mkdir --parents "$@" && cd "$_" || return 1
          }

          # Checkout Git branches using fuzzy search. Remote branches show up
          # under their local name, and `git switch` creates the tracking
          # branch for them if it doesn't exist yet
          fco() {
            local branch
            branch=$(
              ${git} for-each-ref --sort=-committerdate --format='%(refname)' refs/heads refs/remotes |
                sed -E 's#^refs/(heads|remotes/[^/]+)/##' |
                grep -vx HEAD |
                awk '!seen[$0]++' |
                ${fzf} +m
            ) || return
            ${git} switch "$branch"
          }

          # Update system
          pacu() {
            (cd ${config.programs.nh.flake} &&
            ${make} update &&
            ${make} system &&
            ${make} home) &&
            fwupdmgr refresh &&
            fwupdmgr update
          }

          # Update project dependencies
          depu() {
            # Git submodules
            if [ -e .gitmodules ]; then
              printf "Updating Git submodules for %s...\n\n" "''${PWD##*/}"
              git submodule update --init --remote --rebase --recursive
            fi

            # Nix flakes
            if [ -e flake.nix ]; then
              printf "Updating Nix flake inputs for %s...\n\n" "''${PWD##*/}"
              nix flake update
            fi

            # npm
            if [ -e package-lock.json ]; then
              printf "Updating npm dependencies for %s...\n\n" "''${PWD##*/}"
              npm update
              npm outdated
            fi

            # Go
            if [ -e go.mod ]; then
              printf "Updating Go dependencies for %s...\n\n" "''${PWD##*/}"
              go get -t -u ./...
              go mod tidy
            fi

            # Rust
            if [ -e Cargo.toml ]; then
              printf "Updating Cargo dependencies for %s...\n\n" "''${PWD##*/}"
              cargo update
            fi

            # Python
            if [ -e uv.lock ]; then
              printf "Updating Python dependencies for %s...\n\n" "''${PWD##*/}"
              uv sync --upgrade
            fi

            # OpenTofu
            if [ -e .terraform.lock.hcl ]; then
              printf "Updating OpenTofu dependencies for %s...\n\n" "''${PWD##*/}"
              tofu init -upgrade
            fi
          }

          if [[ $(tty) != /dev/tty[0-9] ]]; then
            ${lib.getExe pkgs.krabby} random 1 --no-title --padding-left 1
          fi
        '';
    };

    # Prompt
    starship = {
      enable = true;
      settings = {
        add_newline = false;
        aws.disabled = true;
        cmd_duration.disabled = true;
        gcloud.disabled = true;
        package.disabled = true;
      };
    };
  };
}
