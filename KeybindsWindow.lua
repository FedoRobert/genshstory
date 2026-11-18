local Globals = require("Globals")
local Keybinds = require("Keybinds")
local world_size_x = Globals.world_size_x
local world_size_y = Globals.world_size_y

local KEY_IMAGE = "Key-Image"
local KEY_CURSOR = "key_cursor"
local KEY_IMAGE_TEXT = "key_image_text"
local EMPTY_POOL = "Empty_Pool"
local EMPTY_KEY = "Empty_Key"
local empty_slots = {}
local selected = nil

function InitUI()
    local pool = script.object:GetChild(EMPTY_POOL)
    for _, value in ipairs(pool) do
        local kc = value:GetChild(KEY_CURSOR)

        kc:AddCursorEventListener(Enum.CursorEventType.Click, function(eventData) Click(kc) end)

        if kc:GetChild(KEY_IMAGE) == nil then
            table.insert(empty_slots, value)
        end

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
    
end

function Swap(key_cursor, key_cursor_key_image)
    if selected == nil then return end

    if IsKey(selected.original_parent) then
        Keybinds.Unbind(selected.original_parent.parent.name)
    end

    if IsKey(key_cursor) then
        Keybinds.Unbind(key_cursor.parent.name)
        Keybinds.Bind(key_cursor.parent.name, Keybinds.actions[selected.image:GetChild(KEY_IMAGE_TEXT).text])
    end

    if IsKey(selected.original_parent) then
        Keybinds.Bind(selected.original_parent.parent.name, Keybinds.actions[key_cursor_key_image:GetChild(KEY_IMAGE_TEXT).text])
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
        Keybinds.Unbind(selected.original_parent.parent.name)
    end

    if IsKey(key_cursor) then
        Keybinds.Bind(key_cursor.parent.name, Keybinds.actions[selected.image:GetChild(KEY_IMAGE_TEXT).text])
    end

    local x,y = key_cursor:GetAnchoredPosition()
    local image = selected.image
    selected = nil
    image.parent = key_cursor
    image:SetAnchoredPosition(x,y)

end

function IsKey(key_cursor)
    if key_cursor.parent == EMPTY_KEY then
        return false
    end
    return true
end


function OnUpdate()
    if selected == nil then return end

    local x, y = game.GetCursorUIPos()
    selected.image:SetAnchoredPosition(x - world_size_x/2 , y - world_size_y/2)
end