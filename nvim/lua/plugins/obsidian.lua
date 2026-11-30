return {
  "obsidian-nvim/obsidian.nvim",
  version = "*",
  ft = "markdown",
  cmd = { "Obsidian" },
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-telescope/telescope.nvim",
  },
  keys = {
    { "<leader>oo", "<cmd>Obsidian quick_switch<cr>", desc = "Obsidian: ノート切替" },
    { "<leader>on", "<cmd>Obsidian new<cr>",          desc = "Obsidian: 新規ノート" },
    { "<leader>od", "<cmd>Obsidian today<cr>",        desc = "Obsidian: 今日の日次ノート" },
    { "<leader>oy", "<cmd>Obsidian yesterday<cr>",    desc = "Obsidian: 昨日の日次ノート" },
    { "<leader>os", "<cmd>Obsidian search<cr>",       desc = "Obsidian: vault全文検索" },
    { "<leader>ob", "<cmd>Obsidian backlinks<cr>",    desc = "Obsidian: バックリンク" },
    { "<leader>ot", "<cmd>Obsidian tags<cr>",         desc = "Obsidian: タグ一覧" },
    { "<leader>ol", "<cmd>Obsidian links<cr>",        desc = "Obsidian: ノート内リンク" },
  },
  ---@module 'obsidian'
  ---@type obsidian.config
  opts = {
    -- 新コマンド構文（:Obsidian <sub>）を使う。4.0 で旧構文は削除予定
    legacy_commands = false,

    workspaces = {
      { name = "life", path = "~/vault" },
    },

    -- 日次ノートは daily/ に YYYY-MM-DD.md で作成（templates/daily.md を適用）
    daily_notes = {
      folder = "daily",
      date_format = "%Y-%m-%d",
      default_tags = { "daily" },
      template = "daily.md",
    },

    -- テンプレート（{{date}} / {{time}} が展開される）
    templates = {
      folder = "templates",
      date_format = "%Y-%m-%d",
      time_format = "%H:%M",
    },

    -- 補完は組み込みLSP(obsidian-ls)が提供 → blink が lsp ソースで自動的に拾う
    -- （completion = {...} 指定は 4.0 で廃止予定なので置かない）

    -- 検索・ピッカーは telescope
    picker = {
      name = "telescope.nvim",
    },

    -- ファイル名はタイトルそのまま（空白だけ - に。日本語はそのまま保持）
    note_id_func = function(title)
      if title ~= nil and title ~= "" then
        return (title:gsub("%s+", "-"))
      end
      return tostring(os.time())
    end,

    -- 新規ノートは inbox/ にまとめて作る（後から各フォルダへ振り分け）
    notes_subdir = "inbox",
    new_notes_location = "notes_subdir",
  },
}
