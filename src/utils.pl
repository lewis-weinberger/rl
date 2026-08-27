%% utils.pl
%
% Useful predicates to interact with game state
:- module(utils, [
  at/4,
  topmost_at/4,
  can_move_t/4,
  adjacent/5,
  can_pick_up_t/4,
  pick_up/4,
  set_xy/4,
  get_xy/3,
  set_inventory/4,
  get_inventory/3,
  set_entity/5,
  remove_entity/5,
  get_entity/4,
  set_item/5,
  remove_item/5,
  get_item/4,
  recap_t/2,
  recap_page/3,
  recap_next/3,
  recap_reset/2,
  recap_corpus/3,
  sub_list/5,
  replace_nth1/4,
  standing_on_t/3
]).
:- use_module(library(reif)).
:- use_module(library(clpfd)).
:- use_module(state).
:- use_module(map).
:- use_module(tiles).
:- use_module(player).
:- use_module(entities).
:- use_module(items).

%% at(State, X, Y, C)
%
% Query if anything is at coordinate X, Y
at(State, PX, PY, player) :-
  get_xy(State, PX, PY).
at(State, X, Y, C) :-
  state_get_entities(State, Entities),
  entities_at(Entities, X, Y, C).
at(State, X, Y, C) :-
  state_get_items(State, Items),
  items_at(Items, X, Y, C).
at(State, X, Y, C) :-
  state_get_map(State, Map),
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
  get_xy(State, PX, PY),
  adjacent(PX, PY, X, Y, 1),
  topmost_at(State, X, Y, C),
  \+ blocks(C).

%% can_move_t(+State, +X, +Y, -T)
%
% Reified can_move/3
can_move_t(State, X, Y, T) :-
  (can_move(State, X, Y) -> T = true; T = false).

%% adjacent(X0, Y0, X, Y, D)
%
% Determine if coordinates are adjacent within a distance D.
adjacent(X0, Y0, X, Y, D) :-
  X #=< X0 + D,
  X #>= X0 - D,
  Y #=< Y0 + D,
  Y #>= Y0 - D,
  label([X, Y]).

%% can_pick_up_t(State, X, Y, T)
%
% Check if the player can pick up an item at coordinates X, Y.
can_pick_up_t(State, X, Y, T) :-
  (get_item(State, X, Y, _) -> T = true; T = false).

%% inventory_full_t(+State, -T)
%
% Inventory can only store 10 items.
% TODO: this is a silly limitation based on single key input
inventory_full_t(State, T) :-
  get_inventory(State, _, Inventory),
  (length(Inventory, 10) -> T = true; T = false).

%% pick_up(+State, +X, +Y, -NewState)
%
% Try to pick up item at X, Y.
pick_up(State, X, Y, NewState) :-
  if_(
    inventory_full_t(State),
    state_set_message(State, "Inventory full!", NewState),
    do_pick_up(State, X, Y, NewState)
  ).

%% do_pick_up(+State, +X, +Y, -NewState)
%
% Pick up item at X, Y.
do_pick_up(State, X, Y, NewState) :-
  remove_item(State, X, Y, Item, S0),
  get_inventory(S0, Gold, Inventory),
  set_inventory(S0, Gold, [Item|Inventory], S1),
  functor(Item, I, _),
  format(string(M), "Picked up ~s!", I),
  state_set_message(S1, M, NewState).

%% set_xy(+State, +X, +Y, -NewState)
%
% Set current player coordinates.
set_xy(State, X, Y, NewState) :-
  state_get_player(State, Player),
  player_set_xy(Player, X, Y, NewPlayer),
  state_set_player(State, NewPlayer, NewState).

%% get_xy(+State, -X, -Y)
%
% Get current player coordinates.
get_xy(State, X, Y) :-
  state_get_player(State, Player),
  player_get_xy(Player, X, Y).

%% set_inventory(+State, +Gold, +Inventory, -NewState)
%
% Update player inventory.
set_inventory(State, Gold, Inventory, NewState) :-
  state_get_player(State, Player),
  player_set_inventory(Player, Gold, Inventory, NewPlayer),
  state_set_player(State, NewPlayer, NewState).

%% get_inventory(+State, -Gold, -Inventory)
%
% Get current player inventory.
get_inventory(State, Gold, Inventory) :-
  state_get_player(State, Player),
  player_get_inventory(Player, Gold, Inventory).

