local Globals = require("Globals")


function TeleportWithFade(sig, params)

    Globals.can_move = false
    Globals.player_script:SetJumping(false)
    Globals.player_script:ChangeMovement(0, false)
    Globals.player_script:ChangeMovement(1, false)
    if not Globals.loading then
        return
    end

    for _, val in ipairs(Globals.current_map_globals.Portals) do
        game.DestroyClientUIControl(val.object)
    end

    -- Fade
    local fade_out = game.Tween(Globals.loading, {imageColor = Color(24,24,24,255)}, 1)
    fade_out:SetOnComplete(function()
                            MoveMap(sig, params)
                            end)
    fade_out:Play()
end

function MoveMap(sig, params)

    local had_map = false
    local previous_map_index
    local previous_map = Globals.current_map or 0
    
    if Globals.current_map_object ~= nil then

        had_map = true
        previous_map_index = Globals.current_map_object.prefabIndex

        game.DestroyClientUIControl(Globals.current_map_object)

        local signal = game.ServerSignal("player_left_map")
        signal:AddInt(Globals.player_id)
        signal:AddInt(Globals.current_map)

        local players_remaining = 0
        for _ in pairs(Globals.players) do
            players_remaining = players_remaining + 1
        end

        signal:AddInt(players_remaining)
        signal:SendSignal()

        Globals.players = {}
        Globals.mobs = {}
    end
    
    Globals.current_map_globals.Portals = {}
    Globals.current_map_globals.Platforms = {}
    Globals.current_map = params[4]

    --
    -- NEED TO SET ALL THE PLAYER MOVEMENT STUFF HERE ACCORDING TO THE MAP SPAWN POINT AND STUFF
    --

    local signal = game.ServerSignal("moved_to_map_x")
    signal:AddInt(Globals.player_id)
    signal:AddInt(0)
    signal:AddString("map" .. Globals.current_map)
    signal:AddInt(Globals.current_map)
    signal:AddString("map" .. previous_map)
    signal:SendSignal()
    
    Globals.current_map_object = game.InstantiateClientUIControl(params[2], script.object)

    if had_map then
        local target_portal = Globals.current_map_object:GetChild(tostring(previous_map_index))
        local portal_x, portal_y = target_portal:GetAnchoredPosition()

        -- Calculate map position to center the portal
        local map_x = (Globals.world_size_x / 2) - portal_x - (target_portal.sizeDeltaX / 2)
        local map_y = (Globals.world_size_y / 2) - portal_y - (target_portal.sizeDeltaY / 2)

        -- Clamp map position to its boundaries
        map_x = math.max(Globals.world_size_x - Globals.current_map_object.sizeDeltaX, math.min(0, map_x))
        map_y = math.max(Globals.world_size_y - Globals.current_map_object.sizeDeltaY, math.min(0, map_y))

        -- Move the map
        Globals.current_map_object:SetAnchoredPosition(map_x, map_y)

        -- Place player at the portal's final position
        Globals.player:SetAnchoredPosition(
            portal_x + map_x + (target_portal.sizeDeltaX / 2) - (Globals.player_width / 2),
            portal_y + map_y + 5
        )

        Globals.player_script:ResetMovement()
    end

    Globals.current_map_object:SetAsFirstSibling()

    CreatePlayerSignal()

    local fade_in = game.Tween(Globals.loading, {imageColor = Color(24,24,24,0)}, 0.5)
    fade_in:SetOnComplete(function()
                        Globals.can_move = true
                        end)
    fade_in:Play()

end

function UpdatePlayer(sig, params)
    local player = Globals.players[params[1]]
    if player == nil then
        return
    end
    
    local player_script = player:GetScript(1073741839)

    local field = params[2]
    local value = params[3]

    if field == "x" or field == "y" then
        local x, y = player:GetAnchoredPosition()
        if field == "x" then
            x = value
        else
            y = value
        end
        player:SetAnchoredPosition(x, y)

    elseif field == "velocity_y" then
        player_script:SetVelocityY(value)
    elseif field == "move_left" then
        player_script:ChangeMovement(1, value)
    elseif field == "move_right" then
        player_script:ChangeMovement(0, value)
    elseif field == "grounded" then
        player_script:SetGrounded(value)
    elseif field == "jump" then
        player_script:SetJumping(value)
    elseif field == "grounded_platform" then
        if value == 0 then
            player_script:SetGroundedPlatform(nil)
        else
            player_script:SetGroundedPlatform(value)
        end
    elseif field == "ducking" then
        player_script:SetDucking(value)
    elseif field == "climbing_rope" then
        player_script:SetClimbingRope(value)
    elseif field == "rope_up" then
        player_script:SetRopeUp(value)
    elseif field == "rope_down" then
        player_script:SetRopeDown(value)
    elseif field == "climbing_rope_id" then
        player_script:SetClimbingRopeRope(value)
    end

    player:SetAsLastSibling()
