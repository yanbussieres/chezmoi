-- Keep only your personal keybinding overrides here. Add new bindings with
-- o.bind or replace defaults with o.rebind.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable all preinstalled app/webapp bindings, set:
--   omarchy_preinstalled_bindings = false

-- Add a new binding.
-- o.bind("SUPER + SHIFT + R", "SSH", "alacritty -e ssh your-server")

-- Change an existing binding. o.rebind takes the same arguments as o.bind.
-- This example replaces the default file manager with Flea.
-- o.rebind("SUPER + SHIFT + F", "File manager", { launch = "flea" })

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, { panel = "omarchy.emojis" })

-- Disable HEY calendar and email shortcuts.
-- Disable the Obsidian launcher shortcut.
hl.unbind("SUPER + SHIFT + O")

hl.unbind("SUPER + SHIFT + C")
hl.unbind("SUPER + SHIFT + E")
hl.unbind("SUPER + SHIFT + ALT + E")

-- Vim-style window focus and movement.
-- Relocate defaults that occupied J, K, and L.
o.bind("SUPER + ALT + J", "Toggle window split", hl.dsp.layout("togglesplit"))
o.bind("SUPER + ALT + H", "Keybindings", "omarchy-menu-keybindings")
o.bind("SUPER + SHIFT + ALT + L", "Cycle workspace layout", "omarchy-hyprland-workspace-layout-toggle")

for _, binding in ipairs({
  { key = "H", arrow = "LEFT", direction = "l", label = "left" },
  { key = "J", arrow = "DOWN", direction = "d", label = "down" },
  { key = "K", arrow = "UP", direction = "u", label = "up" },
  { key = "L", arrow = "RIGHT", direction = "r", label = "right" },
}) do
  hl.unbind("SUPER + " .. binding.arrow)
  hl.unbind("SUPER + SHIFT + " .. binding.arrow)
  o.rebind("SUPER + " .. binding.key, "Focus window " .. binding.label,
    hl.dsp.focus({ direction = binding.direction }))
  o.rebind("SUPER + SHIFT + " .. binding.key, "Swap window " .. binding.label,
    hl.dsp.window.swap({ direction = binding.direction }))
end
