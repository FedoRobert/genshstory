local Globals = require("Globals")

local Keybinds = {}

Keybinds.binds_ints = {
    -- KEY_INT = ACTION_INT
    [0] = 0,
    [1] = 1,
}

Keybinds.keys_ints = {
    [0] = Enum.KeyEventType.KeyboardCraftspersonKey16Down,
    [1] = Enum.KeyEventType.KeyboardCharacterSkill1KeyDown,
    [2] = Enum.KeyEventType.KeyboardCraftspersonKey19Down,
}

Keybinds.actions_ints = {
    [0] = "inventory",
    [1] = "equipment",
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

function Keybinds.Trigger(key_int)
    local bound = Keybinds.actions_ints[Keybinds.binds_ints[key_int]]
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


function Keybinds.Bind(key_int, action_int)
    if action_int == nil then
        return
    end


    for key, value in pairs(Keybinds.binds_ints) do
        if value == action_int then
            Keybinds.binds_ints[key] = nil
            Globals.global_ui:RemoveKeyEventListeners(Keybinds.keys_ints[key])
            break
        end
    end

    local key_enum = Keybinds.keys_ints[key_int]
    Keybinds.binds_ints[key_int] = action_int
    Globals.global_ui:RemoveKeyEventListeners(key_enum)
    Globals.global_ui:AddKeyEventListener(key_enum, function() return Keybinds.Trigger(key_int) end)

    for key, value in ipairs(Keybinds.binds_ints) do
        print("Key: " .. key .. " value: " .. value)
    end
end

function Keybinds.Unbind(key_int)
    Keybinds.binds_ints[key_int] = nil
    Globals.global_ui:RemoveKeyEventListeners(Keybinds.keys_ints[key_int])
end

-- TODO: IN THE FUTURE - INIT ON SIGNAL FROM SERVER (WHEN GETTING SAVE FILE) - THEN CAN DECIDE IF INITIATE DEFAULT OR BY SAVE FILE.
function OnInit()
    for key, value in pairs(Keybinds.binds_ints) do
        Globals.global_ui:AddKeyEventListener(Keybinds.keys_ints[key], function() return Keybinds.Trigger(key) end)
    end
end

return Keybinds
