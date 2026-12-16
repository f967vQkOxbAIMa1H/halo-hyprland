-- Host profile for halo (desktop).
local flags = {
  projector        = true,
  eq               = true,
  wallpaper_engine = true,  -- reserved, nothing in this repo reads it yet
  jbl              = true,
  boot_windows     = true,
  wazuh            = true,
  recording        = true, -- SUPER+F7 screen record, SUPER+F8 voiceover
  laptop           = false,
  nvidia           = false,
}

-- Settings read by helper scripts (empty weather_location = guess from IP)
local settings = {
  weather_location = "Fayetteville,AR",
}

hl.monitor({
  output   = "",
  mode     = "preferred",
  position = "auto",
  scale    = "auto",
})

-- explicit monitor order
hl.monitor({
  output   = "DP-3",
  mode     = "1920x1080@185",
  position = "0x0",
  scale    = "auto",
})

hl.monitor({
  output   = "HDMI-A-1",
  mode     = "1920x1080@144",
  position = "1920x0",
  scale    = "auto",
})
