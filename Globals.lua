local Globals = {}

-- Globals.current_map_object           : ClientUIControl of Map
-- Globals.current_map_globals          : Current map global information (from file mapX)
-- Globals.current_map                  : Number of current map
-- Globals.world_size_x                 : Calculation of current screen size X
-- Globals.world_size_y                 : Calculation of current screen size Y
-- Globals.players                      : dictionary Player ID -> ClientUIControl ID
-- Globals.player                       : ClientUIControl of Character
-- Globals.player_id                    : Player_id custom variable / Player ID of player entity of self
-- Globals.player_script                : script of player UI model
Globals.player_width = 80
Globals.player_height = 140
Globals.can_move = true
Globals.direction = 1                 --: The direction the player is facing (1-RIGHT) (-1-LEFT)
Globals.fps = 0                       --: the fps of the player (updates every 1 second in CharacterMovement)
Globals.sounds = {
    ui_window = 50899,
    page = 50957
}

function Globals.audio(name)
    local sound_id = Globals.sounds[name]
    if sound_id then
        game.PlayAudio2D(sound_id)
    end
end
--[[

- FIXME: MOVEMENT BUG - if on platform edge - and walks off (instead of delayed jump) then position is being set wrongly.
- TODO: custom button menu

- TODO: fall damage (knockback for now)
- TODO: Equip sub category fit fot equipment inventory
- TODO: Plan pixdata for character models / equipment / items
- TODO: Classes?
- TODO: Skills?
- TODO: Skills tab + jobs tabs
- TODO: Settings (which could be added?)
- TODO: controller or PC only?
- TODO: Quests System



-- FIXED:
- Equipment tab can now drag to equip from inventory
- fixed inventory tabs only calculate to switch if different tab
- added damage numbers to player upon knockback
]]



return Globals