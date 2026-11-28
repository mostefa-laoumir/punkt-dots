-- Extra per-monitor settings that nwg-displays does not write (it regenerates
-- monitors.lua, so they live here and are merged on top of it).
--
-- DP-1 (USB-C portable monitor, NVIDIA): its EDID advertises HDR metadata it
-- cannot really do. Keep HDR / wide colour off for it.
hl.monitor({
    output = "DP-1",
    supports_hdr = -1,
    supports_wide_color = -1,
    cm = "srgb",
    bitdepth = 8,
})
