return {
  "github/copilot.vim",
  event = "InsertEnter",
  init = function()
    -- Disable default <Tab> mapping so it doesn't conflict with blink.cmp / completion menus
    vim.g.copilot_no_tab_map = true
  end,
  config = function()
    local keymap = vim.keymap.set
    local opts = { silent = true }

    -- Accept suggestion with Alt+l
    keymap("i", "<M-l>", 'copilot#Accept("\\<CR>")', {
      expr = true,
      replace_keycodes = false,
      silent = true,
      desc = "Copilot Accept",
    })

    -- Dismiss/decline suggestion with Alt+x
    keymap("i", "<M-x>", "<Plug>(copilot-dismiss)", opts)

    -- Cycle to next and previous suggestions with Alt+] and Alt+[
    keymap("i", "<M-]>", "<Plug>(copilot-next)", opts)
    keymap("i", "<M-[>", "<Plug>(copilot-previous)", opts)
  end,
}
