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
:- use_module(entities).
:- use_module(player).

initial_state(state("", Player, Map, Entities)) :-
  level(1, Map),
  spawn_player(Map, Player),
  spawn_entities(Map, Entities).

%% view_map(+State, -String)
%
% Query map cells within 80x25 viewport
view_map(State, String) :-
  State = state(_, player(PX, PY), _, _),
  X0 is PX - 40,
  X1 is PX + 39,
  Y0 is PY - 12,
  Y1 is PY + 12,
  view_codes(State, X0, X1, Y0, Y1, X0, Y0, Codes-[]),
  string_codes(String, Codes).

%% view_codes(+State, +X0, +X1, +Y0, +Y1, +X, +Y, -Codes)
%
% Use a difference list to construct a list of character
% codes representing tiles within the map view.
view_codes(_, _, _, _, Y1, _, Y, A-A) :-
  % completed once all rows have been queried
  Y > Y1.
view_codes(State, X0, X1, Y0, Y1, X, Y, A-C) :-
  % at the end of a row, append a newline and start next row
  X > X1,
  ( Y == Y1 -> A = B ; A = [10|B] ),
  YY is Y + 1,
  view_codes(State, X0, X1, Y0, Y1, X0, YY, B-C).
view_codes(State, X0, X1, Y0, Y1, X, Y, A-C) :-
  % within row, query each coordinate and append tile
  at(State, X, Y, Tile),
  tile_code(Tile, Code),
  A = [Code|B],
  XX is X + 1,
  view_codes(State, X0, X1, Y0, Y1, XX, Y, B-C).

%% at(+State, +X, +Y, -C)
%
% Query if anything is at coordinate X, Y
at(state(_, player(PX, PY), _, _), PX, PY, player).
at(state(_, _, _, Entities), X, Y, C) :-
  at_entity(Entities, X, Y, C).
at(state(_, _, Map, _), X, Y, C) :-
  at_map(Map, X, Y, C).

%% player_x(+State, -X)
%
% Current x coordinate of player
player_x(state(_, player(X, _), _, _), X).

%% player_y(+State, -Y)
%
% Current y coordinate of player
player_y(state(_, player(_, Y), _, _), Y).

%% set_last_command(+State, +Command, -NewState)
%
% Update last command
set_last_command(state(_, P, M, E), C, state(C, P, M, E)).

%% get_last_command(+State, -Command)
%
% Retrieve last command
get_last_command(state(C, _, _, _), C).
