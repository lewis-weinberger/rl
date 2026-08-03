%% entities.pl
%
%TODO
:- module(entities, [spawn_entities/2, entity_at/4]).
:- use_module(library(assoc)).
:- use_module(levels).

%% spawn_entities(+Map, -Entities).
%
% Randomly generate non-player Entities within Map.
spawn_entities(_, Entities) :-
  %TODO randomly generate
  list_to_assoc([3-4-hostile, 4-2-potion], Entities).

%% entity_at(+Entities, +X, +Y, -Entity)
%
% Query if there is an entity at coordinate X, Y
entity_at(Entities, X, Y, Entity) :-
  get_assoc(X-Y, Entities, Entity).
