%% web.pl
%
% The web version of rl uses the WASM build of SWI-Prolog
% to run the game in the browser.
:- module(web, [main/0]).
:- attach_packs(packs, [replace(true)]).
:- use_module(library(wasm)).
:- use_module(keys).
:- use_module(state).
:- use_module(user_input).
:- use_module(view).

main :-
  initial_state(State),
  game_loop(State).

%% game_loop(+State)
%
% Loop to take user input, update game state and render
game_loop(State) :-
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
  await(Promise, String),
  string_to_key(String, Key).

%% render(+State)
%
% Render the current frame of game output into
% a <pre> element in the web page (see index.html)
render(State) :-
  view_message(State, X),
  view_map(State, Y),
  view_status(State, Z),
  Pre := document.getElementById("game"),
  Pre.innerHTML := #X + #Y + #Z.
