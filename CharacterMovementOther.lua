-- BY ROBBIE
local Globals = require("Globals")

local move_right = false
local move_left = false
local jump = false

local velocity_y = 0
local gravity = -1
local jump_force = 15
local grounded = true
local grounded_platform = nil

local target_x = 0
local target_y = 0
local smoothing = 0.1
local has_target_position = false
local snapshot_pending = false
local target_velocity_y = 0
local target_grounded = false
local target_grounded_platform = nil

function OnEnable()
    script.EnableUpdate(script, true)
end

--------------------------------------------------------------------------------
function ChangeMovement(move_where, move_boolean)
    if move_where == 0 then
        move_right = move_boolean
    elseif move_where == 1 then
        move_left = move_boolean
    end
end

function SetGrounded(bool)
    grounded = bool
end

function SetVelocityY(value)
    velocity_y = value
end

function SetJumping(bool)
    jump = bool
end

function SetGroundedPlatform(integer)
    grounded_platform = integer
end

function GetMoveRight()
    return move_right
end

function GetMoveLeft()
    return move_left
end

function GetGrounded()
    return grounded
end

function GetVelocityY()
    return velocity_y
end

function GetJumping()
    return jump
end

function GetGroundedPlatform()
    return grounded_platform
end

function SetTargetPosition(x, y, vel_y, gr, gr_pl)
    target_x = x
    target_y = y
    target_velocity_y = vel_y
    target_grounded = gr
    target_grounded_platform = gr_pl

    if target_grounded_platform == 0 then
        target_grounded_platform = nil
    end

    has_target_position = true
    snapshot_pending = true
end

--------------------------------------------------------------------------------
function OnUpdate()

    if snapshot_pending then
        velocity_y = target_velocity_y
        grounded = target_grounded
        grounded_platform = target_grounded_platform
        snapshot_pending = false
    end

    local player_x, player_y = script.object:GetAnchoredPosition()

    local platforms = Globals.current_map_globals.Platforms

    -- Jump
    if grounded and jump then
        velocity_y = jump_force
        grounded = false
        grounded_platform = nil
    end

    -- Horizontal movement: move only this player model
    if move_right and not move_left then
        player_x = math.min(player_x + 4, Globals.current_map_object.sizeDeltaX - script.object.sizeDeltaX)
    elseif move_left and not move_right then
        player_x = math.max(player_x - 4, 0)
    end

    -- Check whether the player is still above their platform
    if grounded and grounded_platform ~= nil then
        local platform = platforms[grounded_platform]

        if platform == nil then
            grounded = false
            grounded_platform = nil
        else
            local player_center_x = player_x + (Globals.player_width / 2)
            local platform_left = platform.x
            local platform_right = platform.x + platform.width

            local horizontal_overlap =
                player_center_x >= platform_left and
                player_center_x <= platform_right

            if not horizontal_overlap then
                grounded = false
                grounded_platform = nil
            end
        end
    end

    -- Gravity and platform collisions
    if not grounded then
        local previous_y = player_y

        velocity_y = velocity_y + gravity
        local new_y = player_y + velocity_y

        grounded = false

        for i, platform in ipairs(platforms) do
            local platform_left = platform.x
            local platform_right = platform.x + platform.width
            local player_center_x = player_x + (Globals.player_width / 2)

            local horizontal_overlap =
                player_center_x >= platform_left and
                player_center_x <= platform_right

            if horizontal_overlap then
                -- Landing on top
                if velocity_y < 0 then
                    local platform_top =
                        platform.y + platform.height

                    local previous_bottom = previous_y
                    local new_bottom = new_y

                    if previous_bottom >= platform_top
                        and new_bottom <= platform_top then

                        new_y = platform_top
                        velocity_y = 0
                        grounded = true
                        grounded_platform = i
                        break
                    end
                end

                -- Hitting the underside
                if velocity_y > 0 then
                    local previous_top = previous_y + Globals.player_height
                    local new_top = new_y + Globals.player_height
                    local platform_bottom = platform.y

                    if previous_top <= platform_bottom
                        and new_top >= platform_bottom then

                        new_y = platform_bottom - Globals.player_height
                        velocity_y = 0
                        break
                    end
                end
            end
        end

        player_y = new_y
    end

    -- Apply position to this player only
    if has_target_position then
        local dx = target_x - player_x
        local dy = target_y - player_y

        -- If the discrepancy is tiny, finish the correction.
        if math.abs(dx) < 1 and math.abs(dy) < 1 then
            player_x = target_x
            player_y = target_y
        else
            player_x = player_x + dx * smoothing
            player_y = player_y + dy * smoothing
        end
    end
    
    script.object:SetAnchoredPosition(player_x, player_y)
end
--------------------------------------------------------------------------------