local Globals = require("Globals")
local inactive_title_color = Color(152,159,165,255)
local active_title_color = Color(76,154,227,255)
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

function InitInventory(category, size)

    local cursor_event = script.object:GetChild(category)
    cursor_event:AddCursorEventListener(
        Enum.CursorEventType.CursorClick,
        function(eventData)
            active_tab.imageColor = inactive_title_color
            script.object:GetChild("inventory_" .. active_tab.name:match("^title_(.+)$")):SetVisible(false)
            CancelSelection()

            active_tab = script.object:GetChild("title_" .. cursor_event.name)

            active_tab.imageColor = active_title_color
            script.object:GetChild("inventory_" .. active_tab.name:match("^title_(.+)$")):SetVisible(true)
        end
    )

    local grid = script.object:GetChild("inventory_" .. category)
    inventories[category] = {}
    grid:RefreshItems(size, function(control, index)
        local slot_index = index + 1
        inventories[category][slot_index] = {
            control = control,
            image = control:GetChild("item_image"),
            item = nil
        }

        local last_click_time = 0
        local double_click_interval = 0.3

        control:GetChild("cursor_event"):AddCursorEventListener(
            Enum.CursorEventType.CursorClick,
            function(eventData)
                print("trying")
                local current_time = os.clock()

                if current_time - last_click_time <= double_click_interval then
                    last_click_time = 0
                    local slot = inventories[category][slot_index]

                    if slot.item ~= nil then
                        print("Double-clicked item:", slot.item)
                        --DeleteItemFromSlot(category, slot.control)
                    end

                else
                    last_click_time = current_time
                    PlaceItem(category, control)
                end
            end
        )
    end)
end

function SelectItem(category, control)
    local grid = script.object:GetChild("inventory_" .. category)
    local index = grid:GetItemIndex(control) + 1
    local slot = inventories[category][index]

    if slot == nil or slot.item == nil then return end

    selected_item = {
        category = category,
        index = index,
        item = slot.item,
        image = slot.image,
        original_x = slot.image.anchoredPositionX,
        original_y = slot.image.anchoredPositionY
    }

    slot.image.parent = script.object.parent
    script:EnableUpdate(true)
end

function PlaceItem(category, control)
    if selected_item == nil then
        SelectItem(category, control)
        return
    end

    local grid = script.object:GetChild("inventory_" .. category)
    local index = grid:GetItemIndex(control) + 1
    local target = inventories[category][index]

    -- Clicking the original slot
    if selected_item.category == category and selected_item.index == index then
        CancelSelection()
        return
    end

    -- Don't overwrite an occupied slot.
    if target == nil or target.item ~= nil then return end

    local source = inventories[selected_item.category][selected_item.index]

    selected_item.image:SetVisible(false)
    selected_item.image.parent = source.control
    selected_item.image:SetAnchoredPosition(selected_item.original_x, selected_item.original_y)
    selected_item.image:SetAsLastSibling()

    local image = game.InstantiateClientUIControl(selected_item.image.prefabIndex, target.control)

    local target_x, target_y = target.image:GetAnchoredPosition()
    game.DestroyClientUIControl(target.image)
    image:SetAnchoredPosition(target_x, target_y)
    image:SetAsLastSibling()
    target.image = image
    target.item = selected_item.item

    source.image:SetVisible(false)
    source.item = nil

    selected_item = nil
    script:EnableUpdate(false)
end

function CancelSelection()
    if selected_item == nil then return end

    local source = inventories[selected_item.category][selected_item.index]

    selected_item.image.parent = source.control
    selected_item.image:SetAnchoredPosition(selected_item.original_x, selected_item.original_y)
    selected_item.image:SetAsLastSibling()

    selected_item = nil
    script:EnableUpdate(false)
end

function AddItem(category, item)
    -- ITEM: item_id, image_index
    for i, slot in ipairs(inventories[category]) do
        if slot.item == nil then
            slot.item = item.item_id
            local x,y = slot.image:GetAnchoredPosition()
            game.DestroyClientUIControl(slot.image)
            slot.image = game.InstantiateClientUIControl(item.image_index, slot.control)
            slot.image:SetAnchoredPosition(x,y)
            slot.image:SetAsLastSibling()
            return i
        end
    end

    return nil
end

function DeleteItemFromSlot(category, control)
    local grid = script.object:GetChild("inventory_" .. category)
    local index = grid:GetItemIndex(control)
    if index == nil then return end
    local slot = inventories[category][index + 1]
    if slot == nil or slot.item == nil then return end
    slot.image:SetVisible(false)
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

function OnInit()

    active_tab = script.object:GetChild("title_equip")

    script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardCraftspersonKey16Down,
        function()
            if script.object.visible then
                script.object:SetVisible(false)
            else
                script.object:SetAsLastSibling()
                script.object:SetVisible(true)
            end
            return true
        end
    )

    script.object:GetChild("cursor_header"):AddCursorEventListener(
        Enum.CursorEventType.CursorDrag,
        function(eventData)
            if not eventData.dragging then
                return
            end

            local dx, dy = eventData:GetUIPosDelta()
            local x, y = script.object:GetAnchoredPosition()
            script.object:SetAnchoredPosition(x + dx, y + dy)
        end
    )

    script.object:GetChild("cursor_close_inventory"):AddCursorEventListener(
        Enum.CursorEventType.CursorClick,
        function(eventData)
            script.object:SetVisible(false)
        end
    )

    script.object:GetChild("cursor_background"):AddCursorEventListener(
    Enum.CursorEventType.CursorClick,
    function(eventData)
        if selected_item == nil then return end

        local source = inventories[selected_item.category][selected_item.index]

        source.item = nil
        source.image:SetVisible(false)
        source.image.parent = source.control
        source.image:SetAsLastSibling()
        source.image:SetAnchoredPosition(selected_item.original_x, selected_item.original_y)
        selected_item = nil
        script:EnableUpdate(false)
    end
)

    InitInventory("equip", inventory_size)
    InitInventory("use", inventory_size)
    InitInventory("setup", inventory_size)
    InitInventory("etc", inventory_size)
    InitInventory("cash", inventory_size)

    

end

function OnStart()
    AddItem("equip", {item_id = 0, image_index = 1073743509})
    AddItem("equip", {item_id = 0, image_index = 1073743509})
    AddItem("equip", {item_id = 0, image_index = 1073743509})
    AddItem("cash", {item_id = 0, image_index = 1073743509})
    AddItem("etc", {item_id = 0, image_index = 1073743509})
    AddItem("etc", {item_id = 0, image_index = 1073743509})
end

function OnUpdate()
    if selected_item == nil then return end

    local x, y = game.GetCursorUIPos()
    selected_item.image:SetAnchoredPosition(x - world_size_x/2 , y - world_size_y/2)
end
