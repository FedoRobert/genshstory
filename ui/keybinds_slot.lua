local Globals = require("Globals")
local world_size_x = Globals.world_size_x
local world_size_y = Globals.world_size_y

local selected_key = nil

function OnInit() 
    local cursor = script.object:GetChild("key_image_cursor")
    cursor:AddCursorEventListener(Enum.CursorEventType.CursorClick, function() 
        if selected_key == nil then
            selected_key = {
                original_x = cursor.anchoredPositionX,
                original_y = cursor.anchoredPositionY,
                original_parent = cursor.parent,
            }

            script.object.parent = Globals.global_ui
            script:EnableUpdate(true)
        end
        
    end)
end

function OnUpdate()
    if selected_key == nil then return end

    local x, y = game.GetCursorUIPos()
    script.object:SetAnchoredPosition(x - world_size_x/2 , y - world_size_y/2)
end