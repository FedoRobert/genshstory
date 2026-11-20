local Globals = require("Globals")
local Keybinds = require("Keybinds")
local world_size_x = Globals.world_size_x
local world_size_y = Globals.world_size_y

local KEY_POOL = "Key_Pool"
local KEY_IMAGE = "Key-Image"
local KEY_CURSOR = "key_cursor"
local KEY_TEXT = "key_text"
local EMPTY_POOL = "Empty_Pool"
local EMPTY_KEY = "Empty_Key"
local selected = nil

function ActivateText(text_ui)
    text_ui.fontColor = Color.FromRGB(222,25,25,255)
end

function DeactivateText(text_ui)
    text_ui.fontColor = Color.FromRGB(134,134,134,255)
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

function CreateKeyImage(parent, action_int)
    local img = game.InstantiateClientUIControl(FIXME:, parent)
    img:SetAnchoredPosition(parent.anchoredPositionX, parent.anchoredPositionY)
    local img_children = img:GetChildren()
    local text = img_children[#img_children]
    text.name = tostring(action_int)
    text.text = Keybinds.actions_ints[action_int]
end

function OnInit()
    -- TODO: IN THE FUTURE - INIT ON SIGNAL FROM SERVER (WHEN GETTING SAVE FILE) - THEN CAN DECIDE IF INITIATE DEFAULT OR BY SAVE FILE.
    for key, value in pairs(Keybinds.binds_ints) do
        Globals.global_ui:AddKeyEventListener(Keybinds.keys_ints[key], function() return Keybinds.Trigger(key) end)
        local temp = script.object:GetChild(KEY_POOL):GetChild(tostring(key)):GetChild(KEY_CURSOR)
        CreateKeyImage(temp, value)
    end

    local bindable = {}
    for value in Keybinds.bindable do
        if not Keybinds.IsBound(value) then
            table.insert(bindable, value)
        end
    end

    local pool = script.object:GetChild(EMPTY_POOL):GetChildren()
    for _, value in ipairs(pool) do
        local kc = value:GetChild(KEY_CURSOR)
        kc:AddCursorEventListener(Enum.CursorEventType.CursorClick, function(eventData) Click(kc) end)
        CreateKeyImage(kc, table.remove(bindable))
    end

    pool = script.object:GetChild(KEY_POOL):GetChildren()
    for _, value in ipairs(pool) do
        local kc = value:GetChild(KEY_CURSOR)
        kc:AddCursorEventListener(Enum.CursorEventType.CursorClick, function(eventData) Click(kc) end)
    end
end

function Click(key_cursor)
    if selected == nil then
        local key_image = key_cursor:GetChild(KEY_IMAGE)
        selected = {
            image = key_image,
            original_parent = key_cursor,
        }

        key_image.parent = Globals.global_ui

        script:EnableUpdate(true)
        return
    end

    local key_image = key_cursor:GetChild(KEY_IMAGE)
    if key_image then
        Swap(key_cursor, key_image)
    else
        Move(key_cursor)
    end

    script:EnableUpdate(false)
    
end

function Swap(key_cursor, key_cursor_key_image)
    if selected == nil then return end

    if IsKey(key_cursor) then
        ActivateText(key_cursor.parent:GetChild(KEY_TEXT))
        local temp = selected.image:GetChildren()
        Keybinds.Bind(tonumber(key_cursor.parent.name), tonumber(temp[#temp].name))
    else
        DeactivateText(key_cursor.parent:GetChild(KEY_TEXT))
    end

    if IsKey(selected.original_parent) then
        ActivateText(selected.original_parent.parent:GetChild(KEY_TEXT))
        local temp = key_cursor_key_image:GetChildren()
        Keybinds.Bind(tonumber(selected.original_parent.parent.name), tonumber(temp[#temp].name))
    else
        DeactivateText(selected.original_parent.parent:GetChild(KEY_TEXT))
    end

    local x,y = key_cursor:GetAnchoredPosition()
    local x2,y2 = selected.original_parent:GetAnchoredPosition()
    local image = selected.image
    local original_parent = selected.original_parent
    selected = nil
    image.parent = key_cursor
    key_cursor_key_image.parent = original_parent
    image:SetAnchoredPosition(x,y)
    key_cursor_key_image:SetAnchoredPosition(x2,y2)
end

function Move(key_cursor)
    if selected == nil then return end

    if IsKey(selected.original_parent) then
        DeactivateText(selected.original_parent.parent:GetChild(KEY_TEXT))
        Keybinds.Unbind(tonumber(selected.original_parent.parent.name))
    end

    if IsKey(key_cursor) then
        ActivateText(key_cursor.parent:GetChild(KEY_TEXT))
        local temp = selected.image:GetChildren()
        Keybinds.Bind(tonumber(key_cursor.parent.name), tonumber(temp[#temp].name))
    end

    local x,y = key_cursor:GetAnchoredPosition()
    local image = selected.image
    selected = nil
    image.parent = key_cursor
    image:SetAnchoredPosition(x,y)

end

function IsKey(key_cursor)
    if key_cursor.parent.name == EMPTY_KEY then
        return false
    end
    return true
end

function CancelSelection()
    if selected == nil then return end

    local image = selected.image
    local x,y = selected.original_parent:GetAnchoredPosition()
    image.parent = selected.original_parent
    selected = nil
    image:SetAnchoredPosition(x,y)
    script:EnableUpdate(false)

end


function OnUpdate()
    if selected == nil then return end

    local x, y = game.GetCursorUIPos()
    selected.image:SetAnchoredPosition(x - world_size_x/2 , y - world_size_y/2)
end