hl.monitor({
    output   = "DP-1",
    mode     = "2560x1440@165.00",
    position = "0x0",
    scale    = 1,
})

hl.env("__GL_SHADER_DISK_CACHE", "1")
hl.env("__GL_SHADER_DISK_CACHE_SIZE", "1073741824")

hl.config({
    input = {
        kb_layout  = "us,ru",
        kb_options = "grp:alt_shift_toggle",
    },
    animations = {
        animation = {
            "monitorAdded, 0",
        },
    },
})
