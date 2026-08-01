%% levels.pl
%
%TODO
:- module(levels, [level/2, terrain_at/4, tile_code/2, blocks/1]).
:- use_module(library(assoc)).
:- use_module(library(strings)).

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
  X = {|string||
       |########               ##################   ######  #######
       |#......#               #................#   #....#  #.....#
       |#......#################................#   #....#  #.....#
       |#.......................................#   #....####.....#
       |#......#################......###.......#   #.............#
       |#......#               #......# #.......#   #.............#
       |#......#               #......###.......#####.............#
       |#......#               #..................................#
       |#.......#             #................#####..............#
       |#........#           #................#    #.............#
       |##########           ###########...###      #...........#
       |                               #...#         ###########
       |                               #...#
       |                               #####
       |},
  string_codes(X, C),
  mapcodes_to_pairs(C, 0, 0, P-[]),
  list_to_assoc(P, Map).

%% mapcodes_to_pairs(Codes, X, Y, Pairs)
%
% Convert string representation to sparse list of X-Y-Tile pairs
mapcodes_to_pairs([], _, _, A-A).
mapcodes_to_pairs([10|T], _, Y, A) :-
  YY is Y + 1,
  mapcodes_to_pairs(T, 0, YY, A).
mapcodes_to_pairs([H|T], X, Y, A-C) :-
  tile_code(Tile, H),
  A = [X-Y-Tile|B],
  XX is X + 1,
  mapcodes_to_pairs(T, XX, Y, B-C).

%% terrain_at(+Map, +X, +Y, -Tile)
%
% Query the map at coordinate X, Y
terrain_at(Map, X, Y, Tile) :-
  (get_assoc(X-Y, Map, Tile) -> true ; Tile = empty).

%% tile_code(+Tile, -Code)
%
% Query character code for a given game tile.
tile_code(empty, 32).   % space
tile_code(wall, 35).    % #
tile_code(floor, 46).   % .
tile_code(player, 64).  % @
tile_code(hostile, 72). % H
tile_code(item, 126).   % ~
tile_code(_, 63).       % ?

%% blocks(+Tile)
%
% Succeeds if Tile is inaccessible to the player.
blocks(hostile).
blocks(item).
blocks(empty).
blocks(wall).
