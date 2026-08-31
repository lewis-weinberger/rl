%% tiles.pl
%
% Tiles representing game objects.

:- module(tiles, [
  blocks/1,
  colourise/2,
  tile_code/2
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

%% colourise(String, NewString)
%
% Style certain characters with colour for the web version.
% NB: this is the lazy approach that modifies the view after
% the fact. A more efficient approach would be to do this when
% the view is constructed
colourise(String, NewString) :-
  replacements(List),
  web_re_replace(List, String, NewString).

%% web_re_replace
%
% Regex replacements to add colour for the web version
web_re_replace([], String, String).
web_re_replace([Pattern-With|T], String, Final) :-
  re_replace(Pattern/g, With, String, NewString),
  web_re_replace(T, NewString, Final).

%% replacements(List)
%
% Regex patterns and replacements for each colour
% NB: this is a bit of a hack using intermediate placeholders
% to avoid subsequent replacements overwriting previous changes.
% It would be better to do all the replacements simultaneously!
replacements(List) :-
  List = [
    "(\\[|\\)|!|\\?|=|/|&)"-"\u00c0\\1\u00c4", % items
    "([a-zA-Z])"-"\u00c1\\1\u00c4",            % enemies
    "(\\.|\\||-|#)"-"\u00c2\\1\u00c4",         % static terrain
    "(\\+|>|<)"-"\u00c3\\1\u00c4",             % mobile terrain
    "\u00c0"-"<span style=\"color:orange\">",
    "\u00c1"-"<span style=\"color:red\">",
    "\u00c2"-"<span style=\"color:grey\">",
    "\u00c3"-"<span style=\"color:magenta\">",
    "\u00c4"-"</span>"
  ].
