-- Default host profile. Used when hosts/<hostname>.lua does not exist.
-- install.sh copies this file to hosts/<your-hostname>.lua the first time you run it.
--
-- Feature flags: one "name = true/false" per line. hyprland.lua and the helper
-- scripts (bin/halo-feature) read them, so keep that one-per-line format.
local flags = {
  projector        = false, -- SUPER+F9 projector shader + projector monitor rule
  eq               = false, -- PipeWire equalizer + EQ panel (needs a sink name in config/pipewire)
  wallpaper_engine = false, -- reserved, nothing in this repo reads it yet
  jbl              = false, -- Bluetooth speaker quick commands
  boot_windows     = false, -- efibootmgr "boot Windows" quick commands
  wazuh            = false, -- Wazuh lab start/stop quick commands
  recording        = false, -- SUPER+F7 screen record, SUPER+F8 voiceover
  laptop           = false, -- touchpad settings, plus battery and backlight modules in Waybar
  nvidia           = false, -- NVIDIA environment variables for Wayland
}

-- Settings read by helper scripts (empty weather_location = guess from IP)
local settings = {
  weather_location = "",
}

-- Monitors. One rule per output; see https://wiki.hypr.land/configuring/core/monitors/
-- Run "hyprctl monitors" to list output names. An empty output is the fallback rule.
hl.monitor({
  output   = "",
  mode     = "preferred",
  position = "auto",
  scale    = "auto",
})