end

function CreatePlayerSignal()
    local sig = game.ServerSignal("create_player")
    local x, y = Globals.player:GetAnchoredPosition()
    local player_script = Globals.player:GetScript(1073741825)
    local platform = player_script:GetGroundedPlatform() or 0
    local rope_id = player_script:GetClimbingRopeIndex() or 0

    sig:AddInt(Globals.player_id)
    sig:AddFloat(x - Globals.current_map_object.anchoredPositionX)
    sig:AddFloat(y - Globals.current_map_object.anchoredPositionY)
    sig:AddFloat(player_script:GetVelocityY())
    sig:AddBool(player_script:GetMoveLeft())
    sig:AddBool(player_script:GetMoveRight())
    sig:AddBool(player_script:GetGrounded())
    sig:AddBool(player_script:GetJumping())
    sig:AddInt(platform)
    sig:AddInt(Globals.current_map)
    sig:AddBool(player_script:GetClimbingRope())
    sig:AddInt(rope_id)
    sig:AddBool(player_script:GetRopeUp())
    sig:AddBool(player_script:GetRopeDown())
    sig:AddString(Globals.player_name)
    sig:SendSignal()
end

function CreatePlayer(sig, params)
    if Globals.players[params[1]] == nil then
        local player = game.InstantiateClientUIControl(1073742598, Globals.current_map_object)
        local player_script = player:GetScript(1073741839)
        local platform = params[9]
        if platform == 0 then
            platform = nil
        end
    
        player:SetAnchoredPosition(params[2], params[3])
        player_script:SetVelocityY(params[4])
        player_script:ChangeMovement(1, params[5])
        player_script:ChangeMovement(0, params[6])
        player_script:SetGrounded(params[7])
        player_script:SetJumping(params[8])
        player_script:SetGroundedPlatform(platform)
        player_script:SetRopeUp(params[13])
        player_script:SetRopeDown(params[14])
        if params[11] and params[12] ~= 0 then
            player_script:SetClimbingRopeRope(params[12])
            player_script:SetClimbingRope(params[11])
        end
        player:GetChild("nickname").text = params[15]

        player:SetAsLastSibling()
        Globals.players[params[1]] = player
        CreatePlayerSignal()
    end
    
end

function PeriodicMovement(sig, params)
    if Globals.players[params[1]] then
        local player_script = Globals.players[params[1]]:GetScript(1073741839)
        local grounded_platform_int = params[6]
        if grounded_platform_int == 0 then
            grounded_platform_int = nil
        end

        player_script:SetTargetPosition(params[2], params[3], params[4], params[5], grounded_platform_int)
    end
end

function CreateMob(sig, params)
    local mob = game.InstantiateClientUIControl(params[2], Globals.current_map_object)
    mob:SetAnchoredPosition(params[3], params[4])
    mob:SetAsLastSibling()

    local size_x, size_y = mob:GetSizeDelta()
    mob:SetSizeDelta(1,1)
    local tween = game.Tween(mob, {sizeDeltaX = size_x,sizeDeltaY = size_y}, 1.5)
    tween:SetEase(Enum.EaseType.InBack):Play()

    Globals.mobs[params[1]] = mob
end

function CreateMobsFromQuery(sig, params)
    for id, mob in pairs(Globals.mobs) do
        if mob then
            game.DestroyClientUIControl(mob)
        end
    end
    Globals.mobs = {}

    local ids = params[1]
    local templates = params[4]
    local x_pos = params[2]
    local y_pos = params[3]
    if ids then
        for i = 1, #ids do
            CreateMob(sig, {ids[i], templates[i], x_pos[i], y_pos[i]})
        end
    end
    
end

