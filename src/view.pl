%% view.pl
%
% Create a view of the current game state.
:- module(view, [
  view_message/2,
  view_map/2,
  view_status/2
]).
:- use_module(state).
:- use_module(player).
:- use_module(levels).
:- use_module(utils).

%% view_message(+State, -String)
%
% Query latest message
view_message(State, String) :-
  state_get_message(State, M),
  format(string(String), "~s\n\n", M).

%% view_status(+State, -String)
%
% Query latest player status
view_status(State, String) :-
  state_get_player(State, Player),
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
  get_xy(State, PX, PY),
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
