local Globals = require("Globals")
local move_left = false
local move_right = false

function SetMovement(left, right)
    move_left = left
    move_right = right
end


function OnEnable() 
    script.EnableUpdate(script, true)
end

function OnUpdate()
    local x, y = script.object:GetAnchoredPosition()

    if move_right and not move_left then
        x = math.min(x + 0.5, Globals.current_map_object.sizeDeltaX - script.object.sizeDeltaX)
    elseif move_left and not move_right then
        x = math.max(0, x - 0.5)
    end


    script.object:SetAnchoredPosition(x, y)
end
