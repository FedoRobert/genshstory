local Globals = require("Globals")
local ItemDatabase = require("ItemDatabase")
local inactive_title_color = Color(152,159,165,255)
local active_tab
local selected_item = nil
local world_size_x = Globals.world_size_x
local world_size_y = Globals.world_size_y

local inventories = {
    equip = {},
    use = {},
    setup = {},
    etc = {},
    cash = {}
}
local inventory_size = 40

function EquipItem(category, image, x, y, item_id)
    return Globals.equipment_script:EquipItem(category, image, x, y, item_id)

end

function GetSelectedItem()
    return selected_item
end

function EquipDraggedItem(target_category)
    if selected_item == nil then return false end

    local slot = inventories[selected_item.category][selected_item.index]
    if slot == nil or slot.item == nil then return false end

    local item_data = ItemDatabase[slot.item]
    if item_data == nil or item_data.sub_category == nil then return false end

    if target_category ~= nil and item_data.sub_category ~= target_category then
        return false
    end

    local x = selected_item.original_x
    local y = selected_item.original_y

    slot.quantity_image.parent = slot.control
    slot.image.parent = slot.control
    local moving_item_id = selected_item.item
    local moving_image = slot.image

    selected_item = nil
    script:EnableUpdate(false)

    local swapped_control, old_item_id = EquipItem(item_data.sub_category, moving_image, x, y, moving_item_id)
    if swapped_control then
        slot.image = swapped_control
    end

    if old_item_id ~= nil then
        local old_data = ItemDatabase[old_item_id]
        slot.item = old_item_id
        slot.quantity_image.text = "1"
        slot.quantity_image:SetVisible(CalculateVisibility(old_data.category, 1))
        slot.image:SetVisible(true)
    else
        slot.item = nil
        slot.quantity_image.text = ""
        slot.quantity_image:SetVisible(false)
    end

    return true
end

function InitInventory(category, size)

    local cursor_event = script.object:GetChild(category)
    if cursor_event then
        cursor_event:AddCursorEventListener(
        Enum.CursorEventType.CursorClick,
        function(eventData)
            if active_tab then
                
                local new_tab = script.object:GetChild("title_" .. cursor_event.name)

                if new_tab == active_tab then
                    return
                end

                Globals.audio("page")
                local active_color = active_tab.imageColor
                active_tab.imageColor = inactive_title_color
                script.object:GetChild("inventory_" .. active_tab.name:match("^title_(.+)$")):SetVisible(false)

                active_tab = new_tab

                if active_tab then
                    active_tab.imageColor = active_color
                    script.object:GetChild("inventory_" .. active_tab.name:match("^title_(.+)$")):SetVisible(true)
                end
            end
        end
        )
    end
    

    local grid = script.object:GetChild("inventory_" .. category)
    inventories[category] = {}
    if grid then
        grid:RefreshItems(size, function(control, index)
            local slot_index = index + 1
            inventories[category][slot_index] = {
                control = control,
                image = control:GetChild("item_image"),
                quantity_image = control:GetChild("quantity_text"),
                item = nil
            }

            local last_click_time = 0
            local double_click_interval = 0.3

            control:GetChild("cursor_event"):AddCursorEventListener(
                Enum.CursorEventType.CursorClick,
                function(eventData)
                    local current_time = os.clock()

                    if current_time - last_click_time <= double_click_interval then
                        last_click_time = 0
                        EquipDraggedItem()
                    else
                        last_click_time = current_time
                        PlaceItem(category, control)
                    end
                end
            )
        end)
    end
    
end

function SelectItem(category, control)
    local grid = script.object:GetChild("inventory_" .. category)
    local index
    if grid then
        index = grid:GetItemIndex(control) + 1
    end
    local slot = inventories[category][index]

    if slot == nil or slot.item == nil then return end

    selected_item = {
        category = category,
        index = index,
        item = slot.item,
        image = slot.image,
        quantity_image = slot.quantity_image,
        quantity = slot.quantity_image.text,
        original_x = slot.image.anchoredPositionX,
        original_y = slot.image.anchoredPositionY
    }

    slot.quantity_image.parent = script.object.parent
    slot.image.parent = script.object.parent
    script:EnableUpdate(true)
end

function PlaceItem(category, control)
    if selected_item == nil then
        SelectItem(category, control)
        return
    end

    local grid = script.object:GetChild("inventory_" .. category)
    local index
    if grid then
        index = grid:GetItemIndex(control) + 1
    end
    local target = inventories[category][index]

    -- Clicking the original slot
    if selected_item.category == category and selected_item.index == index then
        CancelSelection()
        return
    end

    -- Don't overwrite an occupied slot.
    if target == nil then return end

    local source = inventories[selected_item.category][selected_item.index]

    local moving_item = selected_item.item
    local moving_quantity = selected_item.quantity_image.text
    local target_item = target.item
    local target_quantity = target.quantity_image.text

    selected_item.image:SetVisible(false)
    selected_item.quantity_image.text = ""
    selected_item.image.parent = source.control
    selected_item.quantity_image.parent = source.control
    selected_item.image:SetAnchoredPosition(selected_item.original_x, selected_item.original_y)
    selected_item.quantity_image:SetAnchoredPosition(selected_item.original_x, selected_item.original_y)
    selected_item.image:SetAsLastSibling()
    selected_item.quantity_image:SetAsLastSibling()

    ReplaceSlotItem(target, moving_item, moving_quantity)

    if target_item ~= nil then
        ReplaceSlotItem(source, target_item, target_quantity)
    else
        source.image:SetVisible(false)
        source.quantity_image.text = ""
        source.item = nil
    end

    selected_item = nil
    script:EnableUpdate(false)
