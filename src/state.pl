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
  state_get_messages/2,
  state_set_player/3,
  state_get_player/2,
  state_set_map/3,
  state_get_map/2,
  state_set_entities/3,
  state_get_entities/2,
  state_set_recap/3,
  state_get_recap/2,
  recap_get/5
]).
:- use_module(levels).
:- use_module(player).
:- use_module(entities).

%% initial_state(-State)
%
% Generate the initial game state
initial_state(state(Last, Message, Player, Map, Entities, Recap)) :-
  Last = u(null),
  Message = ["Welcome to RL (name tbd)!"],
  level(1, Map),
  spawn_player(Map, Player),
  spawn_entities(Map, Entities),
  recap_get(false, 0, [], [], Recap).

%% state_set_command(+State, +Command, -NewState)
%
% Update last command
state_set_command(state(_, S, P, M, E, R), C, state(C, S, P, M, E, R)).

%% state_get_command(+State, -Command)
%
% Retrieve last command
state_get_command(State, C) :-
  arg(1, State, C).

%% state_set_message(+State, +Message, -NewState) %
% Update message log
state_set_message(state(C, T, P, M, E, R), H, state(C, [H|T], P, M, E, R)).

%% state_get_message(+State, -Message)
%
% Retrieve last message from log
state_get_message(State, S) :-
  arg(2, State, [S|_]).

%% state_get_messages(+State, -Messages)
%
% Retrieve message log
state_get_messages(State, S) :-
  arg(2, State, S).

%% state_set_player(+State, +Player, -NewState)
%
% Update player
state_set_player(state(C, S, _, M, E, R), P, state(C, S, P, M, E, R)).

%% state_get_player(+State, -Player)
%
% Current player state
state_get_player(State, P) :-
  arg(3, State, P).

%% state_set_map(+State, +Map, -NewState)
%
% Update map
state_set_map(state(C, S, P, _, E, R), M, state(C, S, P, M, E, R)).

%% state_get_map(+State, -Map)
%
% Get the Map from State.
state_get_map(State, M) :-
  arg(4, State, M).

%% state_set_entities(+State, +Entities, -NewState)
%
% Update entities
state_set_entities(state(C, S, P, M, _, R), E, state(C, S, P, M, E, R)).

%% state_get_entities(+State, -Entities)
%
% Get the Entities from State.
state_get_entities(State, E) :-
  arg(5, State, E).

%% state_set_recap(+State, +Recap, -NewState)
%
% Update recap
state_set_recap(state(C, S, P, M, E, _), R, state(C, S, P, M, E, R)).

%% state_get_recap(+State, -Recap)
%
% Get recap from State.
state_get_recap(State, R) :-
  arg(6, State, R).

%% recap_get(?T, ?N, ?Page, ?Corpus, ?Recap)
%
% Get recap details or make new recap.
recap_get(T, N, Page, Corpus, recap(T, N, Page, Corpus)).
