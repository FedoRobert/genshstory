-- BY ROBBIE
local Globals = require("Globals")
local move_right = false
local move_left = false
local jump = false
local ducking = false
local wants_to_duck = false
local frame_counter = 0
local fps_counter = 0

local velocity_y = 0
local gravity = -1
local jump_force = 15
local grounded = true
local grounded_platform = nil
local ignored_platform = nil

local camera_velocity_x = 0
local camera_acceleration = 0.5
local camera_max_speed = 4

local camera_velocity_y = 0
local camera_acceleration_y = 0.5
local camera_max_speed_y = 6

local climbing_rope = nil
local rope_climb_speed = 4
local rope_grab_distance = 15
local rope_up = false
local rope_down = false

--[[
    TODO:
    Add Y axis MAP barrier (cant look after that barrier)
    Add Y axis PLAYER barrier (cant move after)
]]

function OnInit()
    Globals.player = script.object
    Globals.player_script = script
    StartFPSTimer()
end

--------------------------------------------------------------------------------
function SendUpdateSignalInt(field, value)
    local sig = game.ServerSignal("update_player_int")
    sig:AddInt(Globals.player_id)
    sig:AddString(field)
    sig:AddInt(value)
    sig:AddInt(Globals.current_map)
    sig:SendSignal()
end

function SendUpdateSignalFloat(field, value)
    local sig = game.ServerSignal("update_player_float")
    sig:AddInt(Globals.player_id)
    sig:AddString(field)
    sig:AddFloat(value)
    sig:AddInt(Globals.current_map)
    sig:SendSignal()
end

function SendUpdateSignalBoolean(field, value)
    local sig = game.ServerSignal("update_player_boolean")
    sig:AddInt(Globals.player_id)
    sig:AddString(field)
    sig:AddBool(value)
    sig:AddInt(Globals.current_map)
    sig:SendSignal()
end

function SendPeriodicMovementSignal()
    local sig = game.ServerSignal("periodic_movement")
    local x, y = script.object:GetAnchoredPosition()
    x = x - Globals.current_map_object.anchoredPositionX
    y = y - Globals.current_map_object.anchoredPositionY
    sig:AddInt(Globals.player_id)
    sig:AddFloat(x)
    sig:AddFloat(y)
    sig:AddFloat(velocity_y)
    sig:AddBool(grounded)
    local grounded_platform_int = grounded_platform or 0
    sig:AddInt(grounded_platform_int)
    sig:AddInt(Globals.current_map)
    sig:SendSignal()
end

function IsStandingOnPortal()
    local player_x = 
        (Globals.player.anchoredPositionX - Globals.current_map_object.anchoredPositionX) + 
        (Globals.player_width / 2)

    local target = false
    for _, portal in pairs(Globals.current_map_globals.Portals) do
        if player_x >= portal.x
            and player_x <= portal.x + portal.width then
            target = true
            break
        end
    end

    return target
end

function ActivatePortal()
    local player_x = 
        (Globals.player.anchoredPositionX - Globals.current_map_object.anchoredPositionX) + 
        (Globals.player_width / 2)

    local target
    for _, portal in ipairs(Globals.current_map_globals.Portals) do
        if player_x >= portal.x
            and player_x <= portal.x + portal.width then
            target = portal
            break
        end
    end

    if not target then
        return
    end

    local temp = game.InstantiateClientUIControl(tonumber(target.object.name), Globals.current_map_object)
    temp:SetVisible(false)

    local second = tonumber(target.object.name)
    local fourth = tonumber(string.match(temp.name, "%d+"))
    script.object.parent:GetScript(1073741836):TeleportWithFade(nil, {Globals.player_id, second, temp.name, fourth})

end

local function FindNearbyRope()
    local map_globals = Globals.current_map_globals
    if not map_globals or not map_globals.Ropes then
        return nil
    end

    local player_x, player_y = script.object:GetAnchoredPosition()
    player_x = player_x - Globals.current_map_object.anchoredPositionX
    player_y = player_y - Globals.current_map_object.anchoredPositionY
    local player_center_x = player_x + Globals.player_width / 2

    local closest_rope = nil
    local closest_distance = rope_grab_distance

    for _, rope in ipairs(map_globals.Ropes) do
        local rope_center_x = rope.x + rope.width / 2
        local distance = math.abs(player_center_x - rope_center_x)
        local vertical_overlap =
            player_y + (Globals.player_height/2) >= rope.y
            and player_y + (Globals.player_height/2) <= rope.y + rope.height

        if vertical_overlap and distance <= closest_distance then
            closest_rope = rope
            closest_distance = distance
        end
    end

    return closest_rope
end

