{
  config,
  lib,
  pkgs,
  theme,
  ...
}:

let
  archiveTypes = map (type: "application/${type}") [
    "gzip"
    "vnd.rar"
    "x-7z-compressed"
    "x-bzip2-compressed-tar"
    "x-compressed-tar"
    "x-tar"
    "x-xz-compressed-tar"
    "x-zstd-compressed-tar"
    "zip"
  ];
in
{
  programs = {
    # Nix helper
    nh = {
      enable = true;
      flake = "${config.home.homeDirectory}/.nixfiles";
    };

    # Git
    git = {
      enable = true;
      signing = {
        format = "ssh";
        key = "${config.home.homeDirectory}/.ssh/id_ecdsa.pub";
        signByDefault = true;
      };
      settings = {
        user = {
          name = "Lena Fuhrimann";
          email = "6780471+cloudlena@users.noreply.github.com";
        };
        diff.algorithm = "histogram";
        fetch.prune = true;
        merge.conflictStyle = "zdiff3";
        push.autoSetupRemote = true;
        rerere.enabled = true;
      };
    };

    # Git TUI
    gitui = {
      enable = true;
      theme = with theme.colors; ''
        (
          selected_tab: Some("#${primary}"),
          command_fg: Some("#${foreground}"),
          selection_bg: Some("#${backgroundLight}"),
          selection_fg: Some("#${foreground}"),
          cmdbar_bg: Some("#${backgroundDark}"),
          cmdbar_extra_lines_bg: Some("#${backgroundDark}"),
          diff_line_add: Some("#${success}"),
          diff_line_delete: Some("#${danger}"),
          diff_file_added: Some("#${success}"),
          diff_file_removed: Some("#${danger}"),
          diff_file_moved: Some("#${primary}"),
          diff_file_modified: Some("#${warning}"),
          commit_hash: Some("#${primary}"),
          commit_time: Some("#${foreground}"),
          commit_author: Some("#${success}"),
          danger_fg: Some("#${danger}"),
          push_gauge_bg: Some("#${primary}"),
          push_gauge_fg: Some("#${backgroundDark}"),
          tag_fg: Some("#${primary}"),
          branch_fg: Some("#${warning}"),
        )
      '';
    };

    # Diff viewer
    delta = {
      enable = true;
      enableGitIntegration = true;
      options = {
        minus-style = "red #${theme.colors.dangerDark}";
        minus-emph-style = "red #${theme.colors.dangerLight}";
        plus-style = "green #${theme.colors.successDark}";
        plus-emph-style = "green #${theme.colors.successLight}";
        zero-style = "white";
        line-numbers = true;
        line-numbers-minus-style = "white #${theme.colors.dangerDark}";
        line-numbers-plus-style = "white #${theme.colors.successDark}";
        line-numbers-zero-style = "white";
      };
    };

    # System information tool
    fastfetch.enable = true;

    # Screenshot annotation tool
    satty = {
      enable = true;
      settings = {
        general = {
          early-exit = true;
          initial-tool = "brush";
        };
      };
    };

    # AI coding agent
    claude-code.enable = true;

    # File manager
    yazi = {
      enable = true;
      theme =
        let
          fg = color: { fg = "#${color}"; };
          bg = color: { bg = "#${color}"; };
          accent = fg theme.colors.primary;
          hovered = bg theme.colors.backgroundLight;
          main = color: fg theme.colors.backgroundDark // bg color // { bold = true; };
          alt = color: fg color // hovered;
        in
        with theme.colors;
        {
          mgr = {
            cwd = accent;
            border_style = fg backgroundLight;
          };
          tabs = {
            active = main primary;
            inactive = alt primary;
          };
          mode = {
            normal_main = main primary;
            normal_alt = alt primary;
            select_main = main warning;
            select_alt = alt warning;
            unset_main = main danger;
            unset_alt = alt danger;
          };
          indicator = {
            parent = hovered;
            current = hovered;
            preview = hovered;
          };
          which.border = accent;
          confirm = {
            border = accent;
            title = accent;
          };
          spot = {
            border = accent;
            title = accent;
            tbl_col = accent;
          };
          pick.border = accent;
          input.border = accent;
          cmp.border = accent;
          tasks.border = accent;
          help.border = accent;
        };
    };

    # Fuzzy finder
    fzf = {
      enable = true;
      colors = with theme.colors; {
        fg = "#${foreground}";
        bg = "#${background}";
        hl = "#${primary}";
        "fg+" = "#${foreground}";
        "bg+" = "#${backgroundLight}";
        "hl+" = "#${primary}";
        gutter = "#${background}";
        border = "#${backgroundLight}";
        info = "#${warning}";
        prompt = "#${primary}";
        pointer = "#${primary}";
        marker = "#${success}";
        spinner = "#${primary}";
        header = "#${foreground}";
      };
    };

    # Faster find
    fd.enable = true;

    # Faster grepping
    ripgrep.enable = true;

    # Process viewer
    bottom = {
      enable = true;
      settings.styles = with theme.colors; {
        tables.headers = {
          color = "#${primary}";
          bold = true;
        };
        graphs = {
          graph_color = "#${foreground}";
          legend_text.color = "#${foreground}";
        };
        battery = {
          high_battery_color = "#${success}";
          medium_battery_color = "#${warning}";
          low_battery_color = "#${danger}";
        };
        widgets = {
          border_color = "#${backgroundLight}";
          selected_border_color = "#${primary}";
          widget_title.color = "#${foreground}";
          text.color = "#${foreground}";
          selected_text = {
            color = "#${backgroundDark}";
            bg_color = "#${primary}";
          };
        };
      };
    };

    # Quick navigation
    zoxide.enable = true;

    # JSON parser
    jq.enable = true;

    # PDF viewer
    zathura = {
      enable = true;
      options = with theme.colors; {
        default-fg = "#${foreground}";
        default-bg = "#${background}";
        statusbar-fg = "#${foreground}";
        statusbar-bg = "#${backgroundDark}";
        inputbar-fg = "#${foreground}";
        inputbar-bg = "#${backgroundDark}";
        completion-fg = "#${foreground}";
        completion-bg = "#${backgroundDark}";
        completion-group-fg = "#${primary}";
        completion-group-bg = "#${backgroundDark}";
        completion-highlight-fg = "#${backgroundDark}";
        completion-highlight-bg = "#${primary}";
        index-fg = "#${foreground}";
        index-bg = "#${background}";
        index-active-fg = "#${backgroundDark}";
        index-active-bg = "#${primary}";
        notification-fg = "#${foreground}";
        notification-bg = "#${backgroundDark}";
        notification-warning-fg = "#${backgroundDark}";
        notification-warning-bg = "#${warning}";
        notification-error-fg = "#${backgroundDark}";
        notification-error-bg = "#${danger}";
        render-loading-fg = "#${foreground}";
        render-loading-bg = "#${background}";
        # Used when recoloring pages with Ctrl + R
        recolor-darkcolor = "#${foreground}";
        recolor-lightcolor = "#${background}";
      };
    };

    # Task manager
    taskwarrior = {
      enable = true;
      package = pkgs.taskwarrior3;
      colorTheme = "dark-violets-256";
    };

    # Media player
    mpv.enable = true;

    # GitHub CLI
    gh.enable = true;

    # Image viewer
    imv.enable = true;

    # Simplified man pages
    tealdeer = {
      enable = true;
      settings = {
        updates.auto_update = true;
      };
    };

    # AWS CLI
    awscli.enable = true;

    # Go
    go.enable = true;

    # Node.js
    npm.enable = true;

    # Python
    uv.enable = true;

    # Rust
    cargo.enable = true;

    # Web browser
    brave-origin.enable = true;

    # Office suite
    libreoffice.enable = true;

    # Audio mixer
    wiremix.enable = true;

    # Spotify player
    ncspot = {
      enable = true;
      settings = {
        shuffle = true;
      };
    };
  };

  home.packages = with pkgs; [
    age
    age-plugin-tpm
    air
    bluetui
    clippy
    dig
    dust
    ffmpeg
    file
    fx
    gcc
    gimp
    gnumake
    golangci-lint
    image_optim
    inkscape
    killall
    kubectl
    kubectx
    libwebp
    lolcat
    moq
    onefetch
    opentofu
    orca-slicer
    podman-compose
    pwgen
    python3
    quickemu
    rustc
    serve
    shellcheck
    signal-desktop
    tflint
    timewarrior
    traceroute
    tree
    unzip
    usbutils
    wdisplays
    whois
    wl-clipboard
    wl-screenrec
    xdg-utils
    yubioath-flutter
    zip
  ];

  xdg = {
    enable = true;
    userDirs.enable = true;
    dataFile = {
      "task/hooks/on-modify.timewarrior" = {
        source = "${pkgs.timewarrior}/share/doc/timew/ext/on-modify.timewarrior";
        executable = true;
      };
    };
    mimeApps = {
      enable = true;
      defaultApplications = {
        "application/pdf" = [ "org.pwmt.zathura.desktop" ];
        "image/*" = [ "imv.desktop" ];
        "text/markdown" = [ "Helix.desktop" ];
      }
      // lib.genAttrs archiveTypes (_: [ "yazi-archive.desktop" ]);
    };
    # Preview archives in Yazi
    desktopEntries.yazi-archive = {
      name = "Yazi (Archive)";
      exec = "${lib.getExe config.programs.kitty.package} -e ${lib.getExe config.programs.yazi.package} %f";
      icon = "yazi";
      noDisplay = true;
      mimeType = archiveTypes;
    };
  };
  home.preferXdgDirectories = true;

  home.sessionPath = [ "${config.home.homeDirectory}/go/bin" ];

  # Point Docker clients at Podman
  home.sessionVariables.DOCKER_HOST = "unix://\${XDG_RUNTIME_DIR}/podman/podman.sock";

  # SSH agent for the keys stored in the TPM, including the Git signing key
  services.ssh-tpm-agent.enable = true;
}
