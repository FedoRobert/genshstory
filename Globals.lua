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

The remaining question is whether it stays correct in multiplayer situations, especially when:
- Both players move simultaneously.
- One player jumps while the other scrolls the map.
- A player lands on a platform while the camera is moving.

-- TODO:
- MOVEMENT BUG - if on platform edge - and walks off (instead of delayed jump) then position is being set wrongly.
- mob_doesnt_exist todo on mob manager nodegraph. (include a map check)
- custom button menu

- Top of ropes unattach attach snap
- CharacterMovementOther and signals on ropes
- Mobs despawn on last player leave
- Mobs spawn on player join


-- FIXED:
- Fix on player map move query mob positions
- portal on second map back to first doesnt work
- Move current_map check to Client side and not on server (otherwise need to find a way to update current_map on customvariable playerself)
- Remove movement ability while teleporting
- map unsyncs on teleport check
- Jump down from plat

- FPS DIFFERENCE?
- Fixed combat target selection wrong calculation on hit_left and hit_right
]]



return Globals