local function GetRopeIndex(target_rope)
    for i, rope in ipairs(Globals.current_map_globals.Ropes) do
        if rope == target_rope then
            return i
        end
    end
    return 0
end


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

function SetVelocityY(float)
    velocity_y = float
end

function SetJumping(bool)
    jump = bool
end

function SetDucking(bool)
    ducking = bool
end

function SetWantsToDuck(bool)
    wants_to_duck = bool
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

function GetClimbingRope()
    return climbing_rope ~= nil
end

function GetClimbingRopeIndex()
    return GetRopeIndex(climbing_rope)
end

function GetRopeUp()
    return rope_up
end

function GetRopeDown()
    return rope_down
end

function ResetMovement()
    grounded = false
    grounded_platform = nil
    ignored_platform = nil
    velocity_y = 0
    jump = false
end


function StartFPSTimer()
    local fps_tween = game.Tween(script.object, {}, 1)
    fps_tween:SetOnComplete(function()
        Globals.fps = fps_counter
        fps_counter = 0
        StartFPSTimer()
    end)
    fps_tween:Play()
end

function OnEnable()
    game.PrintClientUITree()

    script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardCraftspersonKey39Down,
        function()
            if Globals.can_move then
                ChangeMovement(0, true)
                SendUpdateSignalBoolean("move_right", true)
            end
            
            return true
        end
    )

    script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardCraftspersonKey39Up,
        function()
            if Globals.can_move then
                ChangeMovement(0, false)
                SendUpdateSignalBoolean("move_right", false)
            end
            return true
        end
    )

    script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardCraftspersonKey38Down,
        function()
            print("LEFT DOWN")
            if Globals.can_move then
                ChangeMovement(1, true)
                SendUpdateSignalBoolean("move_left", true)
            end
            return true
        end
    )

    script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardCraftspersonKey38Up,
        function()
            if Globals.can_move then
                ChangeMovement(1, false)
                SendUpdateSignalBoolean("move_left", false)
            end
            return true
        end
    )

    script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardCraftspersonKey36Down,
        function()
            if grounded and IsStandingOnPortal() and not wants_to_duck and Globals.can_move then
                ActivatePortal()
                return true
            end
            if Globals.can_move then
                SendUpdateSignalBoolean("rope_up", true)
                rope_up = true
            end
            return true
        end
    )

    script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardCraftspersonKey36Up,
        function()
            if Globals.can_move then
                SendUpdateSignalBoolean("rope_up", false)
                rope_up = false
            end
            return true
        end
    )

    script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardCraftspersonKey37Down,
        function()
            if climbing_rope then
                rope_down = true
                SendUpdateSignalBoolean("rope_down", true)
            else
                SetWantsToDuck(true)
            end
            return true
        end
    )

    script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardCraftspersonKey37Up,
        function()
            if climbing_rope then
                rope_down = false
                SendUpdateSignalBoolean("rope_down", false)
            else
                SetWantsToDuck(false)
            end

            if rope_down then
                rope_down = false
                SendUpdateSignalBoolean("rope_down", false)
            end
            return true
        end
    )

    script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardJumpKeyDown,
        function()
                    print("SPACE DOWN", "climbing_rope:", climbing_rope ~= nil,
              "left:", move_left, "right:", move_right)
            if Globals.can_move then
                SetJumping(true)
            end
            return true
        end
    )

    script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardJumpKeyUp,
        function()
            SetJumping(false)
            SendUpdateSignalBoolean("jump", false)
            return true
        end
    )

    script.EnableUpdate(script, true)
end

