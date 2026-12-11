{
  programs.lazygit = {
    enable = true;

    settings = {
      # Ghostty 用 Ctrl+Enter 切换全屏，Zellij 用 Ctrl+S 进入滚动模式。
      keybinding.universal.confirmInEditor = "<f2>";

      git = {
        overrideGpg = true;
      };

      gui = {
        showIcons = true;

        theme = {
          authorColors = {
            "x12w" = "#b4befe";
            "GitHub" = "#f9e2af";
            "Dependabot" = "#94e2d5";
          };
          activeBorderColor = [
            "#b4befe"
            "bold"
          ]; # Catppuccin Mocha 风格
          inactiveBorderColor = [ "#a6adc8" ];
          searchingActiveBorderColor = [ "#f9e2af" ];
        };
      };
    };
  };
}
