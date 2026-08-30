%% player.pl
%
% Functionality for handling the player state.
% This state is captured in compound terms:
%     player(x, y, status, ability, inventory)
%     status(hp, mp, xp)
%     ability(str, dex, con, int, wis, char)
%     inventory(gold, items)

:- module(player, [
  spawn_player/1,

  % defined automatically by player record
  set_player_fields/3,
  player_data/3,

  % derived from player record
  player_get_info/2
]).
:- use_module(library(record)).
:- use_module(library(lists)).
:- use_module(library(reif)).

:- record player(
  x:integer=2,
  y:integer=2,
  status:compound=status(100, 100, 0),
  ability:compound=ability(8, 8, 8, 8, 8, 8),
  gold:nonneg=0,
  inventory:list=[]
).

%% spawn_player(-Player)
%
% Spawn the player somewhere within the map. 
% TODO randomly generate characteristics
spawn_player(Player) :-
  default_player(Player).

% TODO: split ability and status into separate records

%% player_get_info(+Player, -String)
%
% Get Player information as a String
player_get_info(Player, String) :-
  status_string(Player, S),
  inventory_string(Player, I),
  ability_string(Player, A),
  format(string(String), "~s, ~s~n~s", [S, I, A]).

%% inventory_string(+Player, -String)
%
% Get Player inventory summary as string
inventory_string(Player, String) :-
  player_data(gold, Player, G),
  player_data(inventory, Player, I),
  length(I, L),
  if_(L = 1, S = "", S = "s"),
  format(string(String), "Inv: ~d item~s ($~d)", [L, S, G]).

%% status_string(+Player, -String)
%
% Get Player status information as a String
status_string(Player, String) :-
  player_data(status, Player, status(Hp, Mp, Xp)),
  Lv is Xp div 1000,
  format(string(String), "HP: ~d, MP: ~d, Lv: ~d (~d XP)", [Hp, Mp, Lv, Xp]).

%% ability_string(+Player, -String)
%
% Get Player ability information as a String
ability_string(Player, String) :-
  player_data(ability, Player, ability(Str, Dex, Con, Int, Wis, Char)),
  format(string(String),
         "STR: ~d, DEX: ~d, CON: ~d, INT: ~d, WIS: ~d, CHAR: ~d",
         [Str, Dex, Con, Int, Wis, Char]).
