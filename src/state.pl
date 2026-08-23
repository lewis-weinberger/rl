%% state.pl
%
% Predicates to encapsulate the game state:
%   state(Command, Mesage, Player, Map, Entities)
:- module(state, [
  initial_state/1,
  state_set_command/3,
  state_get_command/2,
  state_set_message/3,
  state_get_message/2,
  state_set_player/3,
  state_get_player/2,
  state_set_map/3,
  state_get_map/2,
  state_set_entities/3,
  state_get_entities/2
]).
:- use_module(levels).
:- use_module(player).
:- use_module(entities).

%% initial_state(-State)
%
% Generate the initial game state
initial_state(state(u(null), Message, Player, Map, Entities)) :-
  level(1, Map),
  spawn_player(Map, Player),
  spawn_entities(Map, Entities),
  Message = "Welcome to RL (name tbd)!".

%% state_set_command(+State, +Command, -NewState)
%
% Update last command
state_set_command(state(_, S, P, M, E), C, state(C, S, P, M, E)).

%% state_get_command(+State, -Command)
%
% Retrieve last command
state_get_command(state(C, _, _, _, _), C).

%% state_set_message(+State, +Message, -NewState) %
% Update message log
state_set_message(state(C, _, P, M, E), S, state(C, S, P, M, E)).

%% state_get_message(+State, -Message)
%
% Retrieve last message from log
state_get_message(state(_, S, _, _, _), S).

%% state_set_player(+State, +Player, -NewState)
%
% Update player
state_set_player(state(C, S, _, M, E), P, state(C, S, P, M, E)).

%% state_get_player(+State, -Player)
%
% Current player state
state_get_player(state(_, _, P, _, _), P).

%% state_set_map(+State, +Map, -NewState)
%
% Update map
state_set_map(state(C, S, P, _, E), M, state(C, S, P, M, E)).

%% state_get_map(+State, -Map)
%
% Get the Map from State.
state_get_map(state(_, _, _, M, _), M).

%% state_set_entities(+State, +Entities, -NewState)
%
% Update entities
state_set_entities(state(C, S, P, M, _), E, state(C, S, P, M, E)).

%% state_get_entities(+State, -Entities)
%
% Get the Entities from State.
state_get_entities(state(_, _, _, _, E), E).