function UpdateMobMovement(sig, params)
    if Globals.mobs[params[1]] == nil then
        local signal = game.ServerSignal("moved_to_map_x")
        signal:AddInt(Globals.player_id)
        signal:AddInt(0)
        signal:AddString("map" .. params[2])
        signal:AddInt(params[2])
        signal:AddString("map0")
        signal:SendSignal()
        return
    end
    local mob_script = Globals.mobs[params[1]]:GetScript(1073741840)
    mob_script:SetMovement(params[3], params[4])

end

function QueryMobs(sig, params)
    if Globals.current_map ~= params[2] then
        
    end
    local id_list = {}
    local x_list = {}
    local y_list = {}
    local ui_list = {}

    for id, mob in ipairs(Globals.mobs) do
        local x,y = mob:GetAnchoredPosition()
        table.insert(id_list, id)
        table.insert(x_list, x)
        table.insert(y_list, y)
        table.insert(ui_list, mob.prefabIndex)
    end

    local sig = game.ServerSignal("response_mobs")
    sig:AddIntList(id_list)
    sig:AddFloatList(x_list)
    sig:AddFloatList(y_list)
    sig:AddIntList(ui_list)
    sig:AddEntity(params[1])
    sig:SendSignal()

end

function DamageNumbers(mob_id, damage)
    local tween_timer = 0.2
    local mob_ui = Globals.mobs[mob_id]
    local damage_numbers = game.InstantiateClientUIControl(1073742780, Globals.current_map_object)
    damage_numbers:SetAsLastSibling()
    damage_numbers.anchoredPositionX = mob_ui.anchoredPositionX + (mob_ui.sizeDeltaX/2)
    damage_numbers.anchoredPositionY = mob_ui.anchoredPositionY + mob_ui.sizeDeltaY - 20

    local ts = game.TweenSequence()
    for _, value in ipairs(damage_numbers:GetChildren()) do
        value.text = tostring((math.ceil(damage)))
        local color = value.fontColor
        local tween = game.Tween(
            value,  
            {fontColor = Color((color >> 16) & 0xFF, (color >> 8) & 0xFF, color & 0xFF, 255)},
            tween_timer
        )
        ts:Insert(0, tween)
    end
    local target_y = damage_numbers.anchoredPositionY + 10
    ts:Insert(0, game.Tween(damage_numbers, {anchoredPositionY = target_y}, tween_timer))
    ts:SetOnComplete(function()
        local ts = game.TweenSequence()
        for _, value in ipairs(damage_numbers:GetChildren()) do
            local color = value.fontColor
            local tween = game.Tween(
                value,  
                {fontColor = Color((color >> 16) & 0xFF, (color >> 8) & 0xFF, color & 0xFF, 0)},
                0.2
            )
            ts:Insert(0, tween)
        end
        ts:SetOnComplete(function()
            game.DestroyClientUIControl(damage_numbers)
        end)
        ts:Play()
    end)
    ts:Play()
    
end

function DamageNumbersPlayer(player_id, damage)
    local tween_timer = 0.2
    local ui = Globals.player
    local damage_numbers = game.InstantiateClientUIControl(1073744606, Globals.current_map_object)
    damage_numbers:SetAsLastSibling()
    damage_numbers.anchoredPositionX = ui.anchoredPositionX - Globals.current_map_object.anchoredPositionX + (ui.sizeDeltaX/2)
    damage_numbers.anchoredPositionY = ui.anchoredPositionY - Globals.current_map_object.anchoredPositionY+ ui.sizeDeltaY - 40

    local ts = game.TweenSequence()
    for _, value in ipairs(damage_numbers:GetChildren()) do
        value.text = tostring((math.ceil(damage)))
        local color = value.fontColor
        local tween = game.Tween(value,  {fontColor = Color((color >> 16) & 0xFF, (color >> 8) & 0xFF, color & 0xFF, 255)}, tween_timer)
        ts:Insert(0, tween)
    end
    local target_y = damage_numbers.anchoredPositionY + 10
    ts:Insert(0, game.Tween(damage_numbers, {anchoredPositionY = target_y}, tween_timer))
    ts:SetOnComplete(function()
        local ts = game.TweenSequence()
        for _, value in ipairs(damage_numbers:GetChildren()) do
            local color = value.fontColor
            local tween = game.Tween(value,  {fontColor = Color((color >> 16) & 0xFF, (color >> 8) & 0xFF, color & 0xFF, 0)},0.2)
            ts:Insert(0, tween)
        end
        ts:SetOnComplete(function()
            game.DestroyClientUIControl(damage_numbers)
        end)
        ts:Play()
    end)
    ts:Play()
    
