local Globals = require("Globals")
local Keybinds = require("Keybinds")
local selected_key = nil

function InitKeys()
    local children = script.object:GetChildren()
    for _, value in ipairs(children) do
        if value.name == "Key" then
            local cursor = value:GetChild("key_cursor")
            if cursor ~= nil then
                cursor:AddCursorEventListener(Enum.CursorEventType.CursorClick, function() 
                if selected_key == nil then
                    selected_key = {
                        original_x = cursor.anchoredPositionX,
                        original_y = cursor.anchoredPositionY,
                        original_parent = cursor.parent,
                    }

                    script.object.parent = Globals.global_ui
                    script:EnableUpdate(true)
                else
                    local img = cursor:GetChild("Key-Image")
                    if img ~= nil then
                        -- TODO: Change it to new selected and move the image back to a free slot on not binded + Set Keybind
                    else
                        -- TODO: Set keybind
                    end
                end
                
            end)
            end
        end 
    end
end

function OnInit() 
    InitKeys()
end