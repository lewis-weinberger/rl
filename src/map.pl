%% map.pl
%
% Predicates for creating and interacting with maps.

:- module(map, [
  generate_map/1,
  level_1/1,
  level_20/1,
  map_set/5,
  map_remove/5,
  map_at/4
]).
:- use_module(library(assoc)).
:- use_module(library(strings)).
:- use_module(tiles).

%% generate_map(-Map).
%
% Randomly generate a map.
% TODO implement random generation
generate_map(Map) :-
  level_1(Map).

%% level_1(-Map).
%
% The Map for the first level.
level_1(Map) :-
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

%% level_20(-Map).
%
% The Map for the final level.
level_20(Map) :-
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

%% map_set(+Items, +X, +Y, +Tile, -NewItems)
%
% Update Tile at coordinate X, Y
map_set(Map, X, Y, Tile, NewMap) :-
  put_assoc(X-Y, Map, Tile, NewMap).

%% map_remove(+Map, +X, +Y, -Tile, -NewMap)
%
% Remove Tile at coordinate X, Y
map_remove(Map, X, Y, Tile, NewMap) :-
  once(del_assoc(X-Y, Map, Tile, NewMap)).

%% map_at(+Map, ?X, ?Y, ?Tile)
%
% Query the map at coordinate X, Y.
map_at(Map, X, Y, Tile) :-
  gen_assoc(X-Y, Map, Tile).
map_at(_, _, _, empty).
