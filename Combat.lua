local Globals = require("Globals")

function OnEnable()
    script.object:AddKeyEventListener(
        Enum.KeyEventType.MoveLeftKeyDown,
        function()
            SendUpdateSignalBoolean("jump", true)
            return true
        end
    )
end

function GetSkillTargets(skill_hitbox_width, skill_hitbox_height, num_of_targets)
    local targets = {}

    local player_x, player_y = Globals.player:GetAnchoredPosition()
    player_x = player_x - Globals.current_map_object.anchoredPositionX
    player_y = player_y - Globals.current_map_object.anchoredPositionY

    local hit_left = player_x - skill_hitbox_width
    local hit_right = player_x
    local hit_bottom = player_y
    local hit_top = player_y + skill_hitbox_height

    for id, mob in ipairs(Globals.mobs) do
        local mob_x, mob_y = mob:GetAnchoredPosition()

        local mob_left = mob_x
        local mob_right = mob_x + mob.width
        local mob_bottom = mob_y
        local mob_top = mob_y + mob.height

        local overlaps =
            hit_left < mob_right and
            hit_right > mob_left and
            hit_bottom < mob_top and
            hit_top > mob_bottom

        if overlaps then
            local distance = player_x - mob_right

            table.insert(targets, {
                id = id,
                distance = distance
            })
        end
    end

    table.sort(targets, function(a, b)
        return a.distance < b.distance
    end)

    local result = {}
    local count = math.min(num_of_targets, #targets)

    for i = 1, count do
        table.insert(result, targets[i].id)
    end

    return result
end