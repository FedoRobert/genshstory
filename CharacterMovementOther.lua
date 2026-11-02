-- BY ROBBIE
local Globals = require("Globals")

local move_right = false
local move_left = false
local jump = false

local velocity_y = 0
local gravity = -1
local max_fall_speed = -18
local jump_force = 15
local grounded = true
local ducking = false
local grounded_platform = nil
local ignored_platform = nil

local target_x = 0
local target_y = 0
local smoothing = 0.25
local has_target_position = false
local snapshot_pending = false
local target_velocity_y = 0
local target_grounded = false
local target_grounded_platform = nil
local is_climbing_rope = false
local climbing_rope = nil
local rope_up = false
local rope_down = false
local rope_climb_speed = 4

local is_knocked_back = false
local knockback_speed_x = 0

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

function SetClimbingRope(bool)
    is_climbing_rope = bool

    if not bool then
        climbing_rope = nil
    else
        is_knocked_back = false
        knockback_speed_x = 0
    end
end

function SetClimbingRopeRope(rope)
        local temp = Globals.current_map_globals.Ropes[rope]
        if not temp then return end
        climbing_rope = temp
        grounded = false
        grounded_platform = nil
        velocity_y = 0
        is_knocked_back = false
        knockback_speed_x = 0
end

function SetRopeUp(up)
    rope_up = up
end

function SetRopeDown(down)
    rope_down = down
end

function GetClimbingRope()
    return is_climbing_rope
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

function SetDucking(bool)
    ducking = bool
end

function GetDucking()
    return ducking
end

function ApplyKnockback(dir, force_x, force_y)
    is_knocked_back = true
    knockback_speed_x = (force_x or 6) * dir
    velocity_y = force_y or 10
    grounded = false
    grounded_platform = nil
    is_climbing_rope = false
    climbing_rope = nil
end

local function UpdateRopeMovement(player_x, player_y, fps_scale)
    if not is_climbing_rope or not climbing_rope then
        return player_x, player_y
    end

    local rope = climbing_rope

    -- Keep the player centered on the rope.
    player_x = rope.x + rope.width / 2
        - Globals.player_width / 2

    -- Use the player's center as the climbing position.
    local player_center_y = player_y + Globals.player_height / 2

    if rope_up then
        player_center_y = math.min(
            player_center_y + rope_climb_speed * fps_scale,
            rope.y + rope.height
        )
    elseif rope_down then
        local next_y = player_center_y - rope_climb_speed * fps_scale

        if next_y <= rope.y then
            player_center_y = rope.y
            is_climbing_rope = false
            climbing_rope = nil
            grounded = false
            grounded_platform = nil
            velocity_y = 0
        else
            player_center_y = next_y
        end
    end

    player_y = player_center_y - Globals.player_height / 2

    return player_x, player_y
end

--------------------------------------------------------------------------------
function OnUpdate()

    if snapshot_pending then
        if not is_climbing_rope then
            velocity_y = target_velocity_y
            grounded = target_grounded
            grounded_platform = target_grounded_platform
        end
        
        snapshot_pending = false
    end

    local player_x, player_y = script.object:GetAnchoredPosition()
    local fps_scale = 60 / math.max(Globals.fps or 60, 1)
    local platforms = Globals.current_map_globals.Platforms

    -- Rope movement
    if is_climbing_rope then
        player_x, player_y = UpdateRopeMovement(player_x, player_y, fps_scale)
    end

    -- Jump / drop-through
    if grounded and jump and not is_climbing_rope then
        if ducking then
            local current_platform = grounded_platform
                and platforms[grounded_platform]

            local lower_platform_exists = false

            if current_platform then
                -- Both coordinates are map-local in this script.
                local player_center_x =
                    player_x + (Globals.player_width / 2)

                local current_platform_top =
                    current_platform.y + current_platform.height

                for i, platform in ipairs(platforms) do
                    local platform_top =
                        platform.y + platform.height

                    local horizontal_overlap =
                        player_center_x >= platform.x
                        and player_center_x <= platform.x + platform.width

                    if i ~= grounded_platform
                        and horizontal_overlap
                        and platform_top < current_platform_top then

                        lower_platform_exists = true
                        break
                    end
                end
            end

            if lower_platform_exists then
                ignored_platform = grounded_platform
                grounded = false
                grounded_platform = nil
                velocity_y = 0
            end
            -- No lower platform: remain grounded.
        else
            velocity_y = jump_force
            grounded = false
            grounded_platform = nil
        end
    end

    if not is_climbing_rope then
        if is_knocked_back then
            if not grounded then
                player_x = player_x + (knockback_speed_x * fps_scale)
                player_x = math.max(0, math.min(player_x, Globals.current_map_object.sizeDeltaX - script.object.sizeDeltaX))
                knockback_speed_x = knockback_speed_x * (0.95 ^ fps_scale)
            else
                is_knocked_back = false
                knockback_speed_x = 0
            end
        else
            -- Horizontal movement: move only this player model
            if move_right and not move_left then
                player_x = math.min(
                    player_x + 4 * fps_scale, 
                    Globals.current_map_object.sizeDeltaX - script.object.sizeDeltaX
                )
            elseif move_left and not move_right then
                player_x = math.max(player_x - 4 * fps_scale, 0)
            end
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

        velocity_y = math.max(velocity_y + (gravity * fps_scale), max_fall_speed)
        local new_y = player_y + velocity_y * fps_scale

        grounded = false

        for i, platform in ipairs(platforms) do
            local platform_left = platform.x
            local platform_right = platform.x + platform.width
            local player_center_x = player_x + (Globals.player_width / 2)

            local horizontal_overlap =
                player_center_x >= platform_left and
                player_center_x <= platform_right

            if horizontal_overlap and i ~= ignored_platform then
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
        -- Stop ignoring the platform after passing below its top.
        if ignored_platform ~= nil then
            local platform = platforms[ignored_platform]

            if platform and player_y < platform.y + platform.height then
                ignored_platform = nil
            end
        end
    end

    end
    
    -- Apply position to this player only
    if has_target_position then
        local dx = target_x - player_x
        local dy = target_y - player_y
        local frame_smoothing = 1 - (1 - smoothing) ^ fps_scale

        -- If the discrepancy is tiny, finish the correction.
        if math.abs(dx) < 1 and math.abs(dy) < 1 then
            player_x = target_x
            player_y = target_y
        else
            player_x = player_x + dx * frame_smoothing
            player_y = player_y + dy * frame_smoothing
        end
    end
    
    script.object:SetAnchoredPosition(player_x, player_y)
end
--------------------------------------------------------------------------------