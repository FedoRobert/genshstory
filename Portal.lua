local Globals = require("Globals")
function OnInit()

    local temp_x, temp_y = script.object:GetAnchoredPosition()
    local temp_width, temp_height = script.object:GetSizeDelta()
    table.insert(
        Globals.current_map_globals.Portals, 
        {
            x = temp_x,
            y = temp_y,
            width = temp_width,
            height = temp_height,
            object = script.object
        }
    )
    print(script.object)
end
