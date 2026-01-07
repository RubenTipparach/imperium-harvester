-- Terraforming System
-- Modify planet conditions to reduce hazards

terraforming = {
    unlocked = false,          -- Requires terraforming_tech
    projects = {},             -- Active terraforming projects on current planet
    completed = {},            -- Completed permanent projects {[planet_id] = {project_ids}}
    all_projects = {},         -- Active projects across planets {[planet_id] = {projects}}
}

-- Terraforming project definitions
TERRAFORM_PROJECTS = {
    atmosphere_processor = {
        id = "atmosphere_processor",
        name = "Atmosphere Processor",
        desc = "Reduce radiation damage by 50%",
        cost = 20000,
        duration = 7200,       -- 2 minutes at 60fps
        effect = function()
            planet.radiation_reduction = (planet.radiation_reduction or 0) + 0.5
        end,
        permanent = true,      -- Survives planet completion
        hazard_target = "radiation"
    },
    moisture_trap = {
        id = "moisture_trap",
        name = "Moisture Traps",
        desc = "+20% spice yield for this planet",
        cost = 10000,
        duration = 3600,       -- 60 seconds
        effect = function()
            resources.planet_spice_mult = (resources.planet_spice_mult or 1.0) * 1.2
        end,
        permanent = false,
        hazard_target = nil
    },
    seismic_dampener = {
        id = "seismic_dampener",
        name = "Seismic Dampener",
        desc = "Eliminate earthquakes completely",
        cost = 30000,
        duration = 5400,       -- 90 seconds
        effect = function()
            planet.quake_reduction = 1.0
        end,
        permanent = true,
        hazard_target = "earthquakes"
    },
    climate_control = {
        id = "climate_control",
        name = "Climate Control",
        desc = "No more sandstorms",
        cost = 40000,
        duration = 9000,       -- 2.5 minutes
        effect = function()
            planet.storm_immunity = true
        end,
        permanent = true,
        hazard_target = "sandstorms"
    },
    wildlife_barrier = {
        id = "wildlife_barrier",
        name = "Wildlife Barrier",
        desc = "Block 80% of wildlife spawns",
        cost = 15000,
        duration = 4800,       -- 80 seconds
        effect = function()
            planet.wildlife_reduction = 0.8
        end,
        permanent = true,
        hazard_target = "wildlife"
    },
    orbital_shield = {
        id = "orbital_shield",
        name = "Orbital Shield",
        desc = "Intercept 70% of asteroids",
        cost = 35000,
        duration = 6000,       -- 100 seconds
        effect = function()
            planet.asteroid_defense = 0.7
        end,
        permanent = true,
        hazard_target = "asteroids"
    },
    soil_enrichment = {
        id = "soil_enrichment",
        name = "Soil Enrichment",
        desc = "+30% harvester capacity",
        cost = 12000,
        duration = 4200,       -- 70 seconds
        effect = function()
            harvesters.capacity_mult = (harvesters.capacity_mult or 1.0) * 1.3
        end,
        permanent = false,
        hazard_target = nil
    }
}

function terraforming_init()
    terraforming.projects = {}

    -- Load projects for current planet
    local planet_id = campaign.current_planet
    if terraforming.all_projects[planet_id] then
        terraforming.projects = terraforming.all_projects[planet_id]
    end

    -- Apply completed permanent projects
    terraforming_apply_completed()
end

function terraforming_update()
    if not terraforming.unlocked then return end

    -- Update active projects
    for i = #terraforming.projects, 1, -1 do
        local proj = terraforming.projects[i]
        proj.progress += 1

        if proj.progress >= proj.duration then
            -- Project complete!
            terraforming_complete_project(i)
        end
    end
end

function terraforming_complete_project(index)
    local proj = terraforming.projects[index]
    local project_def = TERRAFORM_PROJECTS[proj.id]

    -- Apply effect
    if project_def.effect then
        project_def.effect()
    end

    -- If permanent, save to completed
    if project_def.permanent then
        local planet_id = campaign.current_planet
        if not terraforming.completed[planet_id] then
            terraforming.completed[planet_id] = {}
        end
        add(terraforming.completed[planet_id], proj.id)
    end

    notifications_spawn_alert(project_def.name .. " complete!", COL_GREEN)

    -- Remove from active projects
    deli(terraforming.projects, index)

    -- Save state
    terraforming.all_projects[campaign.current_planet] = terraforming.projects
