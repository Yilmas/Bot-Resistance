local base_packs = {
  "automation-science-pack",
  "logistic-science-pack",
  "chemical-science-pack"
}

local utility_packs = {
  "automation-science-pack",
  "logistic-science-pack",
  "chemical-science-pack",
  "utility-science-pack"
}

local space_packs = {
  "automation-science-pack",
  "logistic-science-pack",
  "chemical-science-pack",
  "utility-science-pack",
  "space-science-pack"
}

local function with_planet_science(science_pack)
  local packs = {}

  for index, pack in ipairs(space_packs) do
    packs[index] = pack
  end

  packs[#packs + 1] = science_pack
  return packs
end

return {
  physical = {
    space_age_only = false,
    prerequisites = {"robotics", "military-2"},
    tint = {r = 0.78, g = 0.78, b = 0.78, a = 1},
    order = "a",
    tiers = {
      {decrease = 1, percent = 25, count = 250, time = 30, packs = base_packs},
      {
        decrease = 3,
        percent = 65,
        count = 500,
        time = 45,
        packs = utility_packs,
        additional_prerequisites = {"utility-science-pack"}
      },
      {
        decrease = 6,
        percent = 95,
        count = 1000,
        time = 60,
        packs = space_packs,
        additional_prerequisites = {"space-science-pack"}
      }
    }
  },
  fire = {
    space_age_only = false,
    prerequisites = {"robotics", "flammables"},
    tint = {r = 1, g = 0.35, b = 0.08, a = 1},
    order = "b",
    tiers = {
      {decrease = 0, percent = 25, count = 250, time = 30, packs = base_packs},
      {
        decrease = 1,
        percent = 65,
        count = 500,
        time = 45,
        packs = utility_packs,
        additional_prerequisites = {"utility-science-pack"}
      },
      {
        decrease = 3,
        percent = 95,
        count = 1000,
        time = 60,
        packs = space_packs,
        space_age_pack = "metallurgic-science-pack",
        base_game_prerequisites = {"space-science-pack"},
        space_age_prerequisites = {"metallurgic-science-pack"}
      }
    }
  },
  explosion = {
    space_age_only = false,
    startup_setting = "bot-resistance-enable-explosion",
    prerequisites = {"robotics", "explosives"},
    tint = {r = 1, g = 0.72, b = 0.12, a = 1},
    order = "c",
    tiers = {
      {decrease = 10, percent = 25, count = 250, time = 30, packs = base_packs},
      {
        decrease = 30,
        percent = 65,
        count = 500,
        time = 45,
        packs = utility_packs,
        additional_prerequisites = {"utility-science-pack"}
      },
      {
        decrease = 60,
        percent = 95,
        count = 1000,
        time = 60,
        packs = space_packs,
        additional_prerequisites = {"space-science-pack"}
      }
    }
  },
  electric = {
    space_age_only = true,
    prerequisites = {
      "robotics",
      "utility-science-pack",
      "electromagnetic-science-pack"
    },
    tint = {r = 0.25, g = 0.65, b = 1, a = 1},
    order = "d",
    tiers = {
      {
        decrease = 2,
        percent = 25,
        count = 500,
        time = 45,
        packs = with_planet_science("electromagnetic-science-pack")
      },
      {
        decrease = 5,
        percent = 65,
        count = 1000,
        time = 60,
        packs = with_planet_science("electromagnetic-science-pack")
      },
      {
        decrease = 10,
        percent = 95,
        count = 2000,
        time = 60,
        packs = with_planet_science("electromagnetic-science-pack")
      }
    }
  },
  acid = {
    space_age_only = true,
    prerequisites = {
      "robotics",
      "utility-science-pack",
      "agricultural-science-pack"
    },
    tint = {r = 0.45, g = 1, b = 0.15, a = 1},
    order = "e",
    tiers = {
      {
        decrease = 1,
        percent = 25,
        count = 500,
        time = 45,
        packs = with_planet_science("agricultural-science-pack")
      },
      {
        decrease = 3,
        percent = 65,
        count = 1000,
        time = 60,
        packs = with_planet_science("agricultural-science-pack")
      },
      {
        decrease = 6,
        percent = 95,
        count = 2000,
        time = 60,
        packs = with_planet_science("agricultural-science-pack")
      }
    }
  }
}
