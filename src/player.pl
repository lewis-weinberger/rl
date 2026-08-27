%% player.pl
%
% Functionality for handling the player state.
% This state is captured in compound terms:
%     player(x, y, status, ability, inventory)
%     status(hp, mp, xp)
%     ability(str, dex, con, int, wis, char)
%     inventory(gold, items)
%
:- module(player, [
  spawn_player/1,
  player_set_xy/4,
  player_get_xy/3,
  player_set_inventory/4,
  player_get_inventory/3,
  player_get_info/2
]).
:- use_module(library(lists)).
:- use_module(library(reif)).

%% spawn_player(-Player)
%
% Spawn the player somewhere within the map. 
% TODO randomly generate characteristics
spawn_player(player(X, Y, Status, Ability, Inventory)) :-
  X = 2,
  Y = 2,
  Status = status(100, 100, 0),
  Ability = ability(8, 8, 8, 8, 8, 8),
  Inventory = inventory(0, []).

%% player_set_xy(+Player, +X, +Y, -NewPlayer)
%
% Update the player's coordinates
player_set_xy(player(_, _, S, A, I), X, Y, player(X, Y, S, A, I)).

%% player_get_xy(+Player, -X, -Y)
%
% Query the player's coordinates
player_get_xy(player(X, Y, _, _, _), X, Y).

%% player_set_inventory(+Player, +Gold, +Inventory, -NewPlayer)
%
% Set the player's inventory
player_set_inventory(
  player(X, Y, S, A, _),
  G,
  I,
  player(X, Y, S, A, inventory(G, I))
).

%% player_get_inventory(+Player, -Gold, -Inventory)
%
% Get the player's inventory
player_get_inventory(player(_, _, _, _, inventory(G, I)), G, I).

%% player_get_info(+Player, -String)
%
% Get Player information as a String
player_get_info(player(_, _, Status, Ability, Inventory), String) :-
  status_string(Status, S),
  inventory_string(Inventory, I),
  ability_string(Ability, A),
  format(string(String), "~s, ~s~n~s", [S, I, A]).

%% inventory_string(+Inventory, -String)
%
% Get Player inventory summary as string
inventory_string(inventory(G, I), String) :-
  length(I, L),
  if_(L = 1, S = "", S = "s"),
  format(string(String), "Inv: ~d item~s ($~d)", [L, S, G]).

%% status_string(+Status, -String)
%
% Get Player status information as a String
status_string(status(Hp, Mp, Xp), String) :-
  Lv is Xp div 1000,
  format(string(String), "HP: ~d, MP: ~d, Lv: ~d (~d XP)", [Hp, Mp, Lv, Xp]).

%% ability_string(+Ability, -String)
%
% Get Player ability information as a String
ability_string(ability(Str, Dex, Con, Int, Wis, Char), String) :-
  format(string(String),
         "STR: ~d, DEX: ~d, CON: ~d, INT: ~d, WIS: ~d, CHAR: ~d",
         [Str, Dex, Con, Int, Wis, Char]).
