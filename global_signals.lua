local Globals = require("Globals")

function MoveMap(sig, params)

    if Globals.current_map_object ~= nil then
        game.DestroyClientUIControl(Globals.current_map_object)
        Globals.players = {}
    end
    
    Globals.current_map_globals = {}
    Globals.current_map_globals = require("Map")
    Globals.current_map = params[4]

    --
    -- NEED TO SET ALL THE PLAYER MOVEMENT STUFF HERE ACCORDING TO THE MAP SPAWN POINT AND STUFF
    --
    

    Globals.current_map_object = game.InstantiateClientUIControl(params[2], script.object)
    Globals.current_map_object:SetAsFirstSibling()
    CreatePlayerSignal()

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
    end

    player:SetAsLastSibling()
end

function CreatePlayerSignal()
    local sig = game.ServerSignal("create_player")
    local x, y = Globals.player:GetAnchoredPosition()
    local player_script = Globals.player:GetScript(1073741825)
    sig:AddInt(Globals.player_id)
    sig:AddFloat(x - Globals.current_map_object.anchoredPositionX)
    sig:AddFloat(y - Globals.current_map_object.anchoredPositionY)
    sig:AddFloat(player_script:GetVelocityY())
    sig:AddBool(player_script:GetMoveLeft())
    sig:AddBool(player_script:GetMoveRight())
    sig:AddBool(player_script:GetGrounded())
    sig:AddBool(player_script:GetJumping())
    local platform = player_script:GetGroundedPlatform() or 0
    sig:AddInt(platform)
    sig:AddInt(Globals.current_map)
    sig:SendSignal()
end

function CreatePlayer(sig, params)
    if Globals.players[params[1]] == nil then
        local player = game.InstantiateClientUIControl(1073742598, Globals.current_map_object)
        local player_script = player:GetScript(1073741839)
    
        player:SetAnchoredPosition(params[2], params[3])
        player_script:SetVelocityY(params[4])
        player_script:ChangeMovement(1, params[5])
        player_script:ChangeMovement(0, params[6])
        player_script:SetGrounded(params[7])
        player_script:SetJumping(params[8])
        local platform = params[9]
        if platform == 0 then
            platform = nil
        end
        player_script:SetGroundedPlatform(platform)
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
    Globals.mobs[params[1]] = mob
end

function UpdateMobMovement(sig, params)
    if Globals.mobs[params[1]] == nil then
        -- TODO: SIGNAL BACK NO MOB
        -- WITH MAP AND STUFF!
        return
    end 
    local mob_script = Globals.mobs[params[1]]:GetScript(1073741840)
    mob_script:SetMovement(params[3], params[4])

end

function QueryMobs(sig, params)
    -- TODO: check current_map for safety and signal back to server if needed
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

function HitMobs(sig, params)
    -- params[1]: mob_ids           params[2]: current_map      params[3]: damages 
    -- params[4]: source_player     params[5]: remaining_hp
    for index, value in ipairs(params[1]) do
        if params[5][index] <= 0 then
            game.DestroyClientUIControl(Globals.mobs[value])
            Globals.mobs[value] = nil
        end
    end

end


function OnInit() 

    Globals.players = {}
    Globals.mobs = {}
    Globals.player_id = 
        game.GetGlobalCustomVariableValue(Enum.CustomVariableEntityType.PlayerSelf, "player_id")

    ---@class moved_to_map_x
    ---@field [1] number    -- ???
    ---@field [2] number    -- map UI
    ---@field [3] string    -- mapX
    ---@field [4] number    -- map_number
    script:RegisterServerSignalHandler("moved_to_map_x", MoveMap)
    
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

    ---@class update_mob_movement
    ---@field [1] number    -- id
    ---@field [2] number    -- current_map
    ---@field [3] boolean   -- move_left
    ---@field [4] boolean   -- move_right
    script:RegisterServerSignalHandler("update_mob_movement", UpdateMobMovement)

    ---@class request_mobs
    ---@field [1] number    -- requester_entity
    ---@field [2] number    -- current_map
    script:RegisterServerSignalHandler("request_mobs", QueryMobs)

    ---@class hit_mobs_player
    ---@field [1] number[]  -- mob_id list
    ---@field [2] number    -- current_map
    ---@field [3] number[]  -- damage list
    ---@field [4] number    -- source_player id
    ---@field [5] number[]  -- remaining_hp list
    script:RegisterServerSignalHandler("hit_mobs_player", HitMobs)
    
end