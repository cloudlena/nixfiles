{
  config,
  lib,
  pkgs,
  refreshWaybarUpdates,
  ...
}:

let
  git = lib.getExe config.programs.git.package;
  fzf = lib.getExe config.programs.fzf.package;
  make = lib.getExe pkgs.gnumake;
  dix = lib.getExe pkgs.dix;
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

          # Update system and firmware
          pacu() {
            (cd ${config.programs.nh.flake} &&
            ${make} update &&
            ${make} system &&
            ${make} home) || return
            ${refreshWaybarUpdates}
            { fwupdmgr refresh || [ $? -eq 2 ]; } &&
            { fwupdmgr update || [ $? -eq 2 ]; }
          }

          # Show what changed in the active NixOS and Home Manager generations
          gen-diff() {
            echo "NixOS"
            ${dix} last
            echo
            echo "Home Manager"
            ${dix} last --profile ${config.xdg.stateHome}/nix/profiles/home-manager
          }

          # Announce which dependencies depu updates next
          _depu_step() {
            printf "Updating %s for %s...\n\n" "$1" "''${PWD##*/}"
          }

          # Update project dependencies
          depu() {
            if [ -e .gitmodules ]; then
              _depu_step "Git submodules"
              ${git} submodule update --init --remote --rebase --recursive
            fi

            if [ -e flake.nix ]; then
              _depu_step "Nix flake inputs"
              nix flake update
            fi

            if [ -e package-lock.json ]; then
              _depu_step "npm dependencies"
              npm update
              npm outdated
            fi

            if [ -e go.mod ]; then
              _depu_step "Go dependencies"
              go get -t -u ./...
              go mod tidy
            fi

            if [ -e Cargo.toml ]; then
              _depu_step "Cargo dependencies"
              cargo update
            fi

            if [ -e uv.lock ]; then
              _depu_step "Python dependencies"
              uv sync --upgrade
            fi

            if [ -e .terraform.lock.hcl ]; then
              _depu_step "OpenTofu dependencies"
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
