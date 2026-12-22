{
  hosts,
  lib,
  pkgs,
  ...
}:

let
  # Select just the desktop preferences and packages. Importing y's entire
  # module would also grant z access and run laptop-only activation scripts.
  laptop = import ../../users/dp/darwin.nix { inherit hosts lib; };
in
{
  imports = [ ./btop.nix ];

  # Determinate Nix owns the daemon on a, as on y.
  nix.enable = false;
  users.users.dp.home = "/Users/dp";
  networking = {
    hostName = "a";
    computerName = "a";
    localHostName = "a";
  };

  # Keep the mini reachable when its monitor sleeps. macOS still manages
  # Remote Login, its existing host keys, Screen Sharing and FileVault.
  power.sleep.computer = "never";

  # Keys only: the Macs' SSH servers also listen outside the tailnet.
  services.openssh = {
    hostKeys = [ ];
    extraConfig = ''
      PasswordAuthentication no
      KbdInteractiveAuthentication no
    '';
  };

  system = {
    stateVersion = 6;
    primaryUser = "dp";

    # y's declared settings plus the desktop preferences observed on y.
    defaults = lib.recursiveUpdate laptop.system.defaults {
      NSGlobalDomain = {
        AppleInterfaceStyleSwitchesAutomatically = false;
        AppleSpacesSwitchOnActivate = true;
        ApplePressAndHoldEnabled = false;
        AppleKeyboardUIMode = 2;
        NSAutomaticCapitalizationEnabled = true;
        NSAutomaticPeriodSubstitutionEnabled = true;
        "com.apple.keyboard.fnState" = true;
        "com.apple.springing.enabled" = true;
        "com.apple.springing.delay" = 0.5;
        "com.apple.trackpad.scaling" = 2.0;
        "com.apple.trackpad.forceClick" = false;
      };
      ".GlobalPreferences"."com.apple.mouse.scaling" = 0.875;
      # Only selected user preferences. Keep wallpaper, per-display data,
      # Apple Account, security settings and custom key mappings local.
      CustomUserPreferences = {
        NSGlobalDomain = {
          NSGlassTintAmount = 0.547379;
          AppleMiniaturizeOnDoubleClick = false;
          "com.apple.mouse.linear" = true;
          "com.apple.mouse.doubleClickThreshold" = 1.4;
          "com.apple.scrollwheel.scaling" = 0.5;
          "com.apple.sound.uiaudio.enabled" = 0;
        };
        "com.apple.finder" = {
          ShowSidebar = true;
          FXArrangeGroupViewBy = "Name";
          DesktopViewSettings.IconViewSettings = {
            iconSize = 64.0;
            gridSpacing = 54.0;
            textSize = 12.0;
            arrangeBy = "none";
            labelOnBottom = true;
            showIconPreview = true;
            showItemInfo = false;
            viewOptionsVersion = 1;
          };
        };
      };
      spaces.spans-displays = false;
      WindowManager = {
        GloballyEnabled = false;
        AutoHide = true;
        AppWindowGroupingBehavior = true;
        HideDesktop = true;
        StandardHideWidgets = true;
        StageManagerHideWidgets = true;
        EnableTiledWindowMargins = false;
        EnableTilingByEdgeDrag = false;
      };
      magicmouse.MouseButtonMode = "OneButton";
      trackpad = {
        DragLock = false;
        Dragging = false;
        FirstClickThreshold = 0;
        SecondClickThreshold = 0;
        TrackpadFourFingerHorizSwipeGesture = 2;
        TrackpadFourFingerPinchGesture = 2;
        TrackpadFourFingerVertSwipeGesture = 2;
        TrackpadMomentumScroll = true;
        TrackpadPinch = true;
        TrackpadRotate = true;
        TrackpadThreeFingerTapGesture = 2;
        TrackpadThreeFingerHorizSwipeGesture = 2;
        TrackpadThreeFingerVertSwipeGesture = 0;
        TrackpadTwoFingerDoubleTapGesture = true;
        TrackpadTwoFingerFromRightEdgeSwipeGesture = 3;
        TrackpadRightClick = true;
        TrackpadThreeFingerDrag = false;
      };
      menuExtraClock = {
        IsAnalog = false;
        ShowAMPM = true;
        Show24Hour = false;
        ShowDate = 0;
        ShowDayOfWeek = true;
        ShowSeconds = true;
      };
      finder = {
        FXPreferredViewStyle = "icnv";
        ShowExternalHardDrivesOnDesktop = true;
        ShowHardDrivesOnDesktop = false;
        ShowRemovableMediaOnDesktop = true;
      };
      dock = {
        orientation = "bottom";
        show-process-indicators = true;
        showhidden = false;
        static-only = false;
        tilesize = 62;
        magnification = true;
        largesize = 67;
        mineffect = "genie";
        launchanim = false;
        minimize-to-application = false;
        mru-spaces = false;
        showMissionControlGestureEnabled = true;
        wvous-tl-corner = 1;
        wvous-bl-corner = 1;
        wvous-br-corner = 1;
        # y has no folder stack beside the Trash.
        persistent-others = [ ];
        persistent-apps = [
          "/Applications/Fastmail.app"
          "/Applications/Helium.app"
          "/Applications/Rex.app"
          "/Applications/ChatGPT.app"
          "/Applications/Slack.app"
          "/Applications/Discord.app"
          "/System/Applications/Messages.app"
          "/Applications/Spotify.app"
        ];
      };
    };
  };

  # Keep the laptop's cask list as the source of truth. On the mini leave
  # independently installed apps alone when switching generations.
  homebrew = {
    enable = true;
    onActivation.cleanup = "none";
    inherit (laptop.homebrew) taps;
    # Homebrew disabled new Sioyek installs. Keep the existing copy on y.
    casks = builtins.filter (cask: cask != "sioyek") laptop.homebrew.casks ++ [
      "caldigit-docking-utility"
      "gitbutler"
      "github-copilot-app"
      "ladybird"
      "rex-app"
    ];
  };

  environment = {
    inherit (laptop.environment) systemPath;
    systemPackages = [
      pkgs.mas # App Store sign-in happens after activation.
      pkgs.sioyek # Nix provides both the native macOS app and the CLI.
    ];
  };
}
