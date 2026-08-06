%% user_input.pl
%
%TODO
:- module(user_input, [handle_input/3]).
:- use_module(state).
:- use_module(player).

%% handle_input(+Key, +State, -NewState)
%
%TODO
handle_input(Key, State, NewState) :-
  set_last_command(State, Key, S),
  move(S, Key, NewState).

%% move(+State, +Key, -NewState)
%
% Move the player (if possible).
move(State, Key, NewState) :-
  get_xy(State, X0, Y0),
  direction(X0, Y0, Key, X, Y),
  can_move(State, X, Y),
  set_xy(State, X, Y, NewState).
move(State, _, State).

%% direction(+X0, +Y0, +Key, -X, -Y)
%
% Find adjacent coordinates in Key direction.
direction(X0, Y0, arrowup, X0, Y) :-
  Y is Y0 - 1.
direction(X0, Y0, arrowdown, X0, Y) :-
  Y is Y0 + 1.
direction(X0, Y0, arrowright, X, Y0) :-
  X is X0 + 1.
direction(X0, Y0, arrowleft, X, Y0) :-
  X is X0 - 1.
