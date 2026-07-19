%% levels.pl
%
%TODO
:- module(levels, [level/2, at/4, tile_code/2]).
:- use_module(library(assoc)).
:- use_module(levels).

level(1, Map) :-
  list_to_assoc(
    [1-1-wall, 1-2-wall, 1-3-wall, 1-4-wall, 1-5-wall,
     2-1-wall, 2-2-floor, 2-3-floor, 2-4-floor, 2-5-wall,
     3-1-wall, 3-2-floor, 3-3-floor, 3-4-floor, 3-5-wall,
     4-1-wall, 4-2-floor, 4-3-floor, 4-4-floor, 4-5-wall,
     5-1-wall, 5-2-wall, 5-3-wall, 5-4-wall, 5-5-wall],
    Map
  ).

%% at(+Map, +X, +Y, -Tile)
%
% Query the map at coordinate X, Y
at(Map, X, Y, Tile) :-
  (get_assoc(X-Y, Map, Tile) -> true ; Tile = empty).

tile_code(empty, 32).  % space
tile_code(wall, 35).   % #
tile_code(floor, 183). % .
tile_code(player, 64). % @
