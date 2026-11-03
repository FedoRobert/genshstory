Globals = require("Globals")

function OnInit()
    local x, _ = script.object:GetSizeDelta()
    Globals.world_size_x = x
end
