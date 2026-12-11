{ lib, pkgs, ... }:

let
  map = key: action: desc: {
    inherit key action;
    mode = "n";
    options = {
      inherit desc;
      silent = true;
    };
  };
in
{
  plugins.gitsigns.enable = true;
  plugins.codediff.enable = true;
  # Nix 商店只读。CodeDiff 找不到原生 watcher 时用内置轮询刷新差异。
  env.CODEDIFF_WATCHER_NO_AUTO_INSTALL = "1";

  keymaps = [
    (map "<leader>gg" {
      __raw = ''
        function()
          local root = vim.fs.root(0, ".git")
          if not root then
            vim.notify("当前文件不在 Git 仓库中")
            return
          end
          local terminals = require("toggleterm.terminal")
          local cmd = "${lib.getExe pkgs.lazygit}"
          for _, term in ipairs(terminals.get_all(true)) do
            if term.cmd == cmd and term.dir == root then
              term:toggle()
              return
            end
          end
          terminals.Terminal:new({
            cmd = cmd,
            dir = root,
            direction = "float",
            hidden = true,
            on_open = function(term)
              -- Lazygit 用 Esc 返回上一层。
              vim.keymap.set("t", "<Esc>", "<Esc>", { buffer = term.bufnr })
            end,
          }):open()
        end
      '';
    } "打开当前仓库的 Lazygit")
    (map "]h" "<cmd>Gitsigns nav_hunk next<CR>" "下一处 Git 改动")
    (map "[h" "<cmd>Gitsigns nav_hunk prev<CR>" "上一处 Git 改动")
    (map "<leader>gp" "<cmd>Gitsigns preview_hunk<CR>" "预览当前改动块")
    (map "<leader>gs" "<cmd>Gitsigns stage_hunk<CR>" "暂存当前改动块或撤销暂存")
    {
      mode = "x";
      key = "<leader>gs";
      action = ":Gitsigns stage_hunk<CR>";
      options = {
        desc = "暂存选中行或撤销暂存";
        silent = true;
      };
    }
    (map "<leader>gb" "<cmd>Gitsigns blame_line<CR>" "查看当前行的提交")
    (map "<leader>gd" "<cmd>CodeDiff<CR>" "审阅工作区和暂存区的差异")
    (map "<leader>gf" "<cmd>CodeDiff history %<CR>" "查看当前文件的提交历史")
  ];
}
