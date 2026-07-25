%% game_cli.pl
%
%TODO
:- module(game_cli, [main/0]).
:- use_module(library(readutil)).
:- use_module(game_state).
:- use_module(user_input).

main :-
  initial_state(State),
  game_loop(State).

%% game_loop(+State)
%
%TODO
game_loop(State) :-
  get_last_command(State, C),
  C = "quit",
  halt.
game_loop(State) :-
  repeat,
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
  view_map(State, X),
  write(X).
