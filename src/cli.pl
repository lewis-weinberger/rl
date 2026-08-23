%% cli.pl
%
% This module is intended for debugging at the command line
% rather than as a full-fledged terminal version.
:- module(cli, [main/0]).
:- attach_packs(packs, [replace(true)]).
:- use_module(library(readutil)).
:- use_module(keys).
:- use_module(state).
:- use_module(user_input).
:- use_module(view).

main :-
  set_prolog_flag(unknown, error),
  initial_state(State),
  game_loop(State).

%% game_loop(+State)
%
% Main game loop.
game_loop(State) :-
  state_get_command(State, C),
  C == u('Q'),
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
% Read a line of user input.
read_keypress(Key) :-
  write("\n> "),
  read_line_to_string(user_input, String),
  string_to_key(String, Key).

%% render(+State)
%
% Display view of the game state to current_output stream
render(State) :-
  view_message(State, X),
  write(X),
  view_map(State, Y),
  write(Y),
  view_status(State, Z),
  write(Z).
