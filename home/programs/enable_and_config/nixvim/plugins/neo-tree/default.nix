{
  plugins.neo-tree = {
    enable = true;

    settings = {
      enable_git_status = true;
      enable_diagnostics = true;
      close_if_last_window = true;

      window = {
        width = 30;
        position = "left";

        mappings = {
          "v" = "open_vsplit";
          "s" = "open_split";
          "t" = "open_tabnew";
        };
      };

      filesystem = {
        bind_to_cwd = true;
        follow_current_file = {
          enabled = true;
        };
        filtered_items = {
          visible = true;
          hide_dotfiles = false;
        };
      };
    };
  };
}
