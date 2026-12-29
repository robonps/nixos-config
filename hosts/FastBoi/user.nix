{pkgs, lib, ...}: let
  # Use the existing SDK server rather than detecting/initialising hardware a
  # second time with the GUI's separate ASRock channel-swap settings.
  openrgb-client = pkgs.writeShellScriptBin "openrgb" ''
    if [ "$#" -eq 0 ]; then
      set -- --gui
    fi
    exec ${pkgs.openrgb}/bin/openrgb --client 127.0.0.1:6742 --nodetect "$@"
  '';
  toggle-birghtness = pkgs.writeShellScriptBin "toggle-brightness" (builtins.readFile ./toggle-brightness.sh);
  toggle-microphone = pkgs.writeShellApplication {
    name = "toggle-microphone";
    runtimeInputs = [pkgs.wireplumber pkgs.libnotify];
    text = ''
      wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
      state=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@)
      if [[ "$state" == *"[MUTED]"* ]]; then
        message="Microphone muted"
        icon="microphone-sensitivity-muted-symbolic"
      else
        message="Microphone unmuted"
        icon="audio-input-microphone-symbolic"
      fi
      notify-send --app-name="Microphone" --icon="$icon" --expire-time=2000 \
        --hint=string:x-canonical-private-synchronous:microphone-mute \
        --hint=boolean:transient:true "$message"
    '';
  };
in {
  imports = [
    ../../common/user.nix
    ../../modules/hyprland/user.nix
    ../../modules/gaming/user.nix
    ../../modules/DAW/user.nix            # Bitwig Studio and Decent Sampler for music production
    ../../modules/ai/user.nix             # AI tools
    ../../modules/codex/user.nix          # Codex and executable reverse engineering
    ../../modules/video-editing/user.nix  # Video editing tools
  ];

  home.sessionVariables = {
    LIBVA_DRIVER_NAME = "radeonsi";
  };

  custom.wallpaper.addons.wallpaperEngine = {
    enable = true;
    enableWeb = false;
  };

  home.packages = [
    openrgb-client
    toggle-birghtness
    toggle-microphone

    pkgs.obs-studio
  ];

  # Follow Matugen's primary colour with a vibrant, static motherboard tint.
  xdg.configFile."openrgb/matugen.json".text = builtins.toJSON {
    device = "ASRock B850M-X WiFi R2.0";
    channel_order = "GRB"; # Matches the server's pinned ASRock RGSwap settings.
    intensity = 28; # Percentage of each RGB channel, independent of mode brightness.
    saturation = 155; # Boost the pastel palette for richer case lighting.
    transition_ms = 800; # Fade duration; 0 applies the colour immediately.
    brightness_command = ["${toggle-birghtness}/bin/toggle-brightness" "--status"]; # Read-only mode check at login.
  };

  xdg.desktopEntries."org.openrgb.OpenRGB" = {
    name = "OpenRGB";
    genericName = "RGB lighting control";
    exec = "${openrgb-client}/bin/openrgb --gui";
    icon = "OpenRGB";
    terminal = false;
    categories = [ "Utility" ];
  };

  xdg.configFile."waybar/config.jsonc".source = lib.mkForce (
    pkgs.writeText "fastboi-waybar-config.jsonc" (
      lib.replaceStrings [ ''"pulseaudio",'' ''"backlight",'' ] [ "" "" ]
        (builtins.readFile ../../modules/hyprland/modules/waybar/config.jsonc)
    )
  );

  xdg.configFile."swaync/config.json".source = lib.mkForce (let
    shared = builtins.fromJSON (builtins.readFile ../../modules/hyprland/modules/swaync/config.json);
  in pkgs.writeText "fastboi-swaync-config.json" (builtins.toJSON (shared // {
    widgets = lib.remove "backlight" shared.widgets;
  })));

  wayland.windowManager.hyprland.extraLuaFiles."hosts.fastboi" = {
    content = ./hyprland.lua;
    # Imported explicitly below, after the shared configuration.
    autoLoad = false;
  };
  wayland.windowManager.hyprland.extraConfig = lib.mkAfter ''
    require("hosts.fastboi")
  '';
}
