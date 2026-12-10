return {
  "lancekrogers/mermaider.nvim",
  ft = { "mmd", "mermaid", "markdown" },
  dependencies = {
    {
      "3rd/image.nvim",
      build = false,
      opts = {
        backend = "kitty",
        processor = "magick_cli",
        integrations = {
          -- Mermaid images are managed by mermaider.nvim. Markdown images are
          -- already handled by snacks.nvim in this configuration.
          markdown = { enabled = false },
        },
      },
    },
  },
  opts = {
    -- Keep Mermaid's npx installation separate from the shared npm cache.
    -- The plugin can otherwise race while updating the same _npx directory.
    mermaider_cmd = "npx --cache "
      .. vim.fn.shellescape(vim.fn.stdpath("cache") .. "/mermaider/npm")
      .. " -y -p @mermaid-js/mermaid-cli mmdc -i {{IN_FILE}} -o {{OUT_FILE}}.png -s 3",
    theme = "dark",
    -- mermaider.nvim builds a `sh -c` command without shell-escaping this
    -- option, so quote the value to keep `#` from starting a shell comment.
    background_color = "'#1e1e2e'",
    -- Chromium cannot use its sandbox on this system. This config is only
    -- applied to the local Mermaid preview process.
    mmdc_options = "--puppeteerConfigFile "
      .. vim.fn.shellescape(vim.fn.stdpath("config") .. "/mermaid-puppeteer.json"),
    auto_render = true,
    -- The plugin registers both BufEnter and BufWinEnter and can start two
    -- concurrent npx processes for one open. Render on save or on command.
    auto_render_on_open = false,
    auto_preview = true,
    inline_render = true,
    throttle_delay = 500,
  },
}
