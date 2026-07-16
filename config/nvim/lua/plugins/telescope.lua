return {
    'nvim-telescope/telescope.nvim', version = '*',
    config = function()
        extensions = {
            fzy_native = {
                override_generic_sorter = false,
                override_file_sorter = true,
            }
        }
    end,

    dependencies = {
        'nvim-lua/plenary.nvim',
        -- optional but recommended
        {
            'nvim-telescope/telescope-fzy-native.nvim',
            config = function()
                require("telescope").load_extension "fzy_native"
            end,
        },
        {
            "nvim-telescope/telescope-frecency.nvim",
            -- install the latest stable version
            version = "*",
            config = function()
                require("telescope").load_extension "frecency"
            end,
        }
    }
}
