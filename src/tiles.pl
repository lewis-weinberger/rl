%% tiles.pl
%
% Tiles representing game objects.

:- module(tiles, [
  blocks/1,
  colourise/2,
  tile_code/2
]).

:- use_module(entities).

%% tile_code(?Tile, ?Code)
%
% ASCII character code for a given game tile.
tile_code(E, C) :-
  nonvar(E),
  functor(E, X, _),
  tile_code_(X, E, C).
tile_code(empty, 32).      % space
tile_code(vwall, 124).     % |
tile_code(hwall, 45).      % -
tile_code(passage, 35).    % #
tile_code(floor, 46).      % .
tile_code(door, 43).       % +
tile_code(stair_up, 60).   % <
tile_code(stair_down, 62). % >
tile_code(player, 64).     % @
tile_code(gold, 36).       % $
tile_code(trap, 94).       % ^

%% tile_code_(+Tile, +Term, -Code)
%
% ASCII character code for a given game tile.
tile_code_(entity, X, C) :-
  entity_data(name, X, N),
  monster(N, C).
tile_code_(armour, _, 91).   % [
tile_code_(weapon, _, 41).   % )
tile_code_(potion, _, 33).   % !
tile_code_(scroll, _, 63).   % ?
tile_code_(ring, _, 61).     % =
tile_code_(wand, _, 47).     % /
tile_code_(food, _, 38).     % &

%% monster(?Tile, ?Code)
%
% ASCII character code for monsters.
monster(anubis, 65).       % A, ancient Egyptian god (final boss)
monster(banshee, 66).      % B, wailing spirit from Irish folklore
monster(chimaera, 67).     % C, firebreathing monster from Greek mythology
monster(dragon, 68).       % D, mythical creature
monster(ettin, 69).        % E, giant from Northumbrian folklore
monster(firebird, 70).     % F, burning bird from Slavic mythology
monster(goblin, 71).       % G, malevolent creature from European folklore
monster(harpy, 72).        % H, human-bird creature from Greek mythology
monster(imp, 73).          % I, mischievous creature from European folklore
monster(jiangshi, 74).     % J, jumping vampire from Chinese folklore
monster(kobalos, 75).      % K, shapeshifting sprite from Greek mythology
monster(limba, 76).        % L, giant snake from Malawian folklore
monster(manticore, 77).    % M, lion-scorpion creature from Persian mythology
monster(nymph, 78).        % N, a nature spirit from Greek mythology
monster(ogre, 79).         % O, a large monster
monster(phantom, 80).      % P, a ghost
monster(qilin, 81).        % Q, a hybrid creature from Chinese mythology
monster(redcap, 82).       % R, a malevolent creature from British folklore
monster(shade, 83).        % S, a ghost from the underworld
monster(troll, 84).        % T, a cave-dwelling creature from Nordic folklore
monster(umibozu, 85).      % U, a sea creature from Japanese folklore
monster(vampire, 86).      % V, a blood-sucking creature from European folklore
monster(wraith, 87).       % W, a ghost
monster(xiao, 88).         % X, a four-winged bird from Chinese mythology
monster(yeth, 89).         % Y, a supernatural dog from British folklore
monster(zombie, 90).       % Z, an undead being from Haitian folklore

%% blocks(?Tile)
%
% Succeeds if Tile is inaccessible to the player.
blocks(E) :-
  nonvar(E),
  functor(E, entity, _).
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
