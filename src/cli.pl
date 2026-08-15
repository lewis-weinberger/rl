%% cli.pl
%
% This module is intended for debugging at the command line
% rather than as a full-fledged terminal version.
:- module(cli, [main/0]).
:- use_module(library(readutil)).
:- use_module(state).
:- use_module(user_input).

main :-
  initial_state(State),
  game_loop(State).

%% game_loop(+State)
%
%TODO
game_loop(State) :-
  get_last_command(State, C),
  C == "quit",
  halt.
game_loop(State) :-
  prolog_current_frame(F),
  format(user_error, "frame ~d~n", F), % check that TCO is working
  render(State),
  read_keypress(K),
  handle_input(K, State, NewState),
  game_loop(NewState).

%% read_keypress(-Key)
%
%TODO
read_keypress(Key) :-
  write("\n> "),
  read_line_to_string(user_input, Key).

%% render(+State)
%
%TODO
render(State) :-
  view_message(State, X),
  write(X),
  view_map(State, Y),
  write(Y),
  view_status(State, Z),
  write(Z).
