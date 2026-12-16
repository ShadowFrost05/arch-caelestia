-- Настройка монитора
hl.monitor({
    output   = "DP-1",
    mode     = "2560x1440@165",
    position = "0x0",
    scale    = 1,
})

-- Раскладка клавиатуры
hl.config({
    input = {
        kb_layout  = "us,ru",
        kb_options = "grp:alt_shift_toggle",
    }
})

-- Переменные окружения для NVIDIA в Wayland
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")

hl.config({
    env = {
        "__GL_SHADER_DISK_CACHE,1",
        "__GL_SHADER_DISK_CACHE_SIZE,1073741824",
    },
})
