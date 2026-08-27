%% level.pl
%
% Predicates to interact with levels of the game.
:- module(level, [
  generate_levels/1,
  level_get_n/2,
  level_set_map/3,
  level_get_map/2,
  level_set_entities/3,
  level_get_entities/2,
  level_set_items/3,
  level_get_items/2
]).
:- use_module(map).
:- use_module(entities).
:- use_module(items).

%% generate_level(-Levels)
%
% Generate game levels 
generate_levels(Levels) :-
  findall(
    L,
    (
      between(1, 20, N), 
      once(generate_level(N, L))
    ),
    Levels).

%% generate_level(+N, -Level)
%
% Generate the Nth new Level
generate_level(N, level(N, Map, Entities, Items)) :-
  level_map(N, Map),
  spawn_entities(Map, Entities),
  spawn_items(Map, Items).

%% level_map(+N, -Map)
%
% Generate the Map for the Nth level.
level_map(1, Map) :-
  level_1(Map).
level_map(20, Map) :-
  level_20(Map).
level_map(_, Map) :-
  generate_map(Map).

%% level_get_n(+Level, -N)
%
% Query the level number
level_get_n(level(N, _, _, _), N).

%% level_set_map(+Level, +Map, -NewLevel)
%
% Update Map for given Level
level_set_map(level(N, _, E, I), M, level(N, M, E, I)).

%% level_get_map(+Level, -Map)
%
% Query Map for a given Level
level_get_map(level(_, M, _, _), M).

%% level_set_entities(+Level, +Entities, -NewLevel)
%
% Update Entities for given Level
level_set_entities(level(N, M, _, I), E, level(N, M, E, I)).

%% level_get_entities(+Level, -Entities)
%
% Query Entities for a given Level
level_get_entities(level(_, _, E, _), E).

%% level_set_items(+Level, +Items, -NewLevel)
%
% Update Items for given Level
level_set_items(level(N, M, E, _), I, level(N, M, E, I)).

%% level_get_items(+Level, -Items)
%
% Query Items for a given Level
level_get_items(level(_, _, _, I), I).
