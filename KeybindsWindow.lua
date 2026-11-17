local Globals = require("Globals")
local Keybinds = require("Keybinds")
local selected_bind = nil
local IMAGE_NAME = "Key-Image"
local pool_slots = {}      -- list of { control, cursor, occupied_by, action_id }
local keyboard_keys = {}   -- map of key_enum -> { control, cursor }
local KeyEnumMap = Keybinds.KeyEnumMap or {
    ["Key_I"] = Enum.KeyEventType.KeyboardCraftspersonKey16Down,
    ["Key_E"] = Enum.KeyEventType.KeyboardCharacterSkill1KeyDown,
    ["Key_J"] = Enum.KeyEventType.KeyboardCraftspersonKey19Down,
    ["Key_Space"] = Enum.KeyEventType.KeyboardJumpKeyDown,
}
--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------
local function GetKeyEnum(control)
    if KeyEnumMap[control.name] then
        return KeyEnumMap[control.name]
    end
    local txt = control:GetChild("key_text")
    if txt and txt.text then
        return KeyEnumMap[txt.text] or KeyEnumMap["Key_" .. txt.text]
    end
    return nil
end
function FindFreePoolSlot()
    for _, slot in ipairs(pool_slots) do
        if slot.occupied_by == nil then
            return slot
        end
    end
    return nil
end
function MoveImageTo(img, target_control)
    local target_parent = target_control:GetChild("key_cursor") or target_control
    img.parent = target_parent
    img:SetAnchoredPosition(0, 0)
    img:SetVisible(true)
    img:SetAsLastSibling()
end
function IsSkill(action_id)
    return type(action_id) == "number"
end
function ClearSelection()
    selected_bind = nil
    script:EnableUpdate(false)
end
function CancelSelection()
    if selected_bind == nil then return end
    selected_bind.image.parent = selected_bind.original_parent
    selected_bind.image:SetAnchoredPosition(selected_bind.original_x, selected_bind.original_y)
    selected_bind.image:SetAsLastSibling()
    ClearSelection()
end
--------------------------------------------------------------------------------
-- Pick Up Logic
--------------------------------------------------------------------------------
function PickUpFromKey(key_control, key_enum, img)
    local action_id = Keybinds.current[key_enum]
    if action_id == nil then return end
    selected_bind = {
        bind_type = IsSkill(action_id) and "skill" or "action",
        bind_id = action_id,
        image = img,
        source_type = "key",
        source_key = key_enum,
        source_slot = key_control,
        original_x = img.anchoredPositionX,
        original_y = img.anchoredPositionY,
        original_parent = img.parent,
    }
    img.parent = Globals.global_ui
    img:SetAsLastSibling()
    script:EnableUpdate(true)
end
function PickUpFromPool(slot)
    if slot.occupied_by == nil or slot.action_id == nil then return end
    local img = slot.occupied_by
    selected_bind = {
        bind_type = "action",
        bind_id = slot.action_id,
        image = img,
        source_type = "pool",
        source_key = nil,
        source_slot = slot,
        original_x = img.anchoredPositionX,
        original_y = img.anchoredPositionY,
        original_parent = img.parent,
    }
    img.parent = Globals.global_ui
    img:SetAsLastSibling()
    script:EnableUpdate(true)
end
--------------------------------------------------------------------------------
-- Placement / Click Handlers
--------------------------------------------------------------------------------
function OnClickKeyboardKey(key_control, key_enum)
    if key_enum == nil then return end
    local cursor = key_control:GetChild("key_cursor") or key_control
    local current_img = cursor:GetChild(IMAGE_NAME) or key_control:GetChild(IMAGE_NAME)
    -- 1. If not holding anything, pick up from this key:
    if selected_bind == nil then
        if current_img ~= nil and current_img.visible then
            PickUpFromKey(key_control, key_enum, current_img)
        end
        return
    end
    -- 2. Clicking the exact same key cancels:
    if selected_bind.source_type == "key" and selected_bind.source_key == key_enum then
        CancelSelection()
        return
    end
    -- 3. Placing onto this key:
    local existing_action = Keybinds.current[key_enum]
    local existing_img = current_img
    if existing_action ~= nil and existing_img ~= nil and existing_img.visible then
        -- SWAP or DISPLACE:
        if selected_bind.source_type == "key" then
            -- Swap: Give source key the existing action
            Keybinds.Bind(selected_bind.source_key, existing_action)
            MoveImageTo(existing_img, selected_bind.source_slot)
        else
            -- Displaced from Pool: Send old action back to free pool slot
            UnbindAction(existing_action, existing_img)
        end
    elseif selected_bind.source_type == "key" then
        -- Moved from another key: clear old key
        Keybinds.Unbind(selected_bind.source_key)
    end
    -- Bind new action to this key:
    Keybinds.Bind(key_enum, selected_bind.bind_id)
    MoveImageTo(selected_bind.image, key_control)
    -- Free source pool slot if came from pool:
    if selected_bind.source_type == "pool" then
        selected_bind.source_slot.occupied_by = nil
        selected_bind.source_slot.action_id = nil
    end
    ClearSelection()
