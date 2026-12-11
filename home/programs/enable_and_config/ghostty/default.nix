{ pkgs, ... }:

{
  programs.ghostty = {
    enable = true;
    package = pkgs.ghostty;

    # 这里就是声明式的配置文件内容
    settings = {
      theme = "catppuccin-mocha";
      font-family = "JetBrainsMono Nerd Font";
      font-size = 13;
      window-decoration = false;
      cursor-style = "block";
      shell-integration = "fish";
      shell-integration-features = "ssh-env,ssh-terminfo";
      background-opacity = 0.1;
      # Ghostty 1.4 在 GTK 4.24 上使用原生模糊，半径 20 会向 KWin 提交模糊区域。
      background-blur = 20;

      # 背景
      custom-shader = "${./shaders/inverted_quadtree.glsl}";

      # 启用 GPU 硬件加速相关的特性
      font-thicken = true; # 字体加粗效果更自然
      # term = "ghostty";
    };

    systemd.enable = true;
  };
}