end

function terraforming_start_project(project_id)
    local project_def = TERRAFORM_PROJECTS[project_id]
    if not project_def then return false end

    -- Check if unlocked
    if not terraforming.unlocked then
        notifications_spawn_alert("Research Terraforming first!", COL_RED)
        return false
    end

    -- Check if already active
    for proj in all(terraforming.projects) do
        if proj.id == project_id then
            notifications_spawn_alert("Already in progress!", COL_RED)
            return false
        end
    end

    -- Check if already completed (for permanent projects)
    if project_def.permanent then
        local planet_id = campaign.current_planet
        if terraforming.completed[planet_id] then
            for _, completed_id in ipairs(terraforming.completed[planet_id]) do
                if completed_id == project_id then
                    notifications_spawn_alert("Already completed!", COL_RED)
                    return false
                end
            end
        end
    end

    -- Check cost
    if resources.credits < project_def.cost then
        notifications_spawn_alert("Need " .. project_def.cost .. " credits", COL_RED)
        return false
    end

    -- Start project
    resources.credits -= project_def.cost
    add(terraforming.projects, {
        id = project_id,
        progress = 0,
        duration = project_def.duration,
        started_tick = game.tick
    })

    -- Save state
    terraforming.all_projects[campaign.current_planet] = terraforming.projects

    notifications_spawn_alert("Starting " .. project_def.name .. "...", COL_YELLOW)
    return true
end

function terraforming_apply_completed()
    local planet_id = campaign.current_planet
    if not terraforming.completed[planet_id] then return end

    for _, project_id in ipairs(terraforming.completed[planet_id]) do
        local project_def = TERRAFORM_PROJECTS[project_id]
        if project_def and project_def.effect then
            project_def.effect()
        end
    end
end

function terraforming_is_project_active(project_id)
    for proj in all(terraforming.projects) do
        if proj.id == project_id then
            return true
        end
    end
    return false
end

function terraforming_is_project_completed(project_id)
    local planet_id = campaign.current_planet
    if not terraforming.completed[planet_id] then return false end

    for _, completed_id in ipairs(terraforming.completed[planet_id]) do
        if completed_id == project_id then
            return true
        end
    end
    return false
end

function terraforming_get_project_progress(project_id)
    for proj in all(terraforming.projects) do
        if proj.id == project_id then
            return proj.progress / proj.duration
        end
    end
    return 0
end

function terraforming_can_start(project_id)
    if not terraforming.unlocked then return false end

    local project_def = TERRAFORM_PROJECTS[project_id]
    if not project_def then return false end

    -- Check if already active
    if terraforming_is_project_active(project_id) then return false end

    -- Check if already completed (permanent)
    if project_def.permanent and terraforming_is_project_completed(project_id) then
        return false
    end

    -- Check cost
    if resources.credits < project_def.cost then return false end

    return true
end

-- Get relevant projects for current planet's hazards
function terraforming_get_relevant_projects()
    local planet_def = campaign_get_current_planet()
    if not planet_def then return {} end

    local relevant = {}
    local hazards = planet_def.hazards or {}

    for id, project in pairs(TERRAFORM_PROJECTS) do
        local dominated = false

        -- Always include non-hazard-specific projects
        if not project.hazard_target then
            add(relevant, id)
        else
            -- Check if planet has this hazard
            for _, hazard in ipairs(hazards) do
                if hazard == project.hazard_target then
                    add(relevant, id)
                    break
                end
            end
        end
    end

    return relevant
end

-- Save terraforming data
function terraforming_save()
    return {
        unlocked = terraforming.unlocked,
        completed = terraforming.completed,
        all_projects = terraforming.all_projects
    }
end

-- Load terraforming data
function terraforming_load(data)
    if data then
        terraforming.unlocked = data.unlocked or false
        terraforming.completed = data.completed or {}
        terraforming.all_projects = data.all_projects or {}
    end
end
