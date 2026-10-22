local Globals = require("Globals")

function OnEnable()
    script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardMoveLeftKeyDown,
        function()
            local targets, damage = GetSkillTargets(100, 100, 1)
            if #targets ~= 0 then
                local sig = game.ServerSignal("hit_mobs_server")
                sig:AddIntList(targets)
                sig:AddInt(Globals.current_map)
                sig:AddFloatList(damage)
                sig:AddString("map" .. Globals.current_map)
                sig:AddInt(Globals.player_id)
                sig:SendSignal()
            end
            return true
        end
    )
end

function GetSkillTargets(skill_hitbox_width, skill_hitbox_height, num_of_targets)
    local targets = {}
    local damage = {}

    local player_x, player_y = Globals.player:GetAnchoredPosition()
    player_x = player_x - Globals.current_map_object.anchoredPositionX
    player_y = player_y - Globals.current_map_object.anchoredPositionY

    local hit_left = player_x - skill_hitbox_width
    local hit_right = player_x
    local hit_bottom = player_y
    local hit_top = player_y + skill_hitbox_height

    for id, mob in pairs(Globals.mobs) do
        local mob_x, mob_y = mob:GetAnchoredPosition()
        local mob_width, mob_height = mob:GetSizeDelta()

        local mob_left = mob_x
        local mob_right = mob_x + mob_width
        local mob_bottom = mob_y
        local mob_top = mob_y + mob_height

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
        table.insert(damage, 10)
    end

    return result, damage
end