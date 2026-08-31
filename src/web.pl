%% web.pl
%
% The web version of rl uses the WASM build of SWI-Prolog
% to run the game in the browser.

:- module(web, [main/0]).
:- attach_packs(packs, [replace(true)]).
:- use_module(library(wasm)).
:- use_module(game).
:- use_module(keys).
:- use_module(state).

%% main/0
%
% Game entry point
main :-
  initial_state(State),
  game_loop(true, State, web:update_pre, web:read_keypress, web:quit).

%% quit(+State)
%
% Exit condition to leave the game
quit(_) :-
  update_pre("You have quit the game! Refresh this page to start again.").

%% read_keypress(-Key)
%
% Yields to the browser to wait for keyboard input
% from the user (see readKey defined in index.html)
read_keypress(Key) :-
  Promise := readKey(),
  await(Promise, String),
  string_to_key(String, Key).

%% update_pre(+String)
%
% Render String into a <pre> element in the web page
% (see index.html)
update_pre(String) :-
  Pre := document.getElementById("game"),
  Pre.innerHTML := #String.
