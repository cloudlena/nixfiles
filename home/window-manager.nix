{
  config,
  lib,
  pkgs,
  theme,
  ...
}:

let
  kitty = lib.getExe config.programs.kitty.package;
  vicinae = lib.getExe config.programs.vicinae.package;
  swaylock = lib.getExe config.programs.swaylock.package;
  osd = lib.getExe' config.services.swayosd.package "swayosd-client";
  jq = lib.getExe config.programs.jq.package;
  mmsg = lib.getExe' pkgs.mango "mmsg";
  slurp = lib.getExe pkgs.slurp;
  grim = lib.getExe pkgs.grim;
  wl-copy = lib.getExe' pkgs.wl-clipboard "wl-copy";
  wlopm = lib.getExe pkgs.wlopm;
  systemctl = lib.getExe' pkgs.systemd "systemctl";
  loginctl = lib.getExe' pkgs.systemd "loginctl";

  # Mango's config parser reads each key and value into a 256 byte buffer and
  # silently truncates anything longer, which quietly breaks lines built from
  # several store paths. Keep the config file short by putting those commands
  # in scripts and only referencing the script path.
  startSession = pkgs.writeShellScript "mango-start-session" ''
    ${lib.getExe' pkgs.dbus "dbus-update-activation-environment"} --systemd \
      DISPLAY WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE \
      XCURSOR_THEME XCURSOR_SIZE MANGO_INSTANCE_SIGNATURE
    ${systemctl} --user start mango-session.target
  '';

  # Mango's monitor rules only take fixed positions, which can't center
  # monitors of unknown size. Instead, the external monitors are laid out in a
  # row centered on top of the laptop screen whenever the set of monitors
  # changes. Positions can't be negative without confusing XWayland, so
  # whichever is wider starts at x = 0.
  monitorLayout = pkgs.writeText "monitor-layout.jq" ''
    [.monitors[] | select(.width > 0)] as $all
    | ($all | map(select(.name | test("^eDP-")))) as $internal
    | ($all | map(select(.name | test("^eDP-") | not)) | sort_by(.name)) as $external
    | if ($internal | length) != 1 or ($external | length) == 0 then empty else
        $internal[0] as $laptop
        | ($external | map(.width) | add) as $rowWidth
        | ($external | map(.height) | max) as $rowHeight
        | ([$rowWidth, $laptop.width] | max) as $width
        | (
            # Bottom-align the external monitors so all of them touch the laptop
            reduce $external[] as $m (
              {x: (($width - $rowWidth) / 2 | floor), out: []};
              .out += [$m + {newX: .x, newY: ($rowHeight - $m.height)}]
              | .x += $m.width
            ).out
          ) + [$laptop + {newX: (($width - $laptop.width) / 2 | floor), newY: $rowHeight}]
        # Only touch monitors that are out of place, so the layout change the
        # move itself causes doesn't trigger another one
        | map(select(.x != .newX or .y != .newY) | "--output", .name, "--pos", "\(.newX),\(.newY)")
        | .[]
      end
  '';

  arrangeMonitors = pkgs.writeShellScript "arrange-monitors" ''
    set -u -o pipefail

    # The stream also fires on every tag and focus change, so it is reduced to
    # the monitor geometry and only acted on when that changes
    last=""
    ${mmsg} watch all-monitors \
      | ${jq} --unbuffered --compact-output \
        '{monitors: [.monitors[] | {name, width, height, x, y}]}' \
      | while read -r monitors; do
        [ "$monitors" != "$last" ] || continue
        last="$monitors"

        mapfile -t args < <(${jq} --raw-output --from-file ${monitorLayout} <<<"$monitors")
        [ "''${#args[@]}" -eq 0 ] || ${lib.getExe pkgs.wlr-randr} "''${args[@]}"
      done
  '';

  # Mango has no dispatcher for "move the window to a new tag", so the first
  # empty tag of the focused window's monitor is looked up over the IPC socket
  # and handed to the regular tag dispatcher
  tagEmpty = pkgs.writeShellScript "mango-tag-empty" ''
    set -u

    monitor="$(${mmsg} get focusing-client \
      | ${jq} --raw-output '.monitor // empty')"
    [ -n "$monitor" ] || exit 0

    tag="$(${mmsg} get tags "$monitor" \
      | ${jq} --raw-output \
        'first(.tags[] | select(.client_count == 0) | .index) // empty')"
    [ -n "$tag" ] || exit 0

    ${mmsg} dispatch tag,"$tag"
  '';

  screenshotDir = "${config.xdg.userDirs.pictures}/Screenshots";

  screenshot = pkgs.writeShellScript "screenshot" ''
    geometry="$(${slurp} -o)" || exit 0

    mkdir -p "${screenshotDir}"
    file="${screenshotDir}/$(date +'%F-%H%M%S').png"
    ${grim} -g "$geometry" - \
      | tee "$file" \
      | ${wl-copy} --type image/png
    ${lib.getExe pkgs.libnotify} -a screenshot -i "$file" \
      "Screenshot" "Copied to clipboard and saved to ${screenshotDir}"
  '';

  screenshotAnnotated = pkgs.writeShellScript "screenshot-annotated" ''
    geometry="$(${slurp} -o)" || exit 0

    mkdir -p "${screenshotDir}"
    ${grim} -g "$geometry" -t ppm - \
      | ${lib.getExe config.programs.satty.package} --filename - \
        --output-filename "${screenshotDir}/$(date +'%F-%H%M%S').png" \
        --copy-command ${wl-copy}
  '';

  # One binding line per tag, built from a function of the tag number
  forEachTag = bind: lib.concatMapStringsSep "\n" (n: bind (toString n)) (lib.range 1 9);

  blurredWallpaper =
    pkgs.runCommand "bespinian-blurred.png" { nativeBuildInputs = [ pkgs.imagemagick ]; }
      ''
        magick ${./wallpapers/bespinian.png} -blur 0x32 $out
      '';
in

{
  home.sessionVariables.TERMINAL = kitty;

  programs = {
    # Launcher
    vicinae = {
      enable = true;
      systemd.enable = true;
      settings = {
        theme.dark.name = "tokyo-night";
        font.normal.family = theme.font;
        pop_to_root_on_close = true;
        providers.dictation.preferences.model = "local:whisper-small.en-q5_1";
      };
    };

    # Screen lock
    swaylock = {
      enable = true;
      settings = with theme.colors; {
        image = "${blurredWallpaper}";
        font = theme.font;

        inside-color = background;
        inside-clear-color = background;
        inside-ver-color = background;
        inside-wrong-color = background;
        ring-color = background;
        ring-clear-color = background;
        ring-ver-color = warning;
        ring-wrong-color = danger;
        text-color = foreground;
        text-clear-color = foreground;
        text-ver-color = foreground;
        text-wrong-color = foreground;
        key-hl-color = primary;
        bs-hl-color = danger;
        line-uses-inside = true;
        separator-color = background;
      };
    };
  };

  services = {
    # Idle manager
    swayidle = {
      enable = true;
      timeouts = [
        {
          timeout = 600;
          command = "${loginctl} lock-session";
        }
        {
          timeout = 900;
          command = "${wlopm} --off '*'";
          resumeCommand = "${wlopm} --on '*'";
        }
        {
          timeout = 1200;
          command = "${systemctl} suspend";
        }
      ];
      # Locking after the idle timeout goes through logind as well, so every
      # way of locking ends up here
      events = {
        before-sleep = "${swaylock} --daemonize";
        lock = "${swaylock} --daemonize";
      };
    };

    # Volume and brightness indicator
    swayosd.enable = true;

    # Password prompt for apps asking for elevated privileges
    hyprpolkitagent.enable = true;

    # Notifications for low battery
    batsignal.enable = true;

    # Notification daemon
    mako = {
      enable = true;
      settings = {
        width = "350";
        height = "120";
        padding = "8,10";
        border-radius = "5";
        default-timeout = "8000";
        group-by = "app-name,summary";
        font = "${theme.font} 9";
        text-color = "#${theme.colors.foreground}";
        background-color = "#${theme.colors.background}";
        border-color = "#${theme.colors.primary}";
        "mode=do-not-disturb" = {
          invisible = 1;
        };
      };
    };

    # Background image
    wbg = {
      enable = true;
      image = "${./wallpapers/bespinian.png}";
      extraArgs = [ "--stretch" ];
    };

    # Adjust color temperature to reduce eye strain
    gammastep = {
      enable = true;
      dawnTime = "7:00-9:00";
      duskTime = "21:00-22:30";
    };
  };

  # Cursor
  home.pointerCursor = {
    enable = true;
    package = pkgs.posy-cursors;
    name = "Posy_Cursor";
  };

  # Window manager
  wayland.systemd.target = "mango-session.target";
  xdg.configFile = {
    "mango/config.conf".text = # ini
      ''
        # Hand the session over to systemd so the user services (Waybar, Mako,
        # swayidle, wbg, ...) start
        exec_once=${startSession}

        # Monitors (positioned by the arrange-monitors service)
        monitor_rule=name:^eDP-1$,scale:1.5
        monitor_rule=name:^DP-.$,scale:1.5

        # Input Devices
        xkb_rules_options=caps:escape,compose:ralt
        trackpad_natural_scrolling=1

        # Miscellaneous
        float_full_to_top=1
        no_border_when_single=1
        idle_inhibit_when_fullscreen=1
        cursor_hide_timeout=8
        tag_gather=1

        # Appearance
        border_px=2
        gap_inner_horizontal=0
        gap_inner_vertical=0
        gap_outer_horizontal=0
        gap_outer_vertical=0
        root_color=0x${theme.colors.background}ff
        border_color=0x${theme.colors.backgroundLight}ff
        focus_color=0x${theme.colors.primary}ff
        urgent_color=0x${theme.colors.primary}ff
        global_color=0x${theme.colors.primary}ff
        scratchpad_color=0x${theme.colors.primary}ff
        drop_color=0x${theme.colors.primary}55
        cursor_size=32

        # Layout
        tag_rule=id:*,layout_name:fair

        # Window swallowing
        window_rule=is_term:1,app_id:^kitty$

        # Window manager
        bind=SUPER,Tab,focuslast
        bind=SUPER,a,togglejump
        bind=SUPER,q,killclient
        bind=SUPER,f,togglefullscreen
        bind=SUPER,v,togglefloating
        bind=SUPER,y,toggleglobal
        bind=SUPER,m,spawn,${lib.getExe pkgs.wl-mirror} eDP-1

        # Shortcuts
        bind=SUPER,space,spawn,${vicinae} vicinae://toggle
        bind=SUPER,Return,spawn,${kitty}
        bind=SUPER,w,spawn,${lib.getExe config.programs.brave-origin.finalPackage}
        bind=SUPER,c,spawn,${vicinae} vicinae://launch/clipboard/history
        bind=SUPER,e,spawn,${vicinae} vicinae://launch/core/search-emojis
        bind=SUPER,BackSpace,spawn,${vicinae} dictation toggle
        bind=SUPER+SHIFT,BackSpace,spawn,${vicinae} dictation cancel
        bind=SUPER+CTRL,q,spawn,${loginctl} lock-session

        # Notifications
        bind=SUPER,d,spawn,${lib.getExe' config.services.mako.package "makoctl"} dismiss

        # Screenshots
        bind=NONE,Print,spawn,${screenshot}
        bind=SHIFT,Print,spawn,${screenshotAnnotated}

        # Move window focus
        bind=SUPER,h,focusdir,left
        bind=SUPER,j,focusdir,down
        bind=SUPER,k,focusdir,up
        bind=SUPER,l,focusdir,right

        # Move window
        bind=SUPER+SHIFT,h,exchange_client,left
        bind=SUPER+SHIFT,j,exchange_client,down
        bind=SUPER+SHIFT,k,exchange_client,up
        bind=SUPER+SHIFT,l,exchange_client,right

        # Tags
        ${forEachTag (n: "bind=SUPER,${n},view,${n}")}
        bind=SUPER,n,view_insert,next
        bind=SUPER,s,toggle_special_tag

        ${forEachTag (n: "bind=SUPER+SHIFT,${n},tag,${n}")}
        bind=SUPER+SHIFT,n,spawn,${tagEmpty}
        bind=SUPER+SHIFT,s,tag_special_silent

        # Monitors
        bind=SUPER,bracketleft,focusmon,prev
        bind=SUPER,bracketright,focusmon,next
        bind=SUPER+SHIFT,bracketleft,tagmon,prev
        bind=SUPER+SHIFT,bracketright,tagmon,next

        # Media keys
        bindl=NONE,XF86AudioPlay,spawn,${osd} --playerctl play-pause
        bindl=NONE,XF86AudioNext,spawn,${osd} --playerctl next
        bindl=NONE,XF86AudioPrev,spawn,${osd} --playerctl previous
        bindl=NONE,XF86AudioMute,spawn,${osd} --output-volume mute-toggle
        bindl=NONE,XF86AudioMicMute,spawn,${osd} --input-volume mute-toggle
        bindl=NONE,XF86AudioRaiseVolume,spawn,${osd} --output-volume raise --max-volume 120
        bindl=NONE,XF86AudioLowerVolume,spawn,${osd} --output-volume lower --max-volume 120
        bindl=NONE,XF86MonBrightnessUp,spawn,${osd} --brightness raise
        bindl=NONE,XF86MonBrightnessDown,spawn,${osd} --brightness lower

        # Mouse
        mousebind=SUPER,btn_left,moveresize,curmove
        mousebind=SUPER,btn_right,moveresize,curresize

        # Axis Bindings (scrollwheel)
        axisbind=SUPER,UP,viewtoright_have_client
        axisbind=SUPER,DOWN,viewtoleft_have_client

        # Touchpad gestures
        gesturebind=NONE,up,3,togglejump
        gesturebind=NONE,down,3,togglejump
        gesturebind=NONE,left,3,viewtoright_have_client
        gesturebind=NONE,right,3,viewtoleft_have_client
      '';
  };

  # Session target the user services attach to, started by mango's exec_once
  systemd.user.targets.mango-session = {
    Unit = {
      Description = "mango compositor session";
      Documentation = [ "man:systemd.special(7)" ];
      BindsTo = [ "graphical-session.target" ];
      Wants = [ "graphical-session-pre.target" ];
      After = [ "graphical-session-pre.target" ];
    };
  };

  # Keeps the external monitors centered on top of the laptop screen
  systemd.user.services.arrange-monitors = {
    Unit = {
      Description = "Center external monitors on top of the laptop screen";
      PartOf = [ config.wayland.systemd.target ];
      After = [ config.wayland.systemd.target ];
    };
    Service = {
      ExecStart = "${arrangeMonitors}";
      Restart = "on-failure";
    };
    Install.WantedBy = [ config.wayland.systemd.target ];
  };
}
