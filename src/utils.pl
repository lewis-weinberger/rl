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
  get_entity/4
]).
:- use_module(library(reif)).
:- use_module(library(clpfd)).
:- use_module(state).
:- use_module(levels).
:- use_module(player).
:- use_module(entities).

%% at(State, X, Y, C)
%
% Query if anything is at coordinate X, Y
at(State, PX, PY, player) :-
  get_xy(State, PX, PY).
at(State, X, Y, C) :-
  state_get_entities(State, Entities),
  entities_at(Entities, X, Y, C).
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
  (  get_entity(State, X, Y, Entity),
     item(Entity)
  -> T = true
  ;  T = false
  ).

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
  remove_entity(State, X, Y, Item, S0),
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
