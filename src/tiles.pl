%% tiles.pl
%
% Tiles representing game objects.

:- module(tiles, [
  tile_code/2,
  blocks/1
]).

%% tile_code(?Tile, ?Code)
%
% ASCII character code for a given game tile.
tile_code(empty, 32).      % space
tile_code(vwall, 124).     % |
tile_code(hwall, 45).      % -
tile_code(passage, 35).    % #
tile_code(floor, 46).      % .
tile_code(door, 43).       % +
tile_code(stair_up, 60).   % <
tile_code(stair_down, 62). % >
tile_code(player, 64).     % @
tile_code(hostile, 72).    % H
tile_code(gold, 36).       % $
tile_code(armour, 91).     % [
tile_code(weapon, 41).     % )
tile_code(potion, 33).     % !
tile_code(scroll, 63).     % ?
tile_code(ring, 61).       % =
tile_code(wand, 47).       % /
tile_code(food, 38).       % &
tile_code(trap, 94).       % ^

%% blocks(?Tile)
%
% Succeeds if Tile is inaccessible to the player.
blocks(hostile(_)).
blocks(empty).
blocks(vwall).
blocks(hwall).