%% set_entity(+State, +X, +Y, +Entity, -NewState)
%
% Update the entity at coordinate X, Y
set_entity(State, X, Y, Entity, NewState) :-
  state_get_entities(State, Entities),
  entities_set(Entities, X, Y, Entity, NewEntities),
  state_set_entities(State, NewEntities, NewState).

%% remove_entity(+State, +X, +Y, -Entity, -NewState)
%
% Remove the entity at coordinate X, Y
remove_entity(State, X, Y, Entity, NewState) :-
  state_get_entities(State, Entities),
  entities_remove(Entities, X, Y, Entity, NewEntities),
  state_set_entities(State, NewEntities, NewState).

%% get_entity(+State, +X, +Y, -Entity)
%
% Get entity at coordinate X, Y
get_entity(State, X, Y, Entity) :-
  state_get_entities(State, Entities),
  entities_at(Entities, X, Y, Entity).

%% set_item(+State, +X, +Y, +Item, -NewState)
%
% Update the item at coordinate X, Y
set_item(State, X, Y, Item, NewState) :-
  state_get_items(State, Items),
  items_set(Items, X, Y, Item, NewItems),
  state_set_items(State, NewItems, NewState).

%% remove_item(+State, +X, +Y, -Item, -NewState)
%
% Remove the item at coordinate X, Y
remove_item(State, X, Y, Item, NewState) :-
  state_get_items(State, Items),
  items_remove(Items, X, Y, Item, NewItems),
  state_set_items(State, NewItems, NewState).

%% get_item(+State, +X, +Y, -Item)
%
% Get item at coordinate X, Y
get_item(State, X, Y, Item) :-
  state_get_items(State, Items),
  items_at(Items, X, Y, Item).

%% recap_t(+State, -T)
%
% Query whether the user has requested a recap
recap_t(State, T) :-
  state_get_recap(State, Recap),
  recap_get(T, _, _, _, Recap).

%% recap_page(+State, -N, -Corpus)
%
% Get the previous page and corpus of the recap
recap_page(State, N, Corpus) :-
  state_get_recap(State, Recap),
  recap_get(_, N, _, Corpus, Recap).

%% recap_next(+State, +Page, -NewState)
%
% Update recap with next page
recap_next(State, Page, NewState) :-
  recap_page(State, N, Corpus),
  NN is N + 1,
  recap_get(true, NN, Page, Corpus, Recap),
  state_set_recap(State, Recap, NewState).

%% recap_reset(+State, -NewState)
%
% Reset the recap to a blank state
recap_reset(State, NewState) :-
  recap_get(false, 0, [], [], Recap),
  state_set_recap(State, Recap, NewState).

%% recap_corpus(+State, +Corpus, -NewState)
%
% Add a corpus to recap
recap_corpus(State, Corpus, NewState) :-
  recap_get(true, 0, [], Corpus, Recap),
  state_set_recap(State, Recap, NewState).

%% sub_list(List, Start, Next, Fill, Sub)
%
% Extract Sub list from List at position Start,
% until position Next, filling with Fill if List
% is finished. Fails if start is beyond length of List
sub_list(List, Start, Next, Fill, Sub) :-
  length(List, L),
  L > Start,
  drop_while(Start, List, D), !,
  take_while(Next, Fill, D, Sub).

%% drop_while(N, L, S)
%
% Find sublist S subtracting the first N elements of L
drop_while(0, L, L).
drop_while(_, [], []).
drop_while(N, [_|T], L) :-
  M is N - 1,
  drop_while(M, T, L).

%% take_while(N, F, L, S)
%
% Find sublist S containing the first N elements of L
% or a filler if N is greater than the length of L
take_while(0, _, _, []).
take_while(N, F, [], [F|T]) :-
  N > 0,
  M is N - 1,
  take_while(M, F, [], T).
take_while(N, F, [H|T0], [H|T1]) :-
  N > 0,
  M is N - 1,
  take_while(M, F, T0, T1).

%% replace_nth1(N, List, Item, NewList)
%
% Replace the Nth item in List with new Item (1-indexed)
replace_nth1(N, List, Item, NewList) :-
  nth1(N, List, _, R),
  nth1(N, NewList, Item, R).

%% standing_on(State, Tile)
%
% Check what the player is standing on
standing_on(State, Tile) :-
  state_get_map(State, Map),
  get_xy(State, X, Y),
  map_at(Map, X, Y, Tile).

%% standing_on_t(State, Tile, T)
%
% Reified standing_on/2
standing_on_t(State, Tile, T) :-
  (standing_on(State, Tile) -> T = true; T = false).
