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
  state_set_items/3,
  state_get_items/2,
  state_set_level/3,
  state_get_level/2,
  state_set_recap/3,
  state_get_recap/2,
  recap_get/5
]).
:- use_module(level).
:- use_module(player).
:- use_module(utils).

%% initial_state(-State)
%
% Generate the initial game state
initial_state(state(Last, Message, Player, Level, Levels, Recap)) :-
  Last = u(null),
  Message = ["Welcome to RL (name tbd)!"],
  generate_levels(Levels),
  nth1(1, Levels, Level),
  spawn_player(Player),
  recap_get(false, 0, [], [], Recap).

%% state_set_command(+State, +Command, -NewState)
%
% Update last command
state_set_command(state(_, S, P, L, LS, R), C, state(C, S, P, L, LS, R)).

%% state_get_command(+State, -Command)
%
% Retrieve last command
state_get_command(State, C) :-
  arg(1, State, C).

%% state_set_message(+State, +Message, -NewState) %
% Update message log
state_set_message(state(C, T, P, L, LS, R), H, state(C, [H|T], P, L, LS, R)).

%% state_get_message(+State, -Message)
%
% Retrieve last message from log
state_get_message(State, S) :-
  arg(2, State, [S|_]).

%% state_get_messages(+State, -Messages)
%
% Retrieve entire message log
state_get_messages(State, S) :-
  arg(2, State, S).

%% state_set_player(+State, +Player, -NewState)
%
% Update player
state_set_player(state(C, S, _, L, LS, R), P, state(C, S, P, L, LS, R)).

%% state_get_player(+State, -Player)
%
% Current player state
state_get_player(State, P) :-
  arg(3, State, P).

%% state_set_map(+State, +Map, -NewState)
%
% Update current level's Map
state_set_map(state(C, S, P, L0, LS, R), M, state(C, S, P, L1, LS, R)) :-
  level_set_map(L0, M, L1).

%% state_get_map(+State, -Map)
%
% Get the current level's Map from State.
state_get_map(State, M) :-
  arg(4, State, L),
  level_get_map(L, M).

%% state_set_entities(+State, +Entities, -NewState)
%
% Update current level's Entities
state_set_entities(state(C, S, P, L0, LS, R), E, state(C, S, P, L1, LS, R)) :-
  level_set_entities(L0, E, L1).

%% state_get_entities(+State, -Entities)
%
% Get the current level's Entities from State.
state_get_entities(State, E) :-
  arg(4, State, L),
  level_get_entities(L, E).

%% state_set_items(+State, +Items, -NewState)
%
% Update current level's Items
state_set_items(state(C, S, P, L0, LS, R), I, state(C, S, P, L1, LS, R)) :-
  level_set_items(L0, I, L1).

%% state_get_items(+State, -Items)
%
% Get the current level's Items from State.
state_get_items(State, I) :-
  arg(4, State, L),
  level_get_items(L, I).

%% state_set_level(+State, +N, -NewState)
%
% Update the current level
state_set_level(state(C, S, P, L0, LS0, R), N, state(C, S, P, L1, LS1, R)) :-
  level_get_n(L0, N0),
  replace_nth1(N0, LS0, L0, LS1),
  nth1(N, LS1, L1).

%% state_get_level(+State, -N)
%
% Get the current level number
state_get_level(state(_, _, _, L, _, _), N) :-
  level_get_n(L, N).

%% state_set_recap(+State, +Recap, -NewState)
%
% Update recap
state_set_recap(state(C, S, P, L, LS, _), R, state(C, S, P, L, LS, R)).

%% state_get_recap(+State, -Recap)
%
% Get recap from State.
state_get_recap(State, R) :-
  arg(6, State, R).

%% recap_get(?T, ?N, ?Page, ?Corpus, ?Recap)
%
% Get recap details or make new recap.
recap_get(T, N, Page, Corpus, recap(T, N, Page, Corpus)).
