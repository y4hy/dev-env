-- Sharp-edged, minimal telescope.
--
-- Square box-drawing borders (no rounded corners), the prompt/results/preview
-- panes joined into one frame via tee connectors, titles stripped, and border
-- colors linked to `Comment` so they stay pale and transparent like the
-- statusline (see lua/y4hy/statusline.lua).

-- { top, right, bottom, left, top-left, top-right, bottom-right, bottom-left }
local borderchars = {
    prompt = { "─", "│", "─", "│", "┌", "┐", "┤", "├" },
    results = { "─", "│", "─", "│", "├", "┤", "┘", "└" },
    preview = { "─", "│", "─", "│", "┌", "┐", "┘", "└" },
}

local function set_telescope_hl()
    for _, group in ipairs({
        "TelescopeNormal",
        "TelescopePromptNormal",
        "TelescopeResultsNormal",
        "TelescopePreviewNormal",
    }) do
        vim.api.nvim_set_hl(0, group, { bg = "none" })
    end

    for _, group in ipairs({
        "TelescopeBorder",
        "TelescopePromptBorder",
        "TelescopeResultsBorder",
        "TelescopePreviewBorder",
        "TelescopeTitle",
    }) do
        vim.api.nvim_set_hl(0, group, { link = "Comment" })
    end

    vim.api.nvim_set_hl(0, "TelescopeSelection", { link = "Visual" })
    vim.api.nvim_set_hl(0, "TelescopeMatching", { link = "Special" })
end

return {
    "nvim-telescope/telescope.nvim",
    dependencies = {
        "nvim-lua/plenary.nvim",
        {
            "nvim-telescope/telescope-fzf-native.nvim",
            build = "make",
        },
        "nvim-telescope/telescope-ui-select.nvim",
        "nvim-tree/nvim-web-devicons",
    },
    config = function()
        local telescope = require("telescope")
        local actions = require("telescope.actions")

        telescope.setup({
            defaults = {
                path_display = { "smart" },
                prompt_prefix = " › ",
                selection_caret = " ▌ ",
                entry_prefix = "   ",
                borderchars = borderchars,
                winblend = 0,
                -- results grow downward from a prompt pinned to the top
                sorting_strategy = "ascending",
                layout_strategy = "horizontal",
                layout_config = {
                    prompt_position = "top",
                    width = 0.86,
                    height = 0.8,
                    horizontal = { preview_width = 0.55 },
                },
                results_title = false,
                dynamic_preview_title = false,
                file_ignore_patterns = {
                    ".git/",
                    "node_modules/",
                    "target/",
                    "build/",
                },
                mappings = {
                    i = {
                        ["<C-k>"] = actions.move_selection_previous,
                        ["<C-j>"] = actions.move_selection_next,
                        ["<C-q>"] = actions.send_selected_to_qflist + actions.open_qflist,
                    },
                },
            },
            pickers = {
                find_files = {
                    hidden = true,
                },
                live_grep = {
                    additional_args = function()
                        return { "--hidden" }
                    end,
                },
            },
            extensions = {
                ["ui-select"] = {
                    require("telescope.themes").get_dropdown({
                        borderchars = {
                            prompt = { "─", "│", " ", "│", "┌", "┐", "│", "│" },
                            results = { "─", "│", "─", "│", "├", "┤", "┘", "└" },
                            preview = { "─", "│", "─", "│", "┌", "┐", "┘", "└" },
                        },
                    }),
                },
            },
        })

        telescope.load_extension("fzf")
        telescope.load_extension("ui-select")

        vim.api.nvim_create_autocmd("ColorScheme", {
            group = vim.api.nvim_create_augroup("MinimalTelescope", { clear = true }),
            callback = set_telescope_hl,
        })

        set_telescope_hl()

        local keymap = vim.keymap
        keymap.set("n", "<leader>ff", "<cmd>Telescope find_files<cr>", { desc = "Fuzzy find files in cwd" })
        keymap.set("n", "<leader>fg", "<cmd>Telescope live_grep<cr>", { desc = "Find string in cwd" })
        keymap.set("n", "<leader>fc", "<cmd>Telescope grep_string<cr>", { desc = "Find string under cursor" })
        keymap.set("n", "<leader>fb", "<cmd>Telescope buffers<cr>", { desc = "Find open buffers" })
    end,
}
