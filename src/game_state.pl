%% game_state.pl
%
%TODO
:- module(game_state, [
  initial_state/1,
  view_map/2,
  set_last_command/3,
  get_last_command/2
]).
:- use_module(levels).

initial_state(state("", player(2, 2), Map)) :-
  level(1, Map).

%% view_map(+State, -String)
%
% Query map cells within 80x25 viewport
view_map(state(_, player(X, Y), Map), String) :-
  X0 is X - 40,
  X1 is X + 39,
  Y0 is Y - 12,
  Y1 is Y + 12,
  view_codes(Map, X1, X0, X1, Y0, Y1, [10], Codes),
  string_codes(String, Codes).

% Work backwords to prepend codes
view_codes(_, _, _, _, Y0, Y, R, R) :-
  Y < Y0.
view_codes(Map, X0, X0, X1, Y0, Y, T, R) :-
  at(Map, X0, Y, C),
  tile_code(C, H),
  YY is Y - 1,
  view_codes(Map, X1, X0, X1, Y0, YY, [10,H|T], R).
view_codes(Map, X, X0, X1, Y0, Y, T, R) :-
  X > X0,
  at(Map, X, Y, C),
  tile_code(C, H),
  XX is X - 1,
  view_codes(Map, XX, X0, X1, Y0, Y, [H|T], R).

%% player_x(+State, -X)
%
% Current x coordinate of player
player_x(state(_, player(X, _), _), X).

%% player_y(+State, -Y)
%
% Current y coordinate of player
player_y(state(_, player(_, Y), _), Y).

%% set_last_command(+State, +Command, -NewState)
%
% Update last command
set_last_command(state(_, P, M), C, state(C, P, M)).

%% get_last_command(+State, -Command)
%
% Retrieve last command
get_last_command(state(C, _, _), C).
