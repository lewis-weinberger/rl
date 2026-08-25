%% levels.pl
%
% Predicates relating to level generation, rendering
% maps as strings, etc.
%
% The map is stored using an association list with key X-Y and value Tile.
:- module(levels, [
  level/2,
  map_at/4,
  tile_code/2,
  blocks/1,
  item/1
]).
:- use_module(library(assoc)).
:- use_module(library(strings)).
:- use_module(library(reif)).

%% level(+N, -Map)
%
% Query the Map for the Nth level.
level(1, Map) :-
  generate_map(Map).

%% generate_map(-Map).
%
% Randomly generate a map.
generate_map(Map) :-
  %TODO randomly generate
  X = "--------               ----------------
|......|               |..............|
|......|               |..............|      --------
|......+###############+.....----.....|      |......|
|......|               |.....|  |.....|      |......|
---+----               |.....|  |.....|   ###+......|
   #                   |.....----.....|   #  |......|
   #                   |..............+####  |......| ----------
   #      #######      |..............|      |......| |........|
   #      #     #      -+----------+---      |......+#+........|
---+------+-    #       #          #         |......| |........|
|..........|    #       #          #         -------- |......>.|
|..........|    #########          #                  |........|
------------                       ###############    -+--------
                                                 #######",
  string_codes(X, C),
  mapcodes_to_pairs(C, 0, 0, P-[]), !,
  list_to_assoc(P, Map).

%% mapcodes_to_pairs(Codes, X, Y, Pairs)
%
% Convert string representation to sparse list of X-Y-Tile pairs
mapcodes_to_pairs([], _, _, A-A).
mapcodes_to_pairs([13|T], X, Y, A) :-
  % skip if line endings include carriage return
  mapcodes_to_pairs(T, X, Y, A).
mapcodes_to_pairs([10|T], _, Y, A) :-
  YY is Y + 1,
  mapcodes_to_pairs(T, 0, YY, A).
mapcodes_to_pairs([H|T], X, Y, A-C) :-
  tile_code(Tile, H),
  A = [X-Y-Tile|B],
  XX is X + 1,
  mapcodes_to_pairs(T, XX, Y, B-C).

%% map_at(+Map, ?X, ?Y, ?Tile)
%
% Query the map at coordinate X, Y.
map_at(Map, X, Y, Tile) :-
  gen_assoc(X-Y, Map, Tile).
map_at(_, _, _, empty).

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

%% item(?Tile)
%
% Succeeds if Tile is an item
item(gold(_)).
item(armour(_)).
item(weapon(_)).
item(potion(_)).
item(scroll(_)).
item(ring(_)).
item(wand(_)).
item(food(_)).
