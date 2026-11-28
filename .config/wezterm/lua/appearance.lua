local M = {}

-- Soshoku Washi (light): warm parchment and sumi ink.
-- Palette: docs/soshoku-washi.md
local p = {
  ground = "#DFD3BA", -- Soshoku: editor ground
  chrome = "#D5C8AB", -- Usukō: tabs, chrome
  menu = "#E8DEC8", -- Soshoku: menus and popovers
  ink = "#2C2825", -- Sumi-iro: body text
  muted = "#554D43", -- Hai-iro: comments, muted text
  ash = "#6F675A", -- Hai-iro: line numbers
  selection = "#CDB682", -- Kuchinashi
  accent = "#913F2F", -- Bengara: cursor, links, active tab
  border = "#C4B796",
  indigo = "#2F5278", -- Ai: functions
  verdigris = "#2F5E54", -- Rokushō: types
  pine = "#425F2D", -- Matsuba: strings
  ochre = "#7F5110", -- Kuchiba: numbers
  plum = "#7A4A6E", -- Kakitsubata: escapes
}

M.apply_to_config = function(c)
  local ansi = {
    p.ink,
    p.accent,
    p.pine,
    p.ochre,
    p.indigo,
    p.plum,
    p.verdigris,
    p.ash,
  }
  local brights = {
    p.muted,
    "#A83A2C",
    "#52743A",
    "#8F6220",
    "#3F6A97",
    "#8E5A82",
    "#3B7268",
    p.ink,
  }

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
    ansi = ansi,
    brights = brights,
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
