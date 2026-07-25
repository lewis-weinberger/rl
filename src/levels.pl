%% levels.pl
%
%TODO
:- module(levels, [level/2, at_map/4, tile_code/2, accessible/1]).
:- use_module(library(assoc)).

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
  list_to_assoc(
    [1-1-wall, 1-2-wall,  1-3-wall,  1-4-wall,  1-5-wall,
     2-1-wall, 2-2-floor, 2-3-floor, 2-4-floor, 2-5-wall,
     3-1-wall, 3-2-floor, 3-3-floor, 3-4-floor, 3-5-wall,
     4-1-wall, 4-2-floor, 4-3-floor, 4-4-floor, 4-5-wall,
     5-1-wall, 5-2-wall,  5-3-wall,  5-4-floor, 5-5-wall,
                          6-3-wall,  6-4-floor, 6-5-wall,
                          7-3-wall,  7-4-wall,  7-5-wall],
    Map
  ).

%% at_map(+Map, +X, +Y, -Tile)
%
% Query the map at coordinate X, Y
at_map(Map, X, Y, Tile) :-
  (get_assoc(X-Y, Map, Tile) -> true ; Tile = empty).

%% tile_code(+Tile, -Code)
%
% Query character code for a given game tile.
tile_code(empty, 32).   % space
tile_code(wall, 35).    % #
tile_code(floor, 183).  % .
tile_code(player, 64).  % @
tile_code(hostile, 72). % H
tile_code(item, 126).   % ~
tile_code(_, 63).       % ?

%% accessible(+Tile)
%
% Succeeds if Tile is accessible to the player.
accessible(floor).
