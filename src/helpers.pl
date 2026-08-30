%% helpers.pl
%
% Useful predicates to interact with game state.

:- module(helpers, [
  at/4,
  can_move_t/4,
  can_pick_up_t/4,
  pick_up/4,
  standing_on_t/3,
  topmost_at/4
]).
:- use_module(library(reif)).
:- use_module(state).
:- use_module(map).
:- use_module(tiles).
:- use_module(player).
:- use_module(entities).
:- use_module(items).
:- use_module(utils).

%% at(State, X, Y, C)
%
% Query if anything is at coordinate X, Y
at(State, PX, PY, player) :-
  state_player_xy(State, PX, PY).
at(State, X, Y, C) :-
  state_level_data(entities, State, Entities),
  entities_at(Entities, X, Y, C).
at(State, X, Y, C) :-
  state_level_data(items, State, Items),
  items_at(Items, X, Y, C).
at(State, X, Y, C) :-
  state_level_data(map, State, Map),
  map_at(Map, X, Y, C).

%% topmost_at(State, X, Y, C)
%
% Query the topmost entity at coordinate X, Y
topmost_at(State, X, Y, C) :-
  once(at(State, X, Y, C)).

%% can_move(+State, ?X, ?Y)
%
% Check if the player can move to coordinates X, Y.
can_move(State, X, Y) :-
  state_player_xy(State, PX, PY),
  adjacent(PX, PY, X, Y, 1),
  topmost_at(State, X, Y, C),
  \+ blocks(C).

%% can_move_t(+State, +X, +Y, -T)
%
% Reified can_move/3
can_move_t(State, X, Y, T) :-
  (can_move(State, X, Y) -> T = true; T = false).

%% can_pick_up_t(State, X, Y, T)
%
% Check if the player can pick up an item at coordinates X, Y.
can_pick_up_t(State, X, Y, T) :-
  (state_level_xy(items, State, X, Y, _) -> T = true; T = false).

%% inventory_full_t(+State, -T)
%
% Inventory can only store 10 items.
% TODO: this is a silly limitation based on single key input
inventory_full_t(State, T) :-
  state_player_data(inventory, State, Inventory),
  length(Inventory, L),
  (L >= 10 -> T = true; T = false).

%% pick_up(+X, +Y, +State, -NewState)
%
% Try to pick up item at X, Y.
pick_up(X, Y, State, NewState) :-
  if_(
    inventory_full_t(State),
    set_state_message("Inventory full!", State, NewState),
    do_pick_up(X, Y, State, NewState)
  ).

%% do_pick_up(+X, +Y, +State, -NewState)
%
% Pick up item at X, Y.
do_pick_up(X, Y, State, NewState) :-
  remove_state_level_xy(items, X, Y, Item, State, S0),
  state_player_data(inventory, State, Inventory),
  set_state_player_fields([inventory([Item|Inventory])], S0, S1),
  functor(Item, I, _),
  format(string(M), "Picked up ~s!", I),
  set_state_message(M, S1, NewState).

%% standing_on(State, Tile)
%
% Check what the player is standing on
standing_on(State, Tile) :-
  state_level_data(map, State, Map),
  state_player_xy(State, X, Y),
  map_at(Map, X, Y, Tile).

%% standing_on_t(State, Tile, T)
%
% Reified standing_on/2
standing_on_t(State, Tile, T) :-
  (standing_on(State, Tile) -> T = true; T = false).
