{ pkgs, ... }:

{
  imports = [
    # Include the results of the hardware scan.

    ./programs/enable_only
    ./programs/enable_and_config

    ./services/enable_only
    ./services/enable_and_config

    ./fonts

    ./hardware/nvidia
    ./hardware/firmware
    ./hardware/network
    ./hardware/bluetooth

    ./boot

    ./users/x12w

    ./i18n

    ./scripts/snap_check
    ./scripts/proxy-switch

    ./nix
  ];

  # time zone.
  time.timeZone = "Asia/Shanghai";

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # 锁定的 Zotero 10.0.9 仍依赖这个已停止安全维护的 Firefox ESR。
  nixpkgs.config.permittedInsecurePackages = [
    "firefox-esr-140-bin-unwrapped-140.17.0esr"
  ];

  # 配置固定路径映射
  environment.etc = {
    "jdk8".source = pkgs.jdk8;
    "jdk17".source = pkgs.jdk17;
    "jdk21".source = pkgs.jdk21;
  };

  # 环境变量
  environment.variables = {
    TMUX_TMPDIR = "/tmp";
  };

  system.stateVersion = "26.05";

  # 2026-10-01: RAM and the 32 GiB swap filled while Java and training
  # workers ran together. oomd was running but did not monitor app.slice.
  # Monitor applications separately so the desktop session stays responsive.
  systemd.oomd.enable = true;
  systemd.user.slices.app.sliceConfig = {
    ManagedOOMMemoryPressure = "kill";
    ManagedOOMMemoryPressureLimit = "60%";
  };

}
