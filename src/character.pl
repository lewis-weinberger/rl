%% character.pl
%
% Functionality for handling character state.

:- module(character, [
  % defined automatically by character record
  default_character/1,
  make_character/2,
  set_character_fields/3,
  character_data/3,

  % derived from character record
  character_status/2,
  character_ability/2
]).

:- use_module(library(record)).

:- record character(
  hp:nonneg=10,
  mp:nonneg=10,
  xp:nonneg=0,
  str:nonneg=5,
  dex:nonneg=5,
  con:nonneg=5,
  int:nonneg=5,
  wis:nonneg=5,
  char:nonneg=5,
  weapon:compound=weapon("Stick", 1, 3),
  armour:compound=armour("Clothes", 5)
).

%% character_status(+Character, -Status)
%
% Query the Status of given Character
character_status(Character, status(Hp, Mp, Xp)) :-
  character_data(hp, Character, Hp),
  character_data(mp, Character, Mp),
  character_data(xp, Character, Xp).

%% character_ability(+Character, -Ability)
%
% Query the Ability of given Character
character_ability(Character, ability(Str, Dex, Con, Int, Wis, Char)) :-
  character_data(str, Character, Str),
  character_data(dex, Character, Dex),
  character_data(con, Character, Con),
  character_data(int, Character, Int),
  character_data(wis, Character, Wis),
  character_data(char, Character, Char).
