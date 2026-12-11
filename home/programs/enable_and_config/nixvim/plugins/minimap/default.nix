{ pkgs, ... }:

let
  version = "3.16.0";
in
{
  extraPlugins = [
    (pkgs.vimUtils.buildVimPlugin {
      pname = "neominimap.nvim";
      inherit version;
      src = pkgs.fetchFromGitHub {
        owner = "Isrothy";
        repo = "neominimap.nvim";
        tag = "v${version}";
        hash = "sha256-EcV/mdleyopQsJ/t/Whl6Yf/2ORb9rnhHuc2Ue1E1Bw=";
      };
      # 修复首次点击被光标同步覆盖，以及关闭最后一个分屏时强制退出的问题。
      patches = [ ./split-navigation.patch ];
    })
  ];

  globals.neominimap = {
    auto_enable = false;
    layout = "split";
    split = {
      minimap_width = 26;
      fix_width = true;
      close_if_last_window = true;
      persist = false;
    };
    x_multiplier = 2;
    current_line_position = "percent";
    git.mode = "icon";
    diagnostic.mode = "icon";
    winopt.__raw = ''
      function(opt)
        opt.statusline = " 小地图"
      end
    '';
  };

  highlight.NeominimapBackground.link = "NormalFloat";

  autoCmd = [
    {
      event = [
        "VimEnter"
        "TabNewEntered"
      ];
      command = "Neominimap TabDisable";
      desc = "新标签页默认收起代码小地图";
    }
  ];

  keymaps = [
    {
      mode = "n";
      key = "<leader>w";
      action = "<cmd>Neominimap Enable<CR><cmd>Neominimap TabToggle<CR>";
      options.desc = "切换当前标签页的代码小地图";
    }
  ];
}
