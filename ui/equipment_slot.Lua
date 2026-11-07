local last_click_time = 0
local double_click_interval = 0.3

function OnInit()
    script.object:AddCursorEventListener(
        Enum.CursorEventType.CursorClick,
        function(eventData)
            --[[local current_time = os.clock()

            if current_time - last_click_time <= double_click_interval then
                last_click_time = 0
                local slot = inventories[category][slot_index]

                if slot.item ~= nil then
                
                end

            else
                last_click_time = current_time

            end]]
        end
    )
end