--------------------------------------------------------------------------------
function OnUpdate()

    fps_counter = fps_counter + 1
    frame_counter = frame_counter + 1

    local map = Globals.current_map_object
    if map == nil then
        return
    end

    local fps_scale = 60 / math.max(Globals.fps or 60, 1)

    if frame_counter >= math.max(1, math.floor((Globals.fps or 60) / 10)) then
        frame_counter = 0
        SendPeriodicMovementSignal()
    end

    local x, y = map:GetAnchoredPosition()
    local player_x, player_y = script.object:GetAnchoredPosition()

    -- AUTO-GRAB ROPE WHILE HOLDING UP
    if rope_up and not climbing_rope and Globals.can_move then
        local rope = FindNearbyRope()

        if rope then
            climbing_rope = rope
            SendUpdateSignalInt("climbing_rope_id", GetRopeIndex(rope))
            SendUpdateSignalBoolean("climbing_rope", true)
            grounded = false
            grounded_platform = nil
            velocity_y = 0

            -- Align player to the rope.
            local player_local_y = player_y - y + (Globals.player_height / 2)

            player_x = rope.x + x + (rope.width / 2) - (Globals.player_width / 2)
            player_local_y = math.max(rope.y, math.min(player_local_y, rope.y + rope.height))

            player_y = player_local_y + y - (Globals.player_height / 2)
            script.object:SetAnchoredPosition(player_x, player_y)
        end
    end

    -- ROPE:
    if climbing_rope then
        local rope = climbing_rope
        -- Jump + direction detaches from the rope.
        if jump and (move_left or move_right) then
            climbing_rope = nil
            SendUpdateSignalBoolean("climbing_rope", false)
            grounded = false
            grounded_platform = nil
            velocity_y = (jump_force / 1.5)

        else
            -- Keep player aligned with the rope.
            local local_player_y = player_y - y + (Globals.player_height / 2)
            player_x = rope.x + x + rope.width / 2 - (Globals.player_width / 2)

            if rope_up then
                local_player_y = math.min(
                    local_player_y + rope_climb_speed * fps_scale,
                    rope.y + rope.height
                )

            elseif rope_down then
                local next_y = local_player_y - rope_climb_speed * fps_scale

                if next_y <= rope.y then
                    local_player_y = rope.y
                    climbing_rope = nil
                    SendUpdateSignalBoolean("climbing_rope", false)
                    grounded = false
                    grounded_platform = nil
                    velocity_y = 0
                else
                    local_player_y = next_y
                end
            end

            player_y = local_player_y + y - (Globals.player_height / 2)
        end
    end

    -- Ducking state
    if not climbing_rope then
        local new_ducking = false
        if wants_to_duck and not move_left and not move_right then
            new_ducking = true
        end

        if new_ducking ~= ducking then
            ducking = new_ducking
            SendUpdateSignalBoolean("ducking", ducking)
        end

        -- Jump / drop-through
        if grounded and jump then
            if ducking then
                -- Find the platform we're currently standing on.
                local platforms = Globals.current_map_globals.Platforms
                local current_platform = grounded_platform
                    and platforms[grounded_platform]

                local lower_platform_exists = false

                if current_platform then
                    -- Convert player screen X to map-local X.
                    local player_center_map_x =
                        player_x - x + (Globals.player_width / 2)

                    local current_platform_top =
                        current_platform.y + current_platform.height

                    -- Check whether any lower platform is horizontally reachable.
                    for i, platform in ipairs(platforms) do
                        local platform_top = platform.y + platform.height

                        local horizontal_overlap =
                            player_center_map_x >= platform.x
                            and player_center_map_x <= platform.x + platform.width

                        if i ~= grounded_platform
                            and horizontal_overlap
                            and platform_top < current_platform_top then

                            lower_platform_exists = true
                            break
                        end
                    end
                end

                if lower_platform_exists then
                    -- Fall through the platform we're standing on.
                    ignored_platform = grounded_platform
                    grounded = false
                    grounded_platform = nil
                    velocity_y = 0

                    SendUpdateSignalBoolean("jump", true)
                end
                -- If no lower platform exists, remain grounded and ducking.
            else
                -- Normal jump.
                velocity_y = jump_force
                grounded = false
                grounded_platform = nil
                SendUpdateSignalBoolean("jump", true)
            end
        end

        if grounded and grounded_platform ~= nil then

            local player_center_x = player_x + (Globals.player_width / 2)
            local platform = Globals.current_map_globals.Platforms[grounded_platform]
            local platform_left = platform.x + x
            local platform_right = platform.x + platform.width + x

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
            velocity_y = velocity_y + (gravity * fps_scale)
            local new_y = player_y + (velocity_y * fps_scale)
            grounded = false

            for i, platform in ipairs(Globals.current_map_globals.Platforms) do

                local platform_left = platform.x + x
                local platform_right = platform.x + platform.width + x
                local player_center_x = player_x + (Globals.player_width / 2)

                local horizontal_overlap = player_center_x >= platform_left and player_center_x <= platform_right

                if horizontal_overlap and i ~= ignored_platform then

                    if velocity_y < 0 then
                        
                        local platform_top = platform.y + y + platform.height
                        local previous_bottom = previous_y
                        local new_bottom = new_y

                        if previous_bottom >= platform_top and new_bottom <= platform_top then
                            new_y = platform_top
                            velocity_y = 0
                            grounded = true
                            grounded_platform = i
                            break

                        end
                    end

                    if velocity_y > 0 then
                        
                        local previous_top = previous_y + Globals.player_height
                        local new_top = new_y + Globals.player_height
                        local platform_bottom = platform.y + y

                        if previous_top <= platform_bottom and new_top >= platform_bottom then
                            new_y = platform_bottom - Globals.player_height
                            velocity_y = 0
                            break
                        end
                    end
                end
            end

            player_y = new_y

            -- Stop ignoring the platform once the player's feet are below its top.
            if ignored_platform ~= nil then
                local platform = Globals.current_map_globals.Platforms[ignored_platform]

                if platform and player_y < platform.y + y + platform.height then
                    ignored_platform = nil
                end
            end
        end
    end

        -- Vertical camera scrolling
    local size_x, size_y = map:GetSizeDelta()
    local map_min_y = Globals.world_size_y - size_y
    local dead_zone_bottom = Globals.world_size_y * 0.4 - (Globals.player_height / 2)
    local dead_zone_top = Globals.world_size_y * 0.6 - (Globals.player_height / 2)

    -- Vertical camera scrolling
    local target_camera_velocity_y = 0

    if player_y < dead_zone_bottom and y < 0 then
        -- Scroll map upward as the player falls below the dead zone.
        target_camera_velocity_y = math.min(
            dead_zone_bottom - player_y,
            camera_max_speed_y
        )

    elseif player_y > dead_zone_top and y > map_min_y then
        -- Scroll map downward as the player rises above the dead zone.
        target_camera_velocity_y = -math.min(
            player_y - dead_zone_top,
            camera_max_speed_y
        )
    end

    -- Smoothly accelerate/decelerate the camera.
    if camera_velocity_y < target_camera_velocity_y then
        camera_velocity_y = math.min(
            camera_velocity_y + (camera_acceleration_y * fps_scale),
            target_camera_velocity_y
        )
    elseif camera_velocity_y > target_camera_velocity_y then
        camera_velocity_y = math.max(
            camera_velocity_y - (camera_acceleration_y * fps_scale),
            target_camera_velocity_y
        )
    end

    -- Prevent scrolling beyond map boundaries.
    if y >= 0 and camera_velocity_y > 0 then
        camera_velocity_y = 0
    elseif y <= map_min_y and camera_velocity_y < 0 then
        camera_velocity_y = 0
    end

    local camera_delta_y = (camera_velocity_y * fps_scale)

    y = math.max(map_min_y, math.min(0, y + camera_delta_y))
    player_y = player_y + camera_delta_y

    -- Move map
    local dead_zone_left = Globals.world_size_x * 0.43 - (Globals.player_width / 2)
    local dead_zone_right = Globals.world_size_x * 0.57 - (Globals.player_width / 2)

    if not climbing_rope then
        -- MOVE RIGHT --------------------------------------
        if move_right and not move_left then

            Globals.direction = 1
            local map_min_x = Globals.world_size_x - size_x
            local can_move_map = x > map_min_x

            if player_x < dead_zone_right then
                -- Outside dead zone: move player toward its center/boundary.
                player_x = math.min(player_x + 4 * fps_scale, dead_zone_right)
                camera_velocity_x = 0

            elseif can_move_map then
                -- In dead zone and map can scroll: move map.
                camera_velocity_x = math.min(
                    camera_velocity_x + (camera_acceleration * fps_scale), 
                    camera_max_speed
                )
                if player_x > dead_zone_right + 0.001 then
                    x = math.max(x - (2.5*(camera_velocity_x/2) * fps_scale), map_min_x)
                    player_x = player_x - ((camera_velocity_x/2) * fps_scale)
                else
                    x = math.max(x - (camera_velocity_x * fps_scale), map_min_x)
                end
            else
                -- Map cannot scroll farther: move player.
                camera_velocity_x = 0
                player_x = math.min(
                    player_x + 4 * fps_scale,
                    Globals.world_size_x - Globals.player_width
                )
            end

        -- MOVE LEFT ---------------------------------------
        elseif move_left and not move_right then

            Globals.direction = -1
            local can_move_map = x < 0

            if player_x > dead_zone_left then
                -- Outside dead zone: move player toward its center/boundary.
                player_x = math.max(player_x - 4 * fps_scale, dead_zone_left)
                camera_velocity_x = 0

            elseif can_move_map then
                -- In dead zone and map can scroll: move map.
                camera_velocity_x = math.min(
                    camera_velocity_x + (camera_acceleration * fps_scale), 
                    camera_max_speed
                )
                if player_x < dead_zone_left then
                    x = math.min(x + (2.5*(camera_velocity_x/2) * fps_scale), 0)
                    player_x = player_x + ((camera_velocity_x/2) * fps_scale)
                else
                    x = math.min(x + (camera_velocity_x * fps_scale), 0)
                end
                
            else
                -- Map cannot scroll farther: move player.
                camera_velocity_x = 0
                player_x = math.max(player_x - 4 * fps_scale, 0)
            end

        else
            camera_velocity_x = 0
        end
    end

    -- Apply positions
    map:SetAnchoredPosition(x, y)
    script.object:SetAnchoredPosition(player_x, player_y)

end
--------------------------------------------------------------------------------