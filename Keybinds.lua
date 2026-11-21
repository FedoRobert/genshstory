local Globals = require("Globals")

local Keybinds = {}

Keybinds.binds_ints = {
    -- KEY_INT = ACTION_INT
    [1] = 1,
    [2] = 2,
    [3] = 3,
}

Keybinds.keys_ints = {
    [1] = Enum.KeyEventType.KeyboardCraftspersonKey16Down,
    [2] = Enum.KeyEventType.KeyboardCharacterSkill1KeyDown,
    [3] = Enum.KeyEventType.KeyboardCraftspersonKey19Down,
}

Keybinds.actions_ints = {
    [1] = "inventory",
    [2] = "equipment",
    [3] = "keybinds",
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

Keybinds.bindable = {1,2,3}

function Keybinds.IsBound(action_int)
    for _,value in pairs(Keybinds.binds_ints) do
        if value == action_int then
            return true
        end
    end 
    return false
end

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
end

function Keybinds.Unbind(key_int)
    Keybinds.binds_ints[key_int] = nil
    Globals.global_ui:RemoveKeyEventListeners(Keybinds.keys_ints[key_int])
end


-- ==========================
--   PACKING TO SAVE FILE
-- ==========================

local function packBind16(key, action)
    return ((key & 0xFF) << 8) | (action & 0xFF)
end

local function unpackBind16(b16)
    local action = b16 & 0xFF
    local key = (b16 >> 8) & 0xFF
    return key, action
end

local function packBinds32()
    local keys = {}
    local actions = {}
    for key,action in pairs(Keybinds.binds_ints) do
        table.insert(keys, key)
        table.insert(actions, action)
    end

    local packedList = {}
    local i = 1
    while i <= #keys do
        local k1 = keys[i]
        local a1 = actions[i]
        local bindA = packBind16(k1, a1)

        local bindB = 0 -- default to 0 (empty/no-op) when count is odd
        if i + 1 <= #keys then
            local k2 = keys[i + 1]
            local a2 = actions[i + 1]
            bindB = packBind16(k2, a2)
        end

        local word32 = (bindB << 16) | bindA
        table.insert(packedList, word32)
        i = i + 2
    end

    return packedList
end

local function unpackBinds32(packedList)
    local result = {}
    for _, word32 in ipairs(packedList) do
        local bindA = word32 & 0xFFFF
        local bindB = (word32 >> 16) & 0xFFFF

        for _, b16 in ipairs({ bindA, bindB }) do
            local key, action = unpackBind16(b16)

            if not (key == 0 and action == 0) then
                result[key] = action
            end
        end
    end
    return result
end

return Keybinds
