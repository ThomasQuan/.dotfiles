local M = {}

-- Soshoku: ink on paper for day and night reading.
-- Palette and ports: https://github.com/ThomasQuan/Soshoku (docs/soshoku-washi.md)
--   washi: warm parchment for daylight
--   sumi:  ash-gray paper for a dim room
--   ryu:   Kanagawa Dragon grounds with Soshoku ink
local FLAVOR = "ryu"

local flavors = {
    washi = {
        ground = "#DFD3BA", -- Soshoku: editor ground
        chrome = "#D5C8AB", -- Usukō: tabs, chrome
        menu = "#E8DEC8",  -- Soshoku: menus and popovers
        ink = "#2C2825",   -- Sumi-iro: body text
        muted = "#554D43", -- Hai-iro: comments, muted text
        ash = "#6F675A",   -- Usuzumi: line numbers
        selection = "#CDB682", -- Kuchinashi
        accent = "#913F2F", -- Bengara: cursor, links, active tab
        border = "#C4B796",
        -- black, red, green, yellow, blue, magenta, cyan, white
        ansi = { "#2C2825", "#913F2F", "#425F2D", "#7F5110", "#2F5278", "#7A4A6E", "#2F5E54", "#6F675A" },
        brights = { "#554D43", "#A83A2C", "#52743A", "#8F6220", "#3F6A97", "#8E5A82", "#3B7268", "#2C2825" },
    },
    sumi = {
        ground = "#BDBAB3", -- ash-gray paper
        chrome = "#B4B1AA",
        menu = "#C6C3BC",
        ink = "#1F1D1B",   -- Sumi-iro, deepened for the darker page
        muted = "#3D3B38", -- Hai-iro
        ash = "#55524E",   -- Usuzumi
        selection = "#CAB98F", -- Kuchinashi, same luminance as the page
        accent = "#6D3C33", -- Bengara
        border = "#9B9891",
        ansi = { "#1F1D1B", "#6D3C33", "#3D4E32", "#61431A", "#334B65", "#5D4056", "#314F49", "#55524E" },
        brights = { "#3D3B38", "#84493E", "#4A5F3D", "#714F1E", "#38526F", "#724E69", "#3B6058", "#464441" },
    },
    ryu = {
        ground = "#181616", -- Kanagawa Dragon ground
        chrome = "#12120f",
        menu = "#1d1c19",
        ink = "#E6E1D6",   -- Soshoku body text
        muted = "#9A948C", -- Hai-iro
        ash = "#807870",   -- Usuzumi
        selection = "#393836", -- Kuchinashi
        accent = "#F66151", -- Bengara: cursor, links, active tab
        border = "#393836",
        ansi = { "#0d0c0c", "#c4746e", "#8a9a7b", "#c4b28a", "#8ba4b0", "#a292a3", "#8ea4a2", "#c5c9c5" },
        brights = { "#a6a69c", "#e46876", "#87a987", "#e6c384", "#7fb4ca", "#938aa9", "#7aa89f", "#c5c9c5" },
    },
}
local p = flavors[FLAVOR]

M.apply_to_config = function(c)
    c.colors = {
        foreground = p.ink,
        background = p.ground,
        cursor_bg = p.accent,
        cursor_border = p.accent,
        cursor_fg = p.menu,
        selection_bg = p.selection,
        selection_fg = p.ink,
        scrollbar_thumb = p.border,
        split = p.border,
        visual_bell = p.selection,
        compose_cursor = p.accent,
        ansi = p.ansi,
        brights = p.brights,
        tab_bar = {
            background = p.chrome,
            active_tab = {
                fg_color = p.accent,
                bg_color = p.chrome,
            },
            inactive_tab = {
                fg_color = p.ash,
                bg_color = p.chrome,
            },
            inactive_tab_hover = {
                fg_color = p.ink,
                bg_color = p.chrome,
            },
            new_tab = {
                fg_color = p.ash,
                bg_color = p.chrome,
            },
            new_tab_hover = {
                fg_color = p.ink,
                bg_color = p.chrome,
            },
        },
    }
    c.command_palette_bg_color = p.menu
    c.command_palette_fg_color = p.ink
    c.char_select_bg_color = p.menu
    c.char_select_fg_color = p.ink
    c.inactive_pane_hsb = { saturation = 0.95, brightness = 0.99 }
    c.window_padding = { left = "1cell", right = "1cell", top = 0, bottom = "1cell" }
    c.window_decorations = "RESIZE"
    c.show_new_tab_button_in_tab_bar = false
end

return M
