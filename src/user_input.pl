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
move(State, arrowup, NewState) :-
  get_xy(State, X, Y0),
  Y is Y0 - 1,
  do_move(State, X, Y, NewState).
move(State, arrowdown, NewState) :-
  get_xy(State, X, Y0),
  Y is Y0 + 1,
  do_move(State, X, Y, NewState).
move(State, arrowleft, NewState) :-
  get_xy(State, X0, Y),
  X is X0 - 1,
  do_move(State, X, Y, NewState).
move(State, arrowright, NewState) :-
  get_xy(State, X0, Y),
  X is X0 + 1,
  do_move(State, X, Y, NewState).
move(State, _, State).

%% do_move(+State, +Key, -NewState)
%
% Update player state to reflect move (if possible).
do_move(State, X, Y, NewState) :-
  can_move(State, X, Y),
  get_player(State, Player),
  set_player_xy(Player, X, Y, NewPlayer),
  set_player(State, NewPlayer, NewState).
