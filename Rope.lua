local Globals = require("Globals")
function OnInit()

    local temp_x, temp_y = script.object:GetAnchoredPosition()
    local temp_width, temp_height = script.object:GetSizeDelta()
    table.insert(
        -- INVERTED BECAUSE OF IMAGE 90 DEGREE ROTATION ON UI
        Globals.current_map_globals.Ropes, 
        {
            x = temp_x,
            y = temp_y,
            width = temp_height,
            height = temp_width
        }
    )
end
