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
  ( dispatch(Key, Goal)
  -> call(Goal, S, Key, NewState)
  ; format(string(M), "Command ~s not recognised.", Key),
    set_message(S, M, NewState)
  ).

%% move(+State, +Key, -NewState)
%
% Move the player (if possible).
move(State, Key, NewState) :-
  get_xy(State, X0, Y0),
  (  direction(Key, X0, Y0, X, Y),
     can_move(State, X, Y)
  -> set_xy(State, X, Y, S),
     set_message(S, "", NewState)
  ;  set_message(State, "That way is obstructed.", NewState)
  ).

%% direction(+Key, +X0, +Y0, -X, -Y)
%
% Find adjacent coordinates in Key direction.
direction(arrowup, X0, Y0, X0, Y) :-
  Y is Y0 - 1.
direction(k, X0, Y0, X0, Y) :-
  Y is Y0 - 1.
direction(arrowdown, X0, Y0, X0, Y) :-
  Y is Y0 + 1.
direction(j, X0, Y0, X0, Y) :-
  Y is Y0 + 1.
direction(arrowright, X0, Y0, X, Y0) :-
  X is X0 + 1.
direction(l, X0, Y0, X, Y0) :-
  X is X0 + 1.
direction(arrowleft, X0, Y0, X, Y0) :-
  X is X0 - 1.
direction(h, X0, Y0, X, Y0) :-
  X is X0 - 1.

%% dispatch(+Key, -Goal)
%
% Map user Key input to the desired Goal.
dispatch(arrowup, move).
dispatch(arrowdown, move).
dispatch(arrowright, move).
dispatch(arrowleft, move).
dispatch(h, move).
dispatch(j, move).
dispatch(k, move).
dispatch(l, move).
