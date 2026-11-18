local Globals = require("Globals")

local Keybinds = {}

Keybinds.current = {
    [Enum.KeyEventType.KeyboardCraftspersonKey16Down] = "inventory",  -- 'I'
    [Enum.KeyEventType.KeyboardCharacterSkill1KeyDown] = "equipment", -- 'E'
}

Keybinds.actions = {
    ["inventory"] = function()
        if Globals.inventory_script then
            Globals.inventory_script:OpenCloseWindow()
        end
    end,
    ["equipment"] = function()
        if Globals.equipment_script then
            Globals.equipment_script:OpenCloseWindow()
        end
    end,
    ["keybinds"] = function()
        if Globals.keybinds_window_script then
            Globals.keybinds_window_script:OpenCloseWindow()
        end
    end,
}

function Keybinds.GetEnumFromString(path)
    local current = _G
    for part in path:gmatch("[^%.]+") do
        if type(current) ~= "table" then return nil end
        current = current[part]
    end
    return current
end


function Keybinds.Trigger(key_enum)
    local bound = Keybinds.current[key_enum]
    if bound == nil then return false end

    -- Menu / Window action
    if type(bound) == "string" and Keybinds.actions[bound] then
        Keybinds.actions[bound]()
        return true
    end

    -- Skill ID (number)
    if type(bound) == "number" then
        -- Placeholder for skill invocation (e.g. Globals.combat_script:CastSkill(bound))
        return true
    end

    return false
end


function Keybinds.Bind(key_enum, action)
    if action == nil then
        Keybinds.Unbind(key_enum)
        return
    end

    -- If this action was already bound to another key, unbind it first
    for k, act in pairs(Keybinds.current) do
        if act == action then
            Keybinds.current[k] = nil
        end
    end

    Keybinds.current[key_enum] = action
    Globals.global_ui:RemoveKeyEventListeners(key_enum)
    Globals.global_ui:AddKeyEventListener(key_enum, function() return Keybinds.Trigger(key_enum) end)
end

function Keybinds.Unbind(key_enum)
    Keybinds.current[key_enum] = nil
end

function OnInit()
    
end

return Keybinds
