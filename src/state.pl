%% state.pl
%
%TODO
:- module(state, [
  initial_state/1,
  view_message/2,
  view_map/2,
  view_status/2,
  set_last_command/3,
  get_last_command/2,
  set_player/3,
  get_player/2,
  set_xy/4,
  get_xy/3,
  set_message/3,
  can_move/3
]).
:- use_module(library(clpfd)).
:- use_module(levels).
:- use_module(entities).
:- use_module(player).

%% initial_state(-State)
%
% Generate the initial game state
initial_state(state(null, Message, Player, Map, Entities)) :-
  level(1, Map),
  spawn_player(Map, Player),
  spawn_entities(Map, Entities),
  Message = "Welcome to RL (name tbd)!".

%% view_message(+State, -String)
%
% Query latest message
view_message(state(_, M, _, _, _), S) :-
  format(string(S), "~s\n\n", M).

%% view_status(+State, -String)
%
% Query latest player status
view_status(State, S) :-
  get_player(State, Player),
  get_info(Player, Info),
  format(string(S), "\n\n~s\n", Info).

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
  ;  top_at(State, X, Y, Tile), % within row
     tile_code(Tile, Code),
     A = [Code|B],
     XX is X + 1,
     view_codes(State, X0, X1, Y0, Y1, XX, Y, B-C)
  ).

%% at(+State, +X, +Y, -C)
%
% Query if anything is at coordinate X, Y
at(State, PX, PY, player) :-
  get_xy(State, PX, PY).
at(State, X, Y, C) :-
  get_entities(State, Entities),
  entity_at(Entities, X, Y, C).
at(State, X, Y, C) :-
  get_map(State, Map),
  terrain_at(Map, X, Y, C).

%% top_at(+State, +X, +Y, -C)
%
% Query the top-most element at coordinate X, Y
top_at(State, X, Y, C) :-
  once(at(State, X, Y, C)).

%% can_move(+State, +X, +Y)
%
% Check if the player can move to coordinates X, Y.
can_move(State, X, Y) :-
  get_xy(State, X0, Y0),
  adjacent(X0, Y0, X, Y, 1),
  \+ (
    at(State, X, Y, C),
    blocks(C)
  ).

%% adjacent(X0, Y0, X, Y, D)
%
% Determine if a player is adjacent to a coordinate.
adjacent(X0, Y0, X, Y, D) :-
  X #=< X0 + D,
  X #>= X0 - D,
  Y #=< Y0 + D,
  Y #>= Y0 - D.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Note: if the structure of the compound term used          %
% to track game state is changed, the following predicate   %
% accessors and setters will need to be updated!            %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% set_last_command(+State, +Command, -NewState)
%
% Update last command
set_last_command(state(_, S, P, M, E), C, state(C, S, P, M, E)).

%% get_last_command(+State, -Command)
%
% Retrieve last command
get_last_command(state(C, _, _, _, _), C).

%% set_player(+State, +Player, -NewState)
%
% Update player
set_player(state(C, S, _, M, E), P, state(C, S, P, M, E)).

%% get_player(+State, -Player)
%
% Current player state
get_player(state(_, _, P, _, _), P).

%% set_xy(+State, +X, +Y, -NewState)
%
% Set current player coordinates.
set_xy(State, X, Y, NewState) :-
  get_player(State, Player),
  set_player_xy(Player, X, Y, NewPlayer),
  set_player(State, NewPlayer, NewState).

%% get_xy(+State, -X, -Y)
%
% Get current player coordinates.
get_xy(State, X, Y) :-
  get_player(State, Player),
  get_player_xy(Player, X, Y).

%% set_message(+State, +Message, -NewState)
%
% Set the message.
set_message(state(C, _, P, M, E), S, state(C, S, P, M, E)).

%% get_entities(+State, -Entities)
%
% Get the Entities from State.
get_entities(state(_, _, _, _, E), E).

%% get_map(+State, -Map)
%
% Get the Map from State.
get_map(state(_, _, _, M, _), M).
