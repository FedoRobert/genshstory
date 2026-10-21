-- BY ROBBIE
local Globals = require("Globals")
local move_right = 0
local move_left = 0
local jump = false
local frame_counter = 0
local player_width = 130
local player_height = 160

local velocity_y = 0
local gravity = -1
local jump_force = 15
local grounded = true
local grounded_platform = nil


--[[
    TODO:
    Add Y axis MAP barrier (cant look after that barrier)
    Add Y axis PLAYER barrier (cant move after)
]]
--------------------------------------------------------------------------------
function ChangeMovement(move_where, move_boolean)
    frame_counter = 0
    if move_where == 0 then
        move_right = move_boolean
    elseif move_where == 1 then
        move_left = move_boolean
    end

    return true
end
--------------------------------------------------------------------------------
function OnInit()
    
end
--------------------------------------------------------------------------------
function OnEnable()

    script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardCraftspersonKey39Down,
        function()
            return ChangeMovement(0, 1)
        end
    )

    script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardCraftspersonKey39Up,
        function()
            return ChangeMovement(0, 0)
        end
    )

    script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardCraftspersonKey38Down,
        function()
            return ChangeMovement(1, 1)
        end

    )

    script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardCraftspersonKey38Up,
        function()
            return ChangeMovement(1, 0)
        end
    )

    script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardCraftspersonKey36Down,
        function()
            jump = true
            return true
        end
    )

    script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardCraftspersonKey36Up,
        function()
            jump = false
            return true
        end
    )

    script.EnableUpdate(script, true)
end
--------------------------------------------------------------------------------
function OnUpdate()
    local map = Globals.current_map_object
    local x, y = map:GetAnchoredPosition()
    local player_x, player_y = script.object:GetAnchoredPosition()

    -- Jump:
    if grounded and jump then
        velocity_y = jump_force
        grounded = false
        grounded_platform = nil
    end

    if grounded and grounded_platform ~= nil then

        local player_center_x = player_x + (player_width / 2)
        local platform_left = grounded_platform.x + x
        local platform_right = grounded_platform.x + grounded_platform.width + x

        local horizontal_overlap =
            player_center_x >= platform_left and
            player_center_x <= platform_right

        if not horizontal_overlap then
            grounded = false
            grounded_platform = nil
        end
    end

    -- Gravity:
    if not grounded then
        local previous_y = player_y
        velocity_y = velocity_y + gravity 
        local new_y = player_y + velocity_y
        grounded = false

        for _, platform in ipairs(Globals.current_map_globals.Platforms) do

            local platform_left = platform.x + x
            local platform_right = platform.x + platform.width + x
            local player_center_x = player_x + (player_width / 2)

            local horizontal_overlap = player_center_x >= platform_left and player_center_x <= platform_right

            if horizontal_overlap then

                if velocity_y < 0 then
                    
                    local platform_top = platform.y + y + platform.height
                    local previous_bottom = previous_y
                    local new_bottom = new_y

                    if previous_bottom >= platform_top and new_bottom <= platform_top then
                        new_y = platform_top
                        velocity_y = 0
                        grounded = true
                        grounded_platform = platform
                        break

                    end
                end

                if velocity_y > 0 then
                    
                    local previous_top = previous_y + player_height
                    local new_top = new_y + player_height
                    local platform_bottom = platform.y + y

                    if previous_top <= platform_bottom and new_top >= platform_bottom then
                        new_y = platform_bottom - player_height
                        velocity_y = 0
                        break
                    end
                end
            end
        end

        player_y = new_y
    end

    -- Move map
    local size_x, size_y = map:GetSizeDelta()
    local world_center_x = Globals.world_size_x / 2
    local player_center_target_x = world_center_x - player_width / 2
    local dead_zone_left = Globals.world_size_x * 0.40
    local dead_zone_right = Globals.world_size_x * 0.60 - player_width

    -- MOVE RIGHT --------------------------------------
    if move_right == 1 and move_left == 0 then

        if player_x + player_width < dead_zone_right then
        --if player_x < player_center_target_x then
            player_x = math.min(player_x + 4, dead_zone_right - player_width)
            --player_x = math.min(player_x + 4, player_center_target_x)
        else
            local new_x = math.max(x - 4, Globals.world_size_x - size_x)
            if new_x ~= x then
                x = new_x
            else 
                player_x = math.min(player_x + 4, Globals.world_size_x - player_width)
            end
        end
        
    -- MOVE LEFT --------------------------------------
    elseif move_left == 1 and move_right == 0 then

        if player_x > dead_zone_left then
            player_x = math.max(player_x - 4, dead_zone_left)
        --if player_x > player_center_target_x then
            --player_x = math.max(player_x - 4, player_center_target_x)
        else
            local new_x = math.min(x + 4, 0)
            if new_x ~= x then
                x = new_x
            else 
                player_x = math.max(player_x - 4, 0)
            end
        end
        
    end

    -- Apply positions
    map:SetAnchoredPosition(x, y)
    script.object:SetAnchoredPosition(player_x, player_y)

end
--------------------------------------------------------------------------------