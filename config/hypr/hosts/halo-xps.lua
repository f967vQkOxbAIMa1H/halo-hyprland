-- Host profile for halo-xps (Dell XPS 13 9350 laptop, Intel Arc 130V/140V, 2880x1800 13" panel).
local flags = {
  projector        = false,
  eq               = false,
  wallpaper_engine = false, -- reserved, nothing in this repo reads it yet
  jbl              = false,
  boot_windows     = false,
  wazuh            = false,
  recording        = false, -- SUPER+F7 screen record, SUPER+F8 voiceover
  laptop           = true,
  nvidia           = false,
}

-- Settings read by helper scripts (empty weather_location = guess from IP)
local settings = {
  weather_location = "Fayetteville,AR",
}

-- Fallback for any external monitor you plug in
hl.monitor({
  output   = "",
  mode     = "preferred",
  position = "auto",
  scale    = "auto",
})

-- Built-in panel. Scale 2 = same sharpness/size as GNOME now; try 1.6 for more space.
hl.monitor({
  output   = "eDP-1",
  mode     = "2880x1800@60",
  position = "0x0",
  scale    = "2",
})
