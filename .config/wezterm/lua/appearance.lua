local M = {}

-- Soshoku Washi (light): warm parchment and sumi ink
local p = {
  bg = "#E8DEC8",
  panel = "#DFD3BA",
  elevated = "#EEE6D3",
  selection = "#D8C39E",
  border = "#C4B796",
  fg = "#2C2825",
  muted = "#5F574D",
  subtle = "#7A7164",
  accent = "#9E4737",
}

M.apply_to_config = function(c)
  local ansi = { "#2C2825", "#9E4737", "#4C6A3A", "#7F5110", "#2F5278", "#7A4A6E", "#35665C", "#7A7164" }
  local brights = { "#5F574D", "#B5503E", "#5F8046", "#9A7424", "#3F6A97", "#8E5A82", "#46786D", "#5A5148" }

  c.colors = {
    foreground = p.fg,
    background = p.bg,
    cursor_bg = p.accent,
    cursor_border = p.accent,
    cursor_fg = p.elevated,
    selection_bg = p.selection,
    selection_fg = p.fg,
    scrollbar_thumb = p.border,
    split = p.border,
    visual_bell = p.selection,
    compose_cursor = p.accent,
    ansi = ansi,
    brights = brights,
    tab_bar = {
      background = p.panel,
      active_tab = {
        fg_color = p.accent,
        bg_color = p.panel,
      },
      inactive_tab = {
        fg_color = p.subtle,
        bg_color = p.panel,
      },
      inactive_tab_hover = {
        fg_color = p.fg,
        bg_color = p.panel,
      },
      new_tab = {
        fg_color = p.subtle,
        bg_color = p.panel,
      },
      new_tab_hover = {
        fg_color = p.fg,
        bg_color = p.panel,
      },
    },
  }
  c.command_palette_bg_color = p.elevated
  c.command_palette_fg_color = p.fg
  c.char_select_bg_color = p.elevated
  c.char_select_fg_color = p.fg
  c.inactive_pane_hsb = { saturation = 0.9, brightness = 0.97 }
  c.window_padding = { left = "1cell", right = "1cell", top = 0, bottom = "1cell" }
  c.window_decorations = "RESIZE"
  c.show_new_tab_button_in_tab_bar = false
end

return M
