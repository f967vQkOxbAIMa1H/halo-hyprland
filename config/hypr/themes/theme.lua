local env = {
    "HYPRCURSOR_THEME,HaloCircle",
    "HYPRCURSOR_SIZE,24",
    "XCURSOR_THEME,HaloCircle",
    "XCURSOR_SIZE,24",
    "QT_CURSOR_THEME,HaloCircle",
    "QT_CURSOR_SIZE,24",
}

for _, item in ipairs(env) do
    local key, value = item:match("^([^,]+),(.+)$")
    if key and value then
        hl.env(key, value)
    end
end

hl.config({
    general = {
        gaps_in = 2,
        gaps_out = 4,
        border_size = 2,
        resize_on_border = true,
        allow_tearing = false,
        layout = "dwindle",
    },

    decoration = {
        rounding = 8,
        shadow = {
            enabled = true,
        },
        active_opacity = 0.95,
        inactive_opacity = 0.82,
        fullscreen_opacity = 1.0,
        blur = {
            enabled = true,
            size = 1,
            passes = 3,
            new_optimizations = true,
            ignore_opacity = true,
            xray = false,
            special = true,
        },
    },
})
