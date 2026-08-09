%% player.pl
%
% Functionality for handling the player state.
% This state is captured in compound terms:
%     player(x, y, status, ability, inventory)
%     status(hp, mp, xp)
%     ability(str, dex, con, int, wis, char)
%
:- module(player, [
  spawn_player/2,
  set_player_xy/4,
  get_player_xy/3,
  pick_up/3,
  drop/3,
  get_info/2
]).
:- use_module(library(lists)).
:- use_module(levels).

%% spawn_player(+Map, -Player)
%
% Spawn the player somewhere within the map. 
spawn_player(_, player(X, Y, Status, Ability, Inventory)) :-
  %TODO randomly generate
  X = 2,
  Y = 2,
  Status = status(100, 100, 0),
  Ability = ability(8, 8, 8, 8, 8, 8),
  Inventory = [].

%% set_player_xy(+Player, +X, +Y, -NewPlayer)
%
% Update the player's coordinates
set_player_xy(player(_, _, S, A, I), X, Y, player(X, Y, S, A, I)).

%% get_player_xy(+Player, -X, -Y)
%
% Query the player's coordinates
get_player_xy(player(X, Y, _, _, _), X, Y).

%% pick_up(+Player, +Item, -NewPlayer)
%
% Add an item to the player's inventory
pick_up(player(X, Y, S, A, I), Item, player(X, Y, S, A, II)) :-
  append(I, [Item], II).

%% drop(+Player, +Item, -NewPlayer)
%
% Drop an item to the player's inventory
drop(player(X, Y, S, A, I), Item, player(X, Y, S, A, II)) :-
  delete(I, Item, II).

%% get_info(+Player, -String)
%
% Get Player information as a String
get_info(player(_, _, Status, Ability, Inventory), String) :-
  length(Inventory, L),
  status_string(Status, X),
  ability_string(Ability, Y),
  format(string(String), "~s, Inv: ~d~n~s", [X, L, Y]).

%% status_string(+Player, -String)
%
% Get Player status information as a String
status_string(status(Hp, Mp, Xp), String) :-
  Lv is Xp div 1000,
  format(string(String), "HP: ~d, MP: ~d, Lv: ~d (~d XP)", [Hp, Mp, Lv, Xp]).

%% ability_string(+Player, -String)
%
% Get Player ability information as a String
ability_string(ability(Str, Dex, Con, Int, Wis, Char), String) :-
  format(string(String),
         "STR: ~d, DEX: ~d, CON: ~d, INT: ~d, WIS: ~d, CHAR: ~d",
         [Str, Dex, Con, Int, Wis, Char]).
