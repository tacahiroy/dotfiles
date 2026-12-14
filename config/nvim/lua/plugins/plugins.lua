return {
  { "catppuccin/nvim", name = "catppuccin", priority = 1000 },

  {
      "mason-org/mason-lspconfig.nvim",
      opts = {},
      dependencies = {
          { "mason-org/mason.nvim", opts = {} },
          "neovim/nvim-lspconfig",
      },
      opts = {
        handlers = {
          -- default handler for all installed servers
          function(server_name)
            require("lspconfig")[server_name].setup({})
          end,
          -- ansiblels needs to know which files are Ansible (not plain YAML)
          ansiblels = function()
            require("lspconfig").ansiblels.setup({
              filetypes = { "yaml.ansible" },
              settings = {
                ansible = {
                  ansible = { path = "ansible" },
                  executionEnvironment = { enabled = false },
                  python = { interpreterPath = "python3" },
                  validation = { enabled = true, lint = { enabled = true } },
                },
              },
            })
          end,
        },
      },
  },

  {
    'tpope/vim-commentary',
  },

  {
    'tpope/vim-surround',
  },

  { 'godlygeek/tabular',  cmd = { 'Tabularize' } },

	{ 'martinda/Jenkinsfile-vim-syntax' },
}
