-- ============================================================================
-- Workspace Navigation & Special Workspaces
-- ============================================================================

local vars = require("modules.variables")
local mainMod = vars.mods.main
local secondMod = vars.mods.secondary

local function nearest_occupied_workspace(workspace, direction)
    local nearest
    local nearest_distance

    for _, candidate in ipairs(hl.get_workspaces()) do
        if candidate.id
            and candidate.id ~= workspace.id
            and not candidate.special
            and not candidate.is_empty
            and candidate.monitor
            and workspace.monitor
            and candidate.monitor.name == workspace.monitor.name
        then
            local delta = candidate.id - workspace.id
            local in_direction = not direction or (direction > 0 and delta > 0) or (direction < 0 and delta < 0)
            local distance = math.abs(delta)

            if in_direction and (not nearest_distance or distance < nearest_distance) then
                nearest = candidate
                nearest_distance = distance
            end
        end
    end

    return nearest
end

local function step_workspace(dir, move_window)
    local active = hl.get_active_workspace()
    if not active or not active.id or active.special then
        return
    end

    if move_window then
        if not hl.get_active_window() then
            return
        end
        local target = active.id + dir
        if target < 1 then
            return
        end
        hl.dispatch(hl.dsp.window.move({ workspace = target }))
        hl.dispatch(hl.dsp.focus({ workspace = target }))
        return
    end

    local target = nearest_occupied_workspace(active, dir)
    if target then
        hl.dispatch(hl.dsp.focus({ workspace = target.id }))
    elseif dir > 0 and not active.is_empty then
        local highest_id = active.id

        for _, workspace in ipairs(hl.get_workspaces()) do
            if workspace.id
                and not workspace.special
                and (not active.monitor or (workspace.monitor and workspace.monitor.name == active.monitor.name))
            then
                highest_id = math.max(highest_id, workspace.id)
            end
        end

        hl.dispatch(hl.dsp.focus({ workspace = highest_id + 1 }))
    end
end

hl.on("window.close", function(window)
    local workspace = window.workspace
    if not workspace or workspace.special or not workspace.active or workspace.windows ~= 1 then
        return
    end

    local target = nearest_occupied_workspace(workspace)
    if target then
        hl.dispatch(hl.dsp.focus({ workspace = target.id }))
    end
end)

-- Switch workspaces (SUPER + [ / ])
hl.bind(
    mainMod .. " + bracketleft",
    function() step_workspace(-1, false) end
)

hl.bind(
    mainMod .. " + bracketright",
    function() step_workspace(1, false) end
)

-- Move focused window between workspaces (SUPER + ALT + [ / ])
hl.bind(
    mainMod .. " + " .. secondMod .. " + bracketleft",
    function() step_workspace(-1, true) end
)

hl.bind(
    mainMod .. " + " .. secondMod .. " + bracketright",
    function() step_workspace(1, true) end
)


-- Scratchpad special workspace
hl.bind(
    mainMod .. " + D",
    hl.dsp.workspace.toggle_special("magic")
)
