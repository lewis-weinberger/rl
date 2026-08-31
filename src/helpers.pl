%% helpers.pl
%
% Useful predicates to interact with game state.

:- module(helpers, [
  at/4,
  can_move_t/4,
  can_pick_up_t/4,
  choose_t/5,
  direction/5,
  do_drop_item/3,
  do_move/4,
  go_down/2,
  page/3,
  pick_up/4,
  show_inventory/3,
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

%% direction(Key, X0, Y0, X, Y)
%
% Find adjacent coordinates in Key direction.
direction(up, X0, Y0, X0, Y) :-
  Y is Y0 - 1.
direction(down, X0, Y0, X0, Y) :-
  Y is Y0 + 1.
direction(right, X0, Y0, X, Y0) :-
  X is X0 + 1.
direction(left, X0, Y0, X, Y0) :-
  X is X0 - 1.

%% do_move(X, Y, State, NewState)
%
% Move the player.
do_move(X, Y, State, NewState) :-
  set_state_player_fields([x(X), y(Y)], State, S0),
  if_(
    can_pick_up_t(S0, X, Y),
    pick_up(X, Y, S0, NewState),
    set_state_message("", S0, NewState)
  ).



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

%% show_inventory(+Inventory, +State, -NewState)
%
% Display player's inventory.
show_inventory(Inventory, State, NewState) :-
  once(phrase(inventory_to_string(List, 0), Inventory)),
  set_state_recap_fields([active(true), corpus(List)], State, NewState).

%% inventory_to_string(N, Strings)
%
% Map the items in inventory into page of strings for recap
inventory_to_string([], _) --> [].
inventory_to_string([String|T], N0) -->
  [Item],
  { item_to_string(N0, Item, String, N) },
  inventory_to_string(T, N).

%% item_to_string
%
% Create a string representation of item N from inventory
item_to_string(N0, Item, String, N) :-
  Item =.. [Type, Name|_],
  N is N0 + 1,
  format(string(String), "~d) ~s [~a]", [N0, Name, Type]).

%% go_down(State, NewState)
%
% Move down a staircase.
go_down(State, NewState) :-
  state_level_data(n, State, N0),
  N is N0 + 1,
  set_state_level_n(N, State, S),
  set_state_message("Moved down to level ~d", N, S, NewState).

%% page(+N, -Start, -Next)
%
% A "page" has space for 23 lines of text
page(N, Start, 23) :-
  Start is N * 23.

%% choose_t(+N, -Item, +State, -NewState, T)
%
% Choose an item from the player's inventory
% (removing it in the process)
choose_t(N, Item, State, NewState, T) :-
  state_player_data(inventory, State, Inventory),
  length(Inventory, L),
  (  N < L
  -> nth0(N, Inventory, Item, NewInventory),
     set_state_player_fields([inventory(NewInventory)], State, NewState),
     T = true
  ;  T = false
  ).

%% do_drop_item(Item, State, NewState)
%
% Drop the item at the player's current coordinates
do_drop_item(Item, State, NewState) :-
  Item =.. [Type, Name|_],
  set_state_message(
    "Dropped '~s' (~a) from inventory.",
    [Name, Type],
    State,
    S
  ),
  state_player_xy(S, X, Y),
  set_state_level_xy(items, X, Y, Item, S, NewState).