end
function OnClickPoolSlot(target_slot)
    -- 1. If not holding anything, pick up from this pool slot:
    if selected_bind == nil then
        if target_slot.occupied_by ~= nil then
            PickUpFromPool(target_slot)
        end
        return
    end
    -- 2. Clicking same pool slot cancels:
    if selected_bind.source_type == "pool" and selected_bind.source_slot == target_slot then
        CancelSelection()
        return
    end
    -- 3. Dropping into pool (Unbinding):
    if selected_bind.source_type == "key" then
        Keybinds.Unbind(selected_bind.source_key)
        if selected_bind.bind_type == "action" then
            if target_slot.occupied_by ~= nil then
                -- Target pool slot has an action: swap it onto the key!
                local old_img = target_slot.occupied_by
                local old_action = target_slot.action_id
                MoveImageTo(selected_bind.image, target_slot.control)
                target_slot.occupied_by = selected_bind.image
                target_slot.action_id = selected_bind.bind_id
                Keybinds.Bind(selected_bind.source_key, old_action)
                MoveImageTo(old_img, selected_bind.source_slot)
            else
                -- Target pool slot is empty:
                MoveImageTo(selected_bind.image, target_slot.control)
                target_slot.occupied_by = selected_bind.image
                target_slot.action_id = selected_bind.bind_id
            end
        else
            -- Skills simply vanish when dragged to pool:
            selected_bind.image:SetVisible(false)
        end
    else
        -- Moving from one pool slot to another pool slot:
        if target_slot.occupied_by ~= nil then
            -- Swap two pool slots:
            local old_img = target_slot.occupied_by
            local old_action = target_slot.action_id
            MoveImageTo(selected_bind.image, target_slot.control)
            target_slot.occupied_by = selected_bind.image
            target_slot.action_id = selected_bind.bind_id
            MoveImageTo(old_img, selected_bind.source_slot.control)
            selected_bind.source_slot.occupied_by = old_img
            selected_bind.source_slot.action_id = old_action
        else
            -- Move to empty pool slot:
            MoveImageTo(selected_bind.image, target_slot.control)
            target_slot.occupied_by = selected_bind.image
            target_slot.action_id = selected_bind.bind_id
            selected_bind.source_slot.occupied_by = nil
            selected_bind.source_slot.action_id = nil
        end
    end
    ClearSelection()
end
function UnbindAction(action_id, img_control)
    if IsSkill(action_id) then
        img_control:SetVisible(false)
        return
    end
    local free_slot = FindFreePoolSlot()
    if free_slot then
        MoveImageTo(img_control, free_slot.control)
        free_slot.occupied_by = img_control
        free_slot.action_id = action_id
    else
        img_control:SetVisible(false)
    end
end
--------------------------------------------------------------------------------
-- Drag Update
--------------------------------------------------------------------------------
function OnUpdate()
    if selected_bind == nil or selected_bind.image == nil then return end
    local x, y = game.GetCursorUIPos()
    selected_bind.image:SetAnchoredPosition(x - Globals.world_size_x / 2, y - Globals.world_size_y / 2)
end
--------------------------------------------------------------------------------
-- Initialization & Window Management
--------------------------------------------------------------------------------
function SetupInitialBinds()
    for key_enum, action_id in pairs(Keybinds.current) do
        for _, slot in ipairs(pool_slots) do
            if slot.action_id == action_id and slot.occupied_by ~= nil then
                local key_data = keyboard_keys[key_enum]
                if key_data then
                    MoveImageTo(slot.occupied_by, key_data.control)
                    slot.occupied_by = nil
                    slot.action_id = nil
                end
                break
            end
        end
    end
end

function Init()
    pool_slots = {}
    keyboard_keys = {}

    -- A. Unbound Pool Slots (Empty_Pool)
    local empty_pool = script.object:GetChild("Empty_Pool"):GetChildren()
    if empty_pool then
        for _, value in ipairs(empty_pool) do
            local cursor = value:GetChild("key_cursor") or value
            local img = cursor:GetChild(IMAGE_NAME) or value:GetChild(IMAGE_NAME)
            local slot = {
                control = value,
                cursor = cursor,
                occupied_by = nil,
                action_id = nil,
            }
            if img ~= nil and img.visible then
                slot.occupied_by = img
                slot.action_id = img.name
            end
            table.insert(pool_slots, slot)
            cursor:AddCursorEventListener(Enum.CursorEventType.CursorClick, function()
                OnClickPoolSlot(slot)
            end)
        end
    end

    -- B. Keyboard Keys (Key_Pool)
    local key_pool = script.object:GetChild("Key_Pool"):GetChildren()
    if key_pool then
        for _, value in ipairs(key_pool) do
            local key_enum = GetKeyEnum(value)
            local cursor = value:GetChild("key_cursor") or value
            if key_enum ~= nil and cursor ~= nil then
                keyboard_keys[key_enum] = {
                    control = value,
                    cursor = cursor,
                }
                cursor:AddCursorEventListener(Enum.CursorEventType.CursorClick, function()
                    OnClickKeyboardKey(value, key_enum)
                end)
            end
        end
    end

    SetupInitialBinds()
end

function OpenCloseWindow()
    if script.object.visible then
        CancelSelection()
        script.object:SetVisible(false)
        Globals.audio("ui_window")
    else
        script.object:SetAsLastSibling()
        script.object:SetVisible(true)
        Globals.audio("ui_window")
    end
end

function OnInit()
    Globals.keybinds_window_script = script
    print("INIT")
    Init()
end