local definitions = require("prototypes.resistance-definitions")

local resistance_cache = {}

local resistance_technology_names = {}

local function definition_enabled(definition)
  return not definition.startup_setting
    or settings.startup[definition.startup_setting].value
end

for damage_type, definition in pairs(definitions) do
  if definition_enabled(definition) then
    for tier_number = 1, #definition.tiers do
      local name = "bot-resistance-" .. damage_type .. "-" .. tier_number
      resistance_technology_names[name] = true
    end
  end
end

local function ensure_storage()
  storage.resistance_by_force = storage.resistance_by_force or {}
  return storage.resistance_by_force
end

local function find_researched_profile(force, damage_type, definition)
  local researched_profile

  for tier_number, tier in ipairs(definition.tiers) do
    local technology_name =
      "bot-resistance-" .. damage_type .. "-" .. tier_number
    local technology = force.technologies[technology_name]

    if technology and technology.researched then
      researched_profile = {
        decrease = tier.decrease,
        percent = tier.percent,
        tier = tier_number
      }
    end
  end

  return researched_profile
end

function resistance_cache.rebuild_force(force)
  if not force or not force.valid then
    return
  end

  local profiles = {}

  for damage_type, definition in pairs(definitions) do
    local profile

    if definition_enabled(definition) then
      profile = find_researched_profile(force, damage_type, definition)
    end

    if profile then
      profiles[damage_type] = profile
    end
  end

  ensure_storage()[force.index] = profiles
end

function resistance_cache.rebuild_all()
  storage.resistance_by_force = {}

  for _, force in pairs(game.forces) do
    resistance_cache.rebuild_force(force)
  end
end

function resistance_cache.get(force_index, damage_type)
  local by_force = storage.resistance_by_force

  if not by_force then
    return nil
  end

  local profiles = by_force[force_index]
  return profiles and profiles[damage_type] or nil
end

function resistance_cache.on_init()
  resistance_cache.rebuild_all()
end

function resistance_cache.on_configuration_changed()
  resistance_cache.rebuild_all()
end

local function on_research_changed(event)
  local research = event.research

  if research and resistance_technology_names[research.name] then
    resistance_cache.rebuild_force(research.force)
  end
end

local function on_force_created(event)
  resistance_cache.rebuild_force(event.force)
end

local function on_force_reset(event)
  resistance_cache.rebuild_force(event.force)
end

local function on_forces_merged(event)
  local by_force = ensure_storage()
  by_force[event.source_index] = nil
  resistance_cache.rebuild_force(event.destination)
end

function resistance_cache.register_events()
  script.on_event(defines.events.on_research_finished, on_research_changed)
  script.on_event(defines.events.on_research_reversed, on_research_changed)
  script.on_event(defines.events.on_force_created, on_force_created)
  script.on_event(defines.events.on_force_reset, on_force_reset)
  script.on_event(defines.events.on_forces_merged, on_forces_merged)
end

return resistance_cache
