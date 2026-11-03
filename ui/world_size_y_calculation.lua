Globals = require("Globals")

function OnInit()
    local _, y = script.object:GetSizeDelta()
    Globals.world_size_y = y
end
