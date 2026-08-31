%% view.pl
%
% Create a view of the current game state.

:- module(view, [
  render/3
]).
:- use_module(state).
:- use_module(player).
:- use_module(tiles).
:- use_module(helpers).

%% view_message(+State, -String)
%
% Query latest message
view_message(State, String) :-
  state_message(State, M),
  format(string(String), "~s\n\n", M).

%% view_status(+State, -String)
%
% Query latest player status
view_status(State, String) :-
  state_data(player, State, Player),
  player_get_info(Player, Info),
  format(string(String), "\n\n~s\n", Info).

%% view_map(+State, -String)
%
% Query map cells within viewport
% Assumes 80x25 screen:
%   - 1 line reserved for message
%   - 1 line blank
%   - 20 lines reserved for map
%   - 1 line blank
%   - 2 lines reserved for status
view_map(State, String) :-
  state_player_xy(State, PX, PY),
  X0 is PX - 40,
  X1 is PX + 39,
  Y0 is PY - 9,
  Y1 is PY + 10,
  view_codes(State, X0, X1, Y0, Y1, X0, Y0, Codes-[]),
  string_codes(String, Codes).

%% view_codes(+State, +X0, +X1, +Y0, +Y1, +X, +Y, -Codes)
%
% Use a difference list to construct a list of character
% codes representing tiles within the map view.
view_codes(State, X0, X1, Y0, Y1, X, Y, A-C) :-
  (  Y > Y1 % all rows visited
  -> A = C
  ;  X > X1 % at the end of a row, start next one
  -> ( Y == Y1 -> A = B ; A = [10|B] ),
     YY is Y + 1,
     view_codes(State, X0, X1, Y0, Y1, X0, YY, B-C)
  ;  topmost_at(State, X, Y, T), % within row
     functor(T, Tile, _),
     tile_code(Tile, Code),
     A = [Code|B],
     XX is X + 1,
     view_codes(State, X0, X1, Y0, Y1, XX, Y, B-C)
  ).

%% render(+State, +View)
%
% Call the View goal to render the game state
render(Colourise, State, View) :-
  if_(
    state_recap_data(active, State),
    view_recap(State, String),
    view_game(Colourise, State, String)
  ),
  call(View, String).

%% view_recap(+State, -String)
%
% Create a view of a page of text, for example:
%   - list of items in player's inventory
%   - previous messages from the log
%   - command help
view_recap(State, String) :-
  state_recap_data(page, State, List),
  atomics_to_string(List, "\n", String).

%% view_game(+State, -String)
%
% Create a view of the game including:
%   - last message from the log
%   - map
%   - player status
view_game(Colourise, State, String) :-
  view_message(State, X),
  view_map(State, Y0),
  if_(Colourise = true, colourise(Y0, Y), Y = Y0),
  view_status(State, Z),
  atomics_to_string([X, Y, Z], String).
