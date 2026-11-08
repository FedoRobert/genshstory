local Globals = require("Globals")

local last_click_time = 0
local double_click_interval = 0.3

function OnInit()
    script.object:AddCursorEventListener(
        Enum.CursorEventType.CursorClick,
        function(eventData)
            local current_time = os.clock()

            if current_time - last_click_time <= double_click_interval then
                last_click_time = 0

                local category = script.object.parent.name:match("^equipment_(.+)$")

                if category and Globals.equipment_script then
                    Globals.equipment_script:UnequipItem(category)
                end
            else
                last_click_time = current_time
            end
        end
    )
end