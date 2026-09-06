%% player.pl
%
% Functionality for handling the player state.

:- module(player, [
  spawn_player/1,

  % defined automatically by player record
  set_player_fields/3,
  player_data/3,

  % derived from player record
  player_get_info/2,
  set_player_character_fields/3,
  player_character_data/3,
  player_status/2,
  player_ability/2
]).

:- use_module(library(record)).
:- use_module(library(lists)).
:- use_module(library(reif)).
:- use_module(character).

:- record player(
  x:integer=2,
  y:integer=2,
  character:compound,
  gold:nonneg=0,
  inventory:list=[]
).

%% spawn_player(-Player)
%
% Spawn the player somewhere within the map. 
% TODO randomly generate characteristics
spawn_player(Player) :-
  make_character([
    hp(100),
    mp(100),
    str(8),
    dex(8),
    con(8),
    int(8),
    wis(8),
    char(8)
  ], C),
  make_player([character(C)], Player).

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

%% set_player_character_fields(+Fields, Player, NewPlayer)
%
% Update player's character Fields
set_player_character_fields(Fields, Player, NewPlayer) :-
  player_data(character, Player, C),
  set_character_fields(Fields, C, NewC),
  set_player_fields([character(NewC)], Player, NewPlayer).

%% player_character_data(+Field, +Player, -Value)
%
% Get Character information for Player
player_character_data(Field, Player, Value) :-
  player_data(character, Player, C),
  character_data(Field, C, Value).

%% player_status(+Player, -Status)
%
% Get Status information for Player
player_status(Player, Status) :-
  player_data(character, Player, C),
  character_status(C, Status).

%% player_ability(+Player, -Ability)
%
% Get Ability information for Player
player_ability(Player, Ability) :-
  player_data(character, Player, C),
  character_ability(C, Ability).

%% status_string(+Player, -String)
%
% Get Player status information as a String
status_string(Player, String) :-
  player_status(Player, status(Hp, Mp, Xp)),
  Lv is Xp div 1000,
  format(string(String), "HP: ~d, MP: ~d, Lv: ~d (~d XP)", [Hp, Mp, Lv, Xp]).

%% ability_string(+Player, -String)
%
% Get Player ability information as a String
ability_string(Player, String) :-
  player_ability(Player, ability(Str, Dex, Con, Int, Wis, Char)),
  format(string(String),
         "STR: ~d, DEX: ~d, CON: ~d, INT: ~d, WIS: ~d, CHAR: ~d",
         [Str, Dex, Con, Int, Wis, Char]).
