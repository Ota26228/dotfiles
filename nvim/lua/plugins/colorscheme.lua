return {
  {
    "sainnhe/everforest",
    lazy = false,
    priority = 1000,
    config = function()
      -- soft = 最も低コントラストで目に優しい背景
      vim.g.everforest_background = "soft"
      vim.g.everforest_enable_italic = 1
      -- 背景はターミナルのまま（透過オン）
      vim.g.everforest_transparent_background = 1
      vim.g.everforest_better_performance = 1
      vim.g.everforest_diagnostic_text_highlight = 1
      vim.g.everforest_diagnostic_virtual_text = "colored"
      vim.g.everforest_current_word = "underline"
      vim.cmd.colorscheme("everforest")
    end,
  },
}
