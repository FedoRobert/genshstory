local Globals = require("Globals")
local move_left = false
local move_right = false

local velocity_y = 0
local gravity = -1
local max_fall_speed = -18
local grounded = false
local grounded_platform = nil

function SetMovement(left, right)
    move_left = left
    move_right = right
end

function GetDirection()
    if move_right and not move_left then
        return 1
    elseif move_left and not move_right then
        return -1
    else
        return 0
    end
end

function OnEnable() 
    script.EnableUpdate(script, true)
end

function OnUpdate()
    local x, y = script.object:GetAnchoredPosition()
    local fps_scale = 60 / math.max(Globals.fps or 60, 1)

    local mob_width = script.object.sizeDeltaX
    local mob_height = script.object.sizeDeltaY
    local platforms = Globals.current_map_globals and Globals.current_map_globals.Platforms or {}

    local min_x = 0
    local max_x = Globals.current_map_object.sizeDeltaX - mob_width

    if grounded and grounded_platform ~= nil then
        local platform = platforms[grounded_platform]
        if platform then
            min_x = math.max(min_x, platform.x - (mob_width / 2))
            max_x = math.min(max_x, platform.x + platform.width - (mob_width / 2))
        end
    end

    if move_right and not move_left then
        x = math.min(x + 0.5 * fps_scale, max_x)
    elseif move_left and not move_right then
        x = math.max(min_x, x - 0.5 * fps_scale)
    end


    if grounded and grounded_platform ~= nil then
        local platform = platforms[grounded_platform]

        if platform == nil then
            grounded = false
            grounded_platform = nil
        else
            local mob_center_x = x + (mob_width / 2)
            local platform_left = platform.x
            local platform_right = platform.x + platform.width

            local horizontal_overlap = mob_center_x >= platform_left and mob_center_x <= platform_right

            -- If mob walked off the left or right edge of the platform
            if not horizontal_overlap then
                grounded = false
                grounded_platform = nil
            end
        end
    end

    if not grounded then
        local previous_y = y

        velocity_y = math.max(velocity_y + gravity * fps_scale, max_fall_speed)
        local new_y = y + velocity_y * fps_scale

        local mob_center_x = x + (mob_width / 2)

        for i, platform in ipairs(platforms) do
            local platform_left = platform.x
            local platform_right = platform.x + platform.width

            local horizontal_overlap = mob_center_x >= platform_left and mob_center_x <= platform_right

            -- Check if falling onto platform top
            if horizontal_overlap and velocity_y < 0 then
                local platform_top = platform.y + platform.height

                if previous_y >= platform_top and new_y <= platform_top then
                    new_y = platform_top
                    velocity_y = 0
                    grounded = true
                    grounded_platform = i
                    break
                end
            end
        end

        y = new_y
    end

    script.object:SetAnchoredPosition(x, y)
end
