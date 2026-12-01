-- Per-machine overrides. Required from the end of autostart.lua, the last of
-- the five user override files, so a host file loads after every shared
-- override and wins over them. (Omarchy's loader still runs its own
-- default.hypr.toggles afterwards — that only applies runtime toggle state.)
--
-- Loads hosts/<hostname>.lua when it exists; a machine without one simply runs
-- the shared, generic config. Every host file is stowed to every machine — only
-- the matching one is loaded. A host file that exists but has an error still
-- fails loudly (hyprctl configerrors).
-- /etc/hostname is what `hostnamectl set-hostname` writes; fall back to the
-- kernel's name when it is absent. Short name only, so an FQDN like pc.lan
-- still means hosts/pc.lua — the supplement's lib.sh trims the same way.
local function read_first_line(handle)
  if not handle then
    return nil
  end
  local line = handle:read("*l")
  handle:close()
  return line
end

local host = read_first_line(io.open("/etc/hostname", "r")) or read_first_line(io.popen("uname -n"))
host = host and host:match("^[^.%s]+")

if host and host ~= "" then
  local module = "hypr.hosts." .. host
  local ok, err = pcall(require, module)
  if not ok and not tostring(err):find("module '" .. module .. "' not found", 1, true) then
    error(err, 0)
  end
end
