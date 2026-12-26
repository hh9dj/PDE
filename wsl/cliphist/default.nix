{
  services.cliphist = {
    enable = true;
    systemdTargets = [ "default.target" ];
  };
  systemd.user.services.cliphist.Service = {
    Environment = [
      "WAYLAND_DISPLAY=wayland-0"
      "XDG_RUNTIME_DIR=/mnt/wslg/runtime-dir"
    ];
    RestartSec = 2;
  };
  systemd.user.services.cliphist-images.Service = {
    Environment = [
      "WAYLAND_DISPLAY=wayland-0"
      "XDG_RUNTIME_DIR=/mnt/wslg/runtime-dir"
    ];
    RestartSec = 2;
  };
}
