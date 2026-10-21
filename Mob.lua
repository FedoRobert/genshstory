local Globals = require("Globals")
local move_left = false
local move_right = true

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
        x = x + 0.5
    elseif move_left and not move_right then
        x = x - 0.5
    end

    script.object:SetAnchoredPosition(x, y)
end
