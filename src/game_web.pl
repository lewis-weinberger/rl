%% game_web.pl
%
%TODO
:- module(game, [main/0]).
:- use_module(library(wasm)).

main :-
  initial_state(State),
  game_loop(State).

%TODO
initial_state([]).

%% game_loop(+State)
%
%TODO
game_loop(State) :-
  repeat,
  read_keypress(K),
  handle_input(K, State, NewState),
  game_loop(NewState).

%% read_keypress(-Key)
%
% Yields to the browser to wait for keyboard input
% from the user (see readKey defined in index.html)
read_keypress(Key) :-
  Promise := readKey(),
  await(Promise, Keydown),
  Key := Keydown.key.

%% handle_input(+Key, +State, -NewState)
%
%TODO
handle_input(a, State, NewState) :-
  NewState = State,
  _ := console.log("Key pressed: a").
handle_input(_, State, NewState) :-
  NewState = State.
