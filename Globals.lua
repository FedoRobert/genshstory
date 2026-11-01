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
Globals.player_width = 130
Globals.player_height = 160
Globals.can_move = true
Globals.direction = 1                 --: The direction the player is facing (1-RIGHT) (-1-LEFT)
Globals.fps = 0                       --: the fps of the player (updates every 1 second in CharacterMovement)

--[[

- FIXME: MOVEMENT BUG - if on platform edge - and walks off (instead of delayed jump) then position is being set wrongly.
- TODO: mob_doesnt_exist todo on mob manager nodegraph. (include a map check)
- TODO: custom button menu
- FIXME: DIRECTION detection is wrong? (on normal attack)
- TODO: MOB platform movement (be able to fall down)

- fixed: current_mobs counter on GlobalVariable on mob kill
- fixed: check why more mobs spawn than needed
- fixed: added mob_manager entities destruction on empty map and recreation on first arrival
- fixed: Remove player_id from old map when teleporting.
- FIXME: CANT ATTACK A MOB DURING FADE AWAY(DEATH)


-- FIXED:


]]



return Globals