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
}

-- 3. Execute whatever is bound to a pressed key
function Keybinds.Trigger(key_enum)
    local bound = Keybinds.current[key_enum]
    if bound == nil then return false end

    -- Menu / Window action
    if type(bound) == "string" and Keybinds.actions[bound] then
        Keybinds.actions[bound]()
        return true
    end

    return false
end


function Keybinds.Bind(key_enum, action)

    for k, act in pairs(Keybinds.current) do
        if act == action then
            Keybinds.current[k] = nil
        end
    end

    Keybinds.current[key_enum] = action
end

function OnInit()
    print("?")
    for key_enum in pairs(Keybinds.current) do
        script.object:AddKeyEventListener(
            key_enum,
            function()
                return Keybinds.Trigger(key_enum)
            end
        )
    end
end


return Keybinds