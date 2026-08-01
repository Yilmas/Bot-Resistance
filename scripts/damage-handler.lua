local resistance_cache = require("scripts.resistance-cache")
local definitions = require("prototypes.resistance-definitions")

local damage_handler = {}

local robot_filters = {
  {filter = "type", type = "construction-robot"},
  {filter = "type", type = "logistic-robot"}
}

local function calculate_damage(input_damage, profile)
  local damage_after_flat = math.max(0, input_damage - profile.decrease)
  return damage_after_flat * (1 - profile.percent / 100)
end

local function format_number(value)
  return string.format("%.2f", value)
end

local function print_to_debug_players(force, message)
  for _, player in pairs(force.connected_players) do
    local debug_setting = player.mod_settings["bot-resistance-debug"]

    if debug_setting and debug_setting.value then
      player.print(message)
    end
  end
end

local function print_unresearched_debug(event)
  print_to_debug_players(event.entity.force, {
    "bot-resistance-debug.unresearched",
    event.entity.localised_name,
    {"bot-resistance-damage-type." .. event.damage_type.name},
    format_number(event.original_damage_amount),
    format_number(event.final_damage_amount),
    format_number(event.final_health)
  })
end

local function print_resisted_debug(
  event,
  profile,
  intended_damage,
  health_refund,
  intended_health
)
  print_to_debug_players(event.entity.force, {
    "bot-resistance-debug.resisted",
    event.entity.localised_name,
    {"bot-resistance-damage-type." .. event.damage_type.name},
    format_number(event.original_damage_amount),
    format_number(event.final_damage_amount),
    tostring(profile.decrease),
    tostring(profile.percent),
    format_number(intended_damage),
    format_number(health_refund),
    format_number(event.final_health),
    format_number(math.min(event.entity.max_health, math.max(0, intended_health)))
  })
end

local function print_lethal_debug(event, profile)
  print_to_debug_players(event.entity.force, {
    "bot-resistance-debug.lethal",
    event.entity.localised_name,
    {"bot-resistance-damage-type." .. event.damage_type.name},
    format_number(event.original_damage_amount),
    format_number(event.final_damage_amount),
    tostring(profile.decrease),
    tostring(profile.percent)
  })
end

local function on_entity_damaged(event)
  local entity = event.entity

  if not entity.valid or event.final_damage_amount <= 0 then
    return
  end

  local damage_type = event.damage_type.name

  if not definitions[damage_type] then
    return
  end

  local profile = resistance_cache.get(
    entity.force.index,
    damage_type
  )

  if not profile then
    print_unresearched_debug(event)

    return
  end

  if event.final_health <= 0 then
    print_lethal_debug(event, profile)

    return
  end

  local intended_damage = calculate_damage(
    event.final_damage_amount,
    profile
  )
  local health_refund = event.final_damage_amount - intended_damage
  local intended_health = math.min(
    entity.max_health,
    event.final_health + health_refund
  )

  entity.health = intended_health

  print_resisted_debug(
    event,
    profile,
    intended_damage,
    health_refund,
    intended_health
  )
end

function damage_handler.register_events()
  script.on_event(
    defines.events.on_entity_damaged,
    on_entity_damaged,
    robot_filters
  )
end

return damage_handler
