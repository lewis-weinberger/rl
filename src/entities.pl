%% entities.pl
%
% Predicates for creating and interacting with non-player characters

:- module(entities, [
  handle_entities/2,
  spawn_entities/2,
  entities_set/5,
  entities_remove/5,
  entities_at/4,

  % defined automatically by entity record
  set_entity_fields/3,
  entity_data/3
]).

:- use_module(library(record)).
:- use_module(library(assoc)).
:- use_module(character).

:- record entity(
  name:atom,
  treasure:list,
  flags:list,
  character:compound
).

%% handle_entities(+State, -NewState).
%
% Update game state based on the activity of entities.
% TODO
handle_entities(State, State).

%% spawn_entities(+Map, -Entities).
%
% Randomly generate non-player Entities within Map.
% TODO randomly generate
spawn_entities(_, Entities) :-
  default_character(C),
  make_entity([name(imp), treasure([]), flags([greedy]), character(C)], E),
  list_to_assoc([3-4-E], Entities).

%% entities_set(+Entities, +X, +Y, +Entity, -NewEntities)
%
% Update entity at coordinate X, Y
entities_set(Entities, X, Y, Entity, NewEntities) :-
  put_assoc(X-Y, Entities, Entity, NewEntities).

%% entities_remove(+Entities, +X, +Y, -Entity, -NewEntities)
%
% Remove entity at coordinate X, Y
entities_remove(Entities, X, Y, Entity, NewEntities) :-
  once(del_assoc(X-Y, Entities, Entity, NewEntities)).

%% entities_at(+Entities, ?X, ?Y, ?Entity)
%
% Query if there is an entity at coordinate X, Y
entities_at(Entities, X, Y, Entity) :-
  gen_assoc(X-Y, Entities, Entity).
