%% level.pl
%
% Predicates to interact with levels of the game.

:- module(level, [
  generate_levels/1,

  % automatically defined by level record
  set_level_fields/3,
  level_data/3,

  % derived from state record
  level_put/6,
  level_remove/6,
  level_get/5
]).
:- use_module(library(record)).
:- use_module(map).
:- use_module(entities).
:- use_module(items).

:- record level(
  n:nonneg,  % level number
  map,       % floor map for this level
  entities,  % entities present on this level
  items      % items present on this level
).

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
generate_level(N, Level) :-
  level_generate_map(N, M),
  spawn_entities(M, E),
  spawn_items(M, I),
  make_level([n(N), map(M), entities(E), items(I)], Level).

%% level_generate_map(+N, -Map)
%
% Generate the Map for the Nth level.
level_generate_map(1, Map) :-
  level_1(Map).
level_generate_map(20, Map) :-
  level_20(Map).
level_generate_map(_, Map) :-
  generate_map(Map).

%% level_put(+Type, +X, +Y, +Level, +NewThing, -NewLevel)
%
% Add a new thing to a level
level_put(Type, X, Y, Level, NewThing, NewLevel) :-
  level_data(Type, Level, A0),
  level_put_(Type, X, Y, NewThing, A0, A),
  Term =.. [Type, A],
  set_level_field(Term, Level, NewLevel).

%% level_remove(+Type, +X, +Y, +Level, +Thing, -NewLevel)
%
% Remove a thing from a level
level_remove(Type, X, Y, Level, Thing, NewLevel) :-
  level_data(Type, Level, A0),
  level_remove_(Type, X, Y, Thing, A0, A),
  Term =.. [Type, A],
  set_level_field(Term, Level, NewLevel).

%% level_get(+Type, +X, +Y, +Level, -Thing)
%
% Query the thing at X, Y
level_get(Type, X, Y, Level, Thing) :-
  level_data(Type, Level, A),
  level_get_(Type, X, Y, Thing, A).

level_put_(map, X, Y, NewThing, A0, A) :-
  map_set(A0, X, Y, NewThing, A).
level_put_(entities, X, Y, NewThing, A0, A) :-
  entities_set(A0, X, Y, NewThing, A).
level_put_(items, X, Y, NewThing, A0, A) :-
  items_set(A0, X, Y, NewThing, A).

level_remove_(map, X, Y, Thing, A0, A) :-
  map_remove(A0, X, Y, Thing, A).
level_remove_(entities, X, Y, Thing, A0, A) :-
  entities_remove(A0, X, Y, Thing, A).
level_remove_(items, X, Y, Thing, A0, A) :-
  items_remove(A0, X, Y, Thing, A).

level_get_(map, X, Y, Thing, A) :-
  map_at(A, X, Y, Thing).
level_get_(entities, X, Y, Thing, A) :-
  entities_at(A, X, Y, Thing).
level_get_(items, X, Y, Thing, A) :-
  items_at(A, X, Y, Thing).
