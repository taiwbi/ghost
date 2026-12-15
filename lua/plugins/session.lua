return {
  "stevearc/resession.nvim",
  lazy = true,
  opts = {
    options = {
      "binary",
      "bufhidden",
      "buflisted",
      "diff",
      "filetype",
      "modifiable",
      "previewwindow",
      "readonly",
      "scrollbind",
      "winfixheight",
      "winfixwidth",
    },
    buf_filter = function(bufnr) return require("util.buffer").is_valid(bufnr) end,
    tab_buf_filter = function(tabpage, bufnr) return vim.tbl_contains(vim.t[tabpage].bufs or {}, bufnr) end,
  },
  config = function(_, opts)
    local resession = require "resession"
    resession.setup(opts)

    local saved_cmdheight
    resession.add_hook("pre_load", function()
      saved_cmdheight = vim.o.cmdheight
      for _, win in ipairs(vim.api.nvim_list_wins()) do
        local buf = vim.api.nvim_win_get_buf(win)
        if vim.bo[buf].filetype == "snacks_dashboard" then
          -- Snacks restores this asynchronously when the dashboard closes, but
          -- Resession restores window heights synchronously during that gap.
          vim.o.laststatus = 3
          break
        end
      end
    end)

    resession.add_hook("post_load", function()
      -- Resession scales saved window heights by `lines / saved_height`, which
      -- also scales the 1-line statusline. When restoring a session saved in a
      -- shorter terminal into a taller one, `nvim_win_set_height` can leave
      -- leftover rows below the statusline, causing Neovim to grow `cmdheight`.
      if saved_cmdheight ~= nil and vim.o.cmdheight ~= saved_cmdheight then vim.o.cmdheight = saved_cmdheight end
      saved_cmdheight = nil
    end)

    vim.api.nvim_create_autocmd("VimLeavePre", {
      group = vim.api.nvim_create_augroup("user_resession_autosave", { clear = true }),
      callback = function()
        local has_real = false
        for _, b in ipairs(vim.api.nvim_list_bufs()) do
          if require("util.buffer").is_valid(b) and vim.api.nvim_buf_get_name(b) ~= "" then
            has_real = true
            break
          end
        end
        if has_real then resession.save("Last Session", { notify = false }) end
        resession.save(vim.fn.getcwd(), { dir = "dirsession", notify = false })
      end,
    })
  end,
}
