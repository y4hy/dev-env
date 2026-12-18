-- Keep the file-type glyphs but drop their per-filetype colours: every icon
-- is drawn with the single neutral `DevIconDefault` highlight instead.
return {
    "nvim-tree/nvim-web-devicons",
    lazy = true,
    opts = {
        color_icons = false,
    },
}