end

function HitMobs(sig, params)
    -- params[1]: mob_ids           params[2]: current_map      params[3]: damages 
    -- params[4]: source_player     params[5]: remaining_hp     params[6]: source_player_direction
    for index, value in ipairs(params[1]) do
        DamageNumbers(value, params[3][index])
        local mob_control = Globals.mobs[value]
        ApplyKnockbackTween(mob_control, params[6])
        if params[5][index] <= 0 then
            local color = Globals.mobs[value].imageColor
            local fade_out = game.Tween(mob_control, {sizeDeltaX = 0, sizeDeltaY = 0}, 0.5)
            fade_out:SetOnComplete(function() game.DestroyClientUIControl(mob_control) end)
            fade_out:SetEase(Enum.EaseType.InBack)
            Globals.mobs[value] = nil
            fade_out:Play()
        end
    end

end

function ApplyKnockbackTween(mob_control, direction)
    if not mob_control then return end

    local start_x = mob_control.anchoredPositionX
    local start_y = mob_control.anchoredPositionY
    local mob_width = mob_control.sizeDeltaX or 0
    local mob_center_x = start_x + (mob_width / 2)
    local platforms = Globals.current_map_globals and Globals.current_map_globals.Platforms or {}
    local min_x = 0
    local max_x = Globals.current_map_object.sizeDeltaX - mob_width

    for _, platform in ipairs(platforms) do
        local platform_top = platform.y + platform.height
        if math.abs(start_y - platform_top) <= 1 and mob_center_x >= platform.x and mob_center_x <= platform.x + platform.width then
            min_x = platform.x - (mob_width / 2)
            max_x = platform.x + platform.width - (mob_width / 2)
            break
        end
    end

    local raw_target_x = start_x + (20 * direction)
    local target_x = math.max(min_x, math.min(raw_target_x, max_x))
    local target_y_peak = start_y + 15

    local x_tween = game.Tween(mob_control, {anchoredPositionX = target_x}, 0.3)
    x_tween:SetEase(Enum.EaseType.OutQuad)
    local y_seq = game.TweenSequence()
    local y_up = game.Tween(mob_control, {anchoredPositionY = target_y_peak}, 0.15)
    y_up:SetEase(Enum.EaseType.OutQuad)
    local y_down = game.Tween(mob_control, {anchoredPositionY = start_y}, 0.15)
    y_down:SetEase(Enum.EaseType.InQuad)

    y_seq:Append(y_up)
    y_seq:Append(y_down)
    x_tween:Play()
    y_seq:Play()
end

function RemovePlayerFromMap(sig, params)
    if Globals.players[params[1]] ~= nil then
        game.DestroyClientUIControl(Globals.players[params[1]])
        Globals.players[params[1]] = nil
    end

end

function OnPlayerKnockback(sig, params)
    local target_id = params[1]
    local dir = params[2]
    local force_x = params[3]
    local force_y = params[4]
    local map_num = params[5]

    -- Apply to other players on the same map
    if map_num == Globals.current_map and target_id ~= Globals.player_id then
        local other_player = Globals.players[target_id]
        if other_player ~= nil then
            local other_script = other_player:GetScript(1073741839)
            other_script:ApplyKnockback(dir, force_x, force_y)
        end
    end
end

function OnEnable()
    script.object:GetChild("Character"):GetChild("nickname").text = Globals.player_name
end

