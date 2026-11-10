local Globals = require("Globals")
local equipments = {}
local equipped_items = {}

function InitEquipment()
    equipments["hat"] = script.object:GetChild("equipment_hat"):GetChild("item_image")
    equipments["top"] = script.object:GetChild("equipment_top"):GetChild("item_image")
    equipments["weapon"] = script.object:GetChild("equipment_weapon"):GetChild("item_image")
end

function EquipItem(category, image, old_x, old_y, item_id)
    local target = equipments[category]
    if target == nil then return end
    local x, y = target:GetAnchoredPosition()
    local image_parent = image.parent

    image.parent = target.parent
    image:SetAnchoredPosition(x, y)
    image:SetVisible(true)
    image:SetAsLastSibling()

    target.parent = image_parent
    target:SetAnchoredPosition(old_x, old_y)
    equipments[category] = image

    local old_item_id = equipped_items[category]
    equipped_items[category] = item_id

    return target, old_item_id
end

function UnequipItem(category)
    local item_id = equipped_items[category]
    if item_id == nil then return false end

    if Globals.inventory_script and Globals.inventory_script:AddItem(item_id, 1) then
        equipped_items[category] = nil

        if equipments[category] then
            equipments[category]:SetVisible(false)
        end
        return true
    end

    return false
end

function OpenCloseWindow()
    if script.object.visible then
        script.object:SetVisible(false)
        Globals.audio("ui_window")
    else
        script.object:SetAsLastSibling()
        script.object:SetVisible(true)
        Globals.audio("ui_window")
    end
end

function OnInit()

    --[[script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardCharacterSkill1KeyDown,
        function()
            OpenCloseWindow()
            return true
        end
    )]]

    Globals.equipment_script = script

    --[[script.object:GetChild("cursor_background"):AddCursorEventListener(
        Enum.CursorEventType.CursorClick,
        function(eventData)
            -- NOTHING FOR NOW
        end
    )]]

    InitEquipment()

end