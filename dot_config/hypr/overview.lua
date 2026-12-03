-- Pinned to Hyprland 0.56.2. Rebuild/review compatibility after upgrading.
local library = os.getenv("HOME") .. "/.local/lib/scrolloverview/scrolloverview.so"
local version_file = io.open(os.getenv("HOME") .. "/.local/lib/scrolloverview/hyprland-version", "r")
local built_for = version_file and version_file:read("*l")
if version_file then version_file:close() end
local version_pipe = io.popen("pacman -Q hyprland 2>/dev/null")
local installed = version_pipe and version_pipe:read("*l")
if version_pipe then version_pipe:close() end
-- Skip stale binaries after package upgrades.
if built_for ~= installed or not built_for then return end

hl.plugin.load(library)
if not hl.plugin.scrolloverview then return end

hl.config({ plugin = { scrolloverview = {
  scale = 0.5,
  workspace_gap = 100,
  layout = "vertical",
  blur = false,
  shadow = { enabled = false },
  cross_monitor_drag = false,
} } })

-- O for overview; keep existing Vim movement, grouping, and menu shortcuts.
o.bind("SUPER + ALT + O", "Toggle workspace overview", function()
  hl.plugin.scrolloverview.overview("toggle all")
end)
o.bind("SUPER + ALT + SHIFT + O", "Close workspace overview", function()
  hl.plugin.scrolloverview.overview("close all")
end)