function OnInit()

    Globals.current_map_globals = require("Map/Map")
    Globals.players = {}
    Globals.mobs = {}
    Globals.player_id = game.GetGlobalCustomVariableValue(Enum.CustomVariableEntityType.PlayerSelf, "player_id")
    Globals.player_name = game.GetGlobalCustomVariableValue(Enum.CustomVariableEntityType.PlayerSelf, "player_name")
    Globals.global_signals = script
    Globals.global_ui = script.object


    ---@class moved_to_map_x
    ---@field [1] number    -- new_player_id
    ---@field [2] number    -- map UI
    ---@field [3] string    -- mapX
    ---@field [4] number    -- map_number
    ---@field [5] string    -- old mapX (from where arrived)
    script:RegisterServerSignalHandler("moved_to_map_x", TeleportWithFade)
    
    ---@class create_player
    ---@field [1] number    -- id
    ---@field [2] number    -- x
    ---@field [3] number    -- y
    ---@field [4] number    -- velocity_y
    ---@field [5] boolean   -- move_left
    ---@field [6] boolean   -- move_right
    ---@field [7] boolean   -- grounded
    ---@field [8] boolean   -- jumping
    ---@field [9] number    -- Grounded_platform
    ---@field [10] number   -- current_map
    ---@field [11] boolean  -- is_climbing_rope
    ---@field [12] number   -- rope_id
    ---@field [13] boolean  -- rope_up
    ---@field [14] boolean  -- rope_down
    ---@field [15] string   -- player_name
    script:RegisterServerSignalHandler("create_player", CreatePlayer)

    ---@class update_player_int
    ---@field [1] number    -- id
    ---@field [2] string    -- field
    ---@field [3] number    -- value
    ---@field [4] number    -- current_map
    script:RegisterServerSignalHandler("update_player_int", UpdatePlayer)

    ---@class update_player_float
    ---@field [1] number    -- id
    ---@field [2] string    -- field
    ---@field [3] number    -- value
    ---@field [4] number    -- current_map
    script:RegisterServerSignalHandler("update_player_float", UpdatePlayer)

    ---@class update_player_boolean
    ---@field [1] number    -- id
    ---@field [2] string    -- field
    ---@field [3] boolean   -- value
    ---@field [4] number    -- current_map
    script:RegisterServerSignalHandler("update_player_boolean", UpdatePlayer)

    ---@class periodic_movement
    ---@field [1] number    -- id
    ---@field [2] number    -- x
    ---@field [3] number    -- y
    ---@field [4] number    -- velocity_y
    ---@field [5] boolean   -- grounded
    ---@field [6] number    -- grounded_platform
    ---@field [7] number    -- current_map
    script:RegisterServerSignalHandler("periodic_movement", PeriodicMovement)

    ---@class mob_created
    ---@field [1] number    -- id
    ---@field [2] number    -- ui
    ---@field [3] number    -- x
    ---@field [4] number    -- y
    ---@field [5] number    -- current_map
    script:RegisterServerSignalHandler("mob_created", CreateMob)

    ---@class response_mobs
    ---@field [1] number[]  -- id_list
    ---@field [2] number[]  -- x_list
    ---@field [3] number[]  -- y_list
    ---@field [4] number[]  -- ui_list
    ---@field [5] number    -- requester_entity
    script:RegisterServerSignalHandler("response_mobs", CreateMobsFromQuery)

    ---@class update_mob_movement
    ---@field [1] number    -- id
    ---@field [2] number    -- current_map
    ---@field [3] boolean   -- move_left
    ---@field [4] boolean   -- move_right
    script:RegisterServerSignalHandler("update_mob_movement", UpdateMobMovement)

    ---@class request_mobs
    ---@field [1] number    -- requester_entity
    ---@field [2] number    -- current_map
    ---@field [3] number    -- requester_id
    script:RegisterServerSignalHandler("request_mobs", QueryMobs)

    ---@class hit_mobs_player
    ---@field [1] number[]  -- mob_id list
    ---@field [2] number    -- current_map
    ---@field [3] number[]  -- damage list
    ---@field [4] number    -- source_player id
    ---@field [5] number[]  -- remaining_hp list
    ---@field [6] number    -- source_player direction
    script:RegisterServerSignalHandler("hit_mobs_player", HitMobs)

    ---@class player_left_map
    ---@field [1] number    -- leave_id
    ---@field [2] number    -- current_map
    ---@field [3] number    -- players_left_on_map
    script:RegisterServerSignalHandler("player_left_map", RemovePlayerFromMap)

    ---@class player_knockback
    ---@field [1] number  -- target_player_id
    ---@field [2] number  -- direction (-1 or 1)
    ---@field [3] number  -- force_x
    ---@field [4] number  -- force_y
    ---@field [5] number  -- current_map
    script:RegisterServerSignalHandler("player_knockback", OnPlayerKnockback)
    
end