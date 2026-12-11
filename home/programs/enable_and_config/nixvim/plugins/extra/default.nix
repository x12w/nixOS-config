{ pkgs, ... }:

{
  extraPlugins = with pkgs.vimPlugins; [
    flatten-nvim
    nvim-surround
  ];

  extraConfigLua = ''
    -- 单独的编辑标签允许 Git 用 :wq 结束提交说明，同时保留原编辑会话。
    local terminals = require("toggleterm.terminal")
    require("flatten").setup({
      window = { open = "tab" },
      hooks = {
        guest_data = function() return {} end,
        pre_open = function(ctx)
          if ctx.data then ctx.data.terminal = terminals.get_focused_id() end
        end,
        block_end = function(ctx)
          local id = ctx.data and ctx.data.terminal
          if not id then return end
          vim.schedule(function()
            local term = terminals.get(id, true)
            if not term then return end
            if term:is_open() then term:focus() else term:open() end
          end)
        end,
      }
    })

    require("nvim-surround").setup({})
  '';
}
