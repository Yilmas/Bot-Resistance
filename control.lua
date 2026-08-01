local resistance_cache = require("scripts.resistance-cache")
local damage_handler = require("scripts.damage-handler")

local function on_init()
  resistance_cache.on_init()
end

local function on_configuration_changed()
  resistance_cache.on_configuration_changed()
end

script.on_init(on_init)
script.on_configuration_changed(on_configuration_changed)

resistance_cache.register_events()
damage_handler.register_events()
