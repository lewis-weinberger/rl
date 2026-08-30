%% commands.pl
%
% User commands to update game state.

:- module(commands, [
  move/3,
  fmove/3,
  zap/3,
  throw_item/3, 
  wield/3,
  wear/3,
  drop_item/3,
  quaff/3,
  eat/3,
  help/3,
  messages/3,
  inventory/3,
  down/3,
  up/3,
  rest/3,
  more/3
]).
:- use_module(library(reif)).
:- use_module(state).
:- use_module(helpers).
:- use_module(utils).

%% move(Key, State, NewState)
%
% Move the player (if possible).
move(a(Key), State, NewState) :-
  state_player_xy(State, X0, Y0),
  direction(Key, X0, Y0, X, Y),
  if_(
    can_move_t(State, X, Y),
    do_move(X, Y, State, NewState),
    set_state_message("That way is obstructed.", State, NewState)
  ).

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

%% fmove(Key, State, NewState)
%
% Move in a direction until an obstacle
fmove(Key, State, NewState) :-
  state_player_xy(State, X0, Y0),
  move(Key, State, S),
  state_player_xy(S, X1, Y1),
  if_(
    (dif(X0, X1) ; dif(Y0, Y1)),
    fmove(Key, S, NewState),
    NewState = State
  ).

%% zap(Key, State, NewState)
%
% Zap a monster with a wand.
zap(_, State, NewState) :-
  todo(d(z), State, NewState).

%% throw_item(Key, State, NewState)
%
% Throw an object.
throw_item(_, State, NewState) :-
  todo(d(t), State, NewState).

%% wield(Key, State, NewState)
%
% Equip a weapon.
wield(_, State, NewState) :-
  todo(n(w), State, NewState).

%% wear(Key, State, NewState)
%
% Equip armour.
wear(_, State, NewState) :-
  todo(n('W'), State, NewState).

%% drop_item(Key, State, NewState)
%
% Drop an item from the inventory.
drop_item(_, State, NewState) :-
  todo(n(d), State, NewState).

%% quaff(Key, State, NewState)
%
% Drink a potion.
quaff(_, State, NewState) :-
  todo(n(q), State, NewState).

%% eat(Key, State, NewState)
%
% Eat a food item.
eat(_, State, NewState) :-
  todo(n(e), State, NewState).

%% help(Key, State, NewState)
%
% Print a list of available commands
help(_, State, NewState) :-
  help(List),
  set_state_recap_fields([active(true), corpus(List)], State, S),
  more(_, S, NewState).

%% inventory(Key, State, NewState)
%
% Display player's inventory.
inventory(_, State, NewState) :-
  state_player_data(inventory, State, I),
  length(I, L),
  (  L > 0
  -> phrase(inventory_to_string(0, List), I),
     set_state_recap_fields([active(true), corpus(List)], State, S),
     more(_, S, NewState)
  ;  set_state_message("Inventory empty!", State, NewState)
  ).

%% inventory_to_string(N, Strings)
%
% Map the items in inventory into page of strings for recap
inventory_to_string(N0, [String|T]) -->
  [Item],
  { item_to_string(N0, Item, String, N) },
  inventory_to_string(N, T).
inventory_to_string(_, []) --> [].

%% item_to_string
%
% Create a string representation of item N from inventory
item_to_string(N0, Item, String, N) :-
  Item =.. [Type, Name|_],
  N is N0 + 1,
  format(string(String), "~d) ~s [~a]", [N0, Name, Type]).

%% messages(Key, State, NewState)
%
% Print message log
messages(_, State, NewState) :-
  state_data(messages, State, List),
  set_state_recap_fields([active(true), corpus(List)], State, S),
  more(_, S, NewState).

%% down(Key, State, NewState)
%
% Try to move down a staircase.
down(_, State, NewState) :-
  if_(
    standing_on_t(State, stair_down),
    go_down(State, NewState),
    set_state_message("Can only go down via stairs (>)", State, NewState)
  ).

%% go_down(State, NewState)
%
% Move down a staircase.
go_down(State, NewState) :-
  state_level_data(n, State, N0),
  N is N0 + 1,
  set_state_level_n(N, State, S),
  set_state_message("Moved down to level ~d", N, S, NewState).

%% up(Key, State, NewState)
%
% Move up a staircase.
up(Key, State, NewState) :-
  todo(Key, State, NewState).

%% rest(Key, State, NewState)
%
% Rest for a turn.
rest(Key, State, NewState) :-
  todo(Key, State, NewState).

%% more(Key, State, NewState)
%
% Show next page of text.
more(_, State, NewState) :-
  state_recap_data(n, State, N),
  page(N, Start, Next),
  (  state_recap_data(corpus, State, List),
     sub_list(List, Start, Next, "", Sub)
  -> append(Sub, ["", "--Press space to continue--"], Page),
     set_state_recap_next(Page, State, NewState)
  ;  set_state_recap_reset(State, NewState)
  ).

%% page(+N, -Start, -Next)
%
% A "page" has space for 23 lines of text
page(N, Start, 23) :-
  Start is N * 23.

% Placeholder
todo(Key, State, NewState) :-
  arg(1, Key, K),
  set_state_message("Command ~s not (yet) implemented.", K, State, NewState).

help(Strings) :-
  Strings = [
    " h, ArrowLeft       Move (or attack) west",
    " l, ArrowRight      Move (or attack) east",
    " j, ArrowDown       Move (or attack) south",
    " k, ArrowUp         Move (or attack) north",
    " f [+ direction]    Move",
    " z [+ direction]    Zap",
    " t [+ direction]    Throw item",
    " w [+ number]       Wield item",
    " W [+ number]       Wear item",
    " d [+ number]       Drop item",
    " q [+ number]       Drink item",
    " e [+ number]       Eat item",
    " ?                  View this help screen",
    " m                  View message log",
    " i                  View inventory",
    " >                  Take stairs down to lower level",
    " <                  Take stairs up to upper level",
    " .                  Rest for a turn",
    " Escape             Cancel operation",
    " Space              Scroll to next page of text"
  ].
