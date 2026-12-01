-- pc — desktop. NVIDIA GTX 1660 SUPER, one AOC 27G2G3 on DP-1.
-- Loaded by host.lua after the shared override files; anything here wins.

hl.monitor({ output = "DP-1", mode = "1920x1080@165", position = "auto", scale = 1 })

-- NVIDIA digital vibrance (nvibrant-bin, omarchy-supplement groups/nvidia.sh).
-- The level is taste for this panel, which is why it lives here.
o.launch_on_start("sleep 2 && nvibrant 410")
