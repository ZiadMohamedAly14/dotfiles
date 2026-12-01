-- Per-machine overrides. Required from the end of autostart.lua, so a host file
-- loads after every shared override and wins.
--
-- Loads hosts/<hostname>.lua when it exists; a machine without one simply runs
-- the shared, generic config. Every host file is stowed to every machine — only
-- the matching one is loaded. A host file that exists but has an error still
-- fails loudly (hyprctl configerrors).
local file = io.open("/etc/hostname", "r")
local host = file and file:read("*l")
if file then
  file:close()
end

if host and host ~= "" then
  local module = "hypr.hosts." .. host
  local ok, err = pcall(require, module)
  if not ok and not tostring(err):find("module '" .. module .. "' not found", 1, true) then
    error(err, 0)
  end
end
