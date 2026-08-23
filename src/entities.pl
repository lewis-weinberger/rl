%% entities.pl
%
% Predicates encapsulating entities like non-player characters and items
:- module(entities, [
  spawn_entities/2,
  entities_set/5,
  entities_remove/5,
  entities_at/4
]).
:- use_module(library(assoc)).
:- use_module(levels).

%% spawn_entities(+Map, -Entities).
%
% Randomly generate non-player Entities within Map.
spawn_entities(_, Entities) :-
  %TODO randomly generate
  list_to_assoc([3-4-hostile(todo), 4-2-potion(25)], Entities).

%% entities_set(+Entities, +X, +Y, +Entity, -NewEntities)
%
% Update entity at coordinate X, Y
entities_set(Entities, X, Y, Entity, NewEntities) :-
  put_assoc(X-Y, Entities, Entity, NewEntities).

%% entities_remove(+Entities, +X, +Y, -Entity, -NewEntities)
%
% Remove entity at coordinate X, Y
entities_remove(Entities, X, Y, Entity, NewEntities) :-
  del_assoc(X-Y, Entities, Entity, NewEntities).

%% entities_at(+Entities, ?X, ?Y, ?Entity)
%
% Query if there is an entity at coordinate X, Y
entities_at(Entities, X, Y, Entity) :-
  gen_assoc(X-Y, Entities, Entity).
