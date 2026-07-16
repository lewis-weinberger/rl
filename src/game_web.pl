%% game_web.pl
%
%TODO
:- module(game_web, [main/0]).
:- use_module(library(wasm)).

main :-
  initial_state(State),
  game_loop(State).

%TODO
initial_state(["Loading..."]).

%% game_loop(+State)
%
%TODO
game_loop(State) :-
  repeat,
  render(State),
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
  Key := Keydown.key.toLowerCase().

%% handle_input(+Key, +State, -NewState)
%
%TODO
handle_input(Key, _, NewState) :-
  _ := console.log(#Key),
  NewState = [Key].

%% render(+State)
%
%TODO
render(State) :-
  member(X, State),
  Pre := document.getElementById("game"),
  Pre.innerHTML := #X.
