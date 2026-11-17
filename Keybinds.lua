local Globals = require("Globals")

local Keybinds = {}

-- All supported keyboard keys that will listen for inputs
Keybinds.KeyEnumMap = {
    ["Key_I"] = Enum.KeyEventType.KeyboardCraftspersonKey16Down,
    ["Key_E"] = Enum.KeyEventType.KeyboardCharacterSkill1KeyDown,
    ["Key_J"] = Enum.KeyEventType.KeyboardCraftspersonKey19Down,
    ["Key_Space"] = Enum.KeyEventType.KeyboardJumpKeyDown,
}

-- Current active bindings: key_enum -> action_id or skill_id
Keybinds.current = {
    [Enum.KeyEventType.KeyboardCraftspersonKey16Down] = "inventory",  -- 'I'
    [Enum.KeyEventType.KeyboardCharacterSkill1KeyDown] = "equipment", -- 'E'
}

-- Registry of UI window actions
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

-- 1. Execute whatever is bound to a pressed key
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

-- 2. Bind an action or skill to a key
function Keybinds.Bind(key_enum, action)
    print(key_enum)
    print(action)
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
end

-- 3. Unbind a key
function Keybinds.Unbind(key_enum)
    print(key_enum)
    Keybinds.current[key_enum] = nil
end

-- 4. Register event listeners for all supported keys on startup
function OnInit()
    local registered = {}

    local function register_key(key_enum)
        if key_enum ~= nil and not registered[key_enum] then
            registered[key_enum] = true
            script.object:AddKeyEventListener(
                key_enum,
                function()
                    return Keybinds.Trigger(key_enum)
                end
            )
        end
    end

    -- Register all mapped keys in KeyEnumMap
    for _, key_enum in pairs(Keybinds.KeyEnumMap) do
        register_key(key_enum)
    end

    -- Also register anything in Keybinds.current just in case
    for key_enum in pairs(Keybinds.current) do
        register_key(key_enum)
    end
end

return Keybinds
