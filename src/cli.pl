%% cli.pl
%
% This module is intended for debugging at the command line
% rather than as a full-fledged terminal version.

:- module(cli, [main/0]).
:- attach_packs(packs, [replace(true)]).

% Add print_stack_frame/0 to the game loop for debugging
:- multifile user:term_expansion/2.
user:term_expansion((Head :- OldBody), (Head :- NewBody)) :-
  functor(Head, game_loop, _),
  NewBody = (cli:print_stack_frame, OldBody).

:- use_module(library(readutil)).
:- use_module(game).
:- use_module(keys).
:- use_module(state).

%% main/0
%
% Game entry point
main :-
  initial_state(State),
  game_loop(false, State, write, cli:read_keypress, cli:quit).

%% quit(+State)
%
% Exit condition to leave the game
quit(_) :-
  writeln("You have quit the game!"),
  halt.

%% read_keypress(-Key)
%
% Read a line of user input.
read_keypress(Key) :-
  write("\n> "),
  read_line_to_string(user_input, String),
  string_to_key(String, Key).

% Print current stack frame to check whether
% tail-call optimisation is working or if we've
% missed some sneaky choice-points
print_stack_frame :-
  prolog_current_frame(F),
  format(user_error, "frame ~d~n", F).
