%% utils.pl
%
% Useful predicates to interact with game state
:- module(utils, [
  at/4,
  can_move_t/4,
  adjacent/5,
  set_xy/4,
  get_xy/3,
  set_entity/5,
  get_entity/4
]).
:- use_module(library(reif)).
:- use_module(library(clpfd)).
:- use_module(state).
:- use_module(levels).
:- use_module(player).
:- use_module(entities).

%% at(State, X, Y, C)
%
% Query if anything is at coordinate X, Y
at(State, PX, PY, player) :-
  get_xy(State, PX, PY).
at(State, X, Y, C) :-
  state_get_entities(State, Entities),
  entities_at(Entities, X, Y, C).
at(State, X, Y, C) :-
  state_get_map(State, Map),
  map_at(Map, X, Y, C).

%% can_move(State, X, Y)
%
% Check if the player can move to coordinates X, Y.
can_move(State, X, Y) :-
  get_xy(State, X0, Y0),
  adjacent(X0, Y0, X, Y, 1),
  \+ (
    at(State, X, Y, C),
    blocks(C)
  ).

%% can_move_t(State, X, Y, Cond)
%
% Reified can_move
can_move_t(State, X, Y, Cond) :-
  (can_move(State, X, Y) -> Cond = true; Cond = false).

%% adjacent(X0, Y0, X, Y, D)
%
% Determine if coordinates are adjacent within a distance D.
adjacent(X0, Y0, X, Y, D) :-
  X #=< X0 + D,
  X #>= X0 - D,
  Y #=< Y0 + D,
  Y #>= Y0 - D.

%% set_xy(+State, +X, +Y, -NewState)
%
% Set current player coordinates.
set_xy(State, X, Y, NewState) :-
  state_get_player(State, Player),
  player_set_xy(Player, X, Y, NewPlayer),
  state_set_player(State, NewPlayer, NewState).

%% get_xy(+State, -X, -Y)
%
% Get current player coordinates.
get_xy(State, X, Y) :-
  state_get_player(State, Player),
  player_get_xy(Player, X, Y).

%% set_entity(+State, +X, +Y, +Entity, -NewState)
%
% Update the entity at coordinate X, Y
set_entity(State, X, Y, Entity, NewState) :-
  state_get_entities(State, Entities),
  entities_set(Entities, X, Y, Entity, NewEntities),
  state_set_entities(State, NewEntities, NewState).

%% get_entity(+State, +X, +Y, -Entity)
%
% Get entity at coordinate X, Y
get_entity(State, X, Y, Entity) :-
  state_get_entities(State, Entities),
  entities_at(Entities, X, Y, Entity).