end

function CancelSelection()
    if selected_item == nil then return end

    local source = inventories[selected_item.category][selected_item.index]

    selected_item.image.parent = source.control
    selected_item.quantity_image.parent = source.control
    selected_item.image:SetAnchoredPosition(selected_item.original_x, selected_item.original_y)
    selected_item.quantity_image:SetAnchoredPosition(selected_item.original_x, selected_item.original_y)
    selected_item.image:SetAsLastSibling()
    selected_item.quantity_image:SetAsLastSibling()

    selected_item = nil
    script:EnableUpdate(false)
end

function ReplaceSlotItem(slot, item_id, quantity)
    local item_data = ItemDatabase[item_id]

    local x, y = slot.image:GetAnchoredPosition()
    game.DestroyClientUIControl(slot.image)
    local image = game.InstantiateClientUIControl(item_data.image_index, slot.control)

    image:SetAnchoredPosition(x, y)
    image:SetAsLastSibling()

    slot.image = image
    slot.item = item_id
    slot.quantity_image.text = quantity
    slot.quantity_image:SetVisible(CalculateVisibility(item_data.category, tonumber(quantity)))
    slot.quantity_image:SetAsLastSibling()
end

function AddItem(item_id, amount)
    local item_data = ItemDatabase[item_id]
    if item_data == nil or amount <= 0 then return end

    local inventory = inventories[item_data.category]
    if inventory == nil then return end

    local remaining = amount

    if item_data.stackable then
        for i, slot in ipairs(inventory) do
            if slot.item == item_id and tonumber(slot.quantity_image.text) < item_data.max_stack then
                local space = item_data.max_stack - slot.quantity_image.text
                local added = math.min(remaining, space)
                slot.quantity_image.text = tostring(tonumber(slot.quantity_image.text) + added)
                remaining = remaining - added

                if remaining <= 0 then
                    return true
                end
            end
        end
    end

    for _, slot in ipairs(inventory) do
        if slot.item == nil then
            local stack_amount = item_data.stackable and math.min(remaining, item_data.max_stack) or 1

            slot.item = item_id
            slot.quantity_image.text = tostring(stack_amount)

            local x, y = slot.image:GetAnchoredPosition()
            game.DestroyClientUIControl(slot.image)

            slot.image = game.InstantiateClientUIControl(item_data.image_index, slot.control)
            slot.image:SetAnchoredPosition(x, y)
            slot.quantity_image:SetVisible(CalculateVisibility(item_data.category, stack_amount))
            slot.image:SetAsLastSibling()
            slot.quantity_image:SetAsLastSibling()

            remaining = remaining - stack_amount

            if remaining <= 0 then
                return true
            end
        end
    end

    
    -- FIXME: if no slots left, check BEFORE starting giving PORTIONS of it.
    return false
end

function DeleteItemFromSlot(category, control)
    local grid = script.object:GetChild("inventory_" .. category)
    local index
    if grid then
        index = grid:GetItemIndex(control)
    end
    if index == nil then return end
    local slot = inventories[category][index + 1]
    if slot == nil or slot.item == nil then return end
    slot.image:SetVisible(false)
    slot.quantity_image.text = ""
    slot.item = nil
end

function DeleteItemById(item_id)
    for category, slots in pairs(inventories) do
        for _, slot in ipairs(slots) do
            if slot.item == item_id then
                DeleteItemFromSlot(category, slot.control)
                return true
            end
        end
    end
    return false
end

function CalculateVisibility(category, amount)
    if (category == "equip" or category == "cash") and amount <= 1 then
        return false
    end
    return true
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

function DragWindow(eventData)
    CancelSelection()
end

function OnInit()

    active_tab = script.object:GetChild("title_equip")

    --[[script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardCraftspersonKey16Down,
        function()
            OpenCloseWindow()
            return true
        end
    )

    --[[script.object:GetChild("cursor_background"):AddCursorEventListener(
        Enum.CursorEventType.CursorClick,
        function(eventData)
            if selected_item == nil then return end

            local source = inventories[selected_item.category][selected_item.index]

            source.item = nil
            source.image:SetVisible(false)
            source.quantity_image.text = ""
            source.image.parent = source.control
            source.image:SetAsLastSibling()
            source.image:SetAnchoredPosition(selected_item.original_x, selected_item.original_y)
            selected_item = nil
            script:EnableUpdate(false)
        end
    )   ]]

    Globals.inventory_script = script

    InitInventory("equip", inventory_size)
    InitInventory("use", inventory_size)
    InitInventory("setup", inventory_size)
    InitInventory("etc", inventory_size)
    InitInventory("cash", inventory_size)

    

end

function OnStart()
    AddItem(1001, 105)
    AddItem(1002, 5)
    AddItem(1002, 1)
    AddItem(1001, 0)

end

function OnUpdate()
    if selected_item == nil then return end

    local x, y = game.GetCursorUIPos()
    selected_item.image:SetAnchoredPosition(x - world_size_x/2 , y - world_size_y/2)
    selected_item.quantity_image:SetAnchoredPosition(x - world_size_x/2 , y - world_size_y/2)
end
