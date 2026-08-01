local definitions = require("prototypes.resistance-definitions")

local technologies = {}

local function make_ingredients(tier, space_age_enabled)
  local ingredients = {}

  for index, name in ipairs(tier.packs) do
    ingredients[index] = {name, 1}
  end

  if space_age_enabled and tier.space_age_pack then
    ingredients[#ingredients + 1] = {tier.space_age_pack, 1}
  end

  return ingredients
end

local function make_icons(tint)
  return {
    {
      icon = "__base__/graphics/icons/construction-robot.png",
      icon_size = 64,
      scale = 1.5,
      shift = {-32, 24},
      tint = tint
    },
    {
      icon = "__base__/graphics/icons/logistic-robot.png",
      icon_size = 64,
      scale = 1.5,
      shift = {32, -24},
      tint = tint
    }
  }
end

local function make_technology(
  damage_type,
  definition,
  tier_number,
  space_age_enabled
)
  local tier = definition.tiers[tier_number]
  local name = "bot-resistance-" .. damage_type .. "-" .. tier_number
  local prerequisites

  if tier_number == 1 then
    prerequisites = {}

    for index, prerequisite in ipairs(definition.prerequisites) do
      prerequisites[index] = prerequisite
    end
  else
    prerequisites = {"bot-resistance-" .. damage_type .. "-" .. (tier_number - 1)}
  end

  if tier.additional_prerequisites then
    for _, prerequisite in ipairs(tier.additional_prerequisites) do
      prerequisites[#prerequisites + 1] = prerequisite
    end
  end

  local conditional_prerequisites

  if space_age_enabled then
    conditional_prerequisites = tier.space_age_prerequisites
  else
    conditional_prerequisites = tier.base_game_prerequisites
  end

  if conditional_prerequisites then
    for _, prerequisite in ipairs(conditional_prerequisites) do
      prerequisites[#prerequisites + 1] = prerequisite
    end
  end

  return {
    type = "technology",
    name = name,
    localised_name = {"technology-name.bot-resistance-" .. damage_type},
    localised_description = {"technology-description." .. name},
    icons = make_icons(definition.tint),
    prerequisites = prerequisites,
    effects = {
      {
        type = "nothing",
        effect_description = {
          "technology-effect-description.bot-resistance",
          {"bot-resistance-damage-type." .. damage_type},
          tostring(tier.decrease),
          tostring(tier.percent)
        }
      }
    },
    unit = {
      count = tier.count,
      ingredients = make_ingredients(tier, space_age_enabled),
      time = tier.time
    },
    upgrade = true,
    show_levels_info = true,
    order = "c-k-f-bot-resistance-" .. definition.order .. "-" .. tier_number
  }
end

function technologies.create()
  local prototypes = {}
  local space_age_enabled = mods["space-age"] ~= nil

  for damage_type, definition in pairs(definitions) do
    local startup_enabled = not definition.startup_setting
      or settings.startup[definition.startup_setting].value

    if startup_enabled
      and (not definition.space_age_only or space_age_enabled)
    then
      for tier_number = 1, #definition.tiers do
        prototypes[#prototypes + 1] =
          make_technology(
            damage_type,
            definition,
            tier_number,
            space_age_enabled
          )
      end
    end
  end

  data:extend(prototypes)
end

return technologies
