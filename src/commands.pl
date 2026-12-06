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
wield(i(N), State, NewState) :-
  if_(
    choose_type_t(N, weapon, Item, State, S0),
    wield_item(Item, S0, NewState),
    set_state_message("~d not a valid selection!", N, State, NewState)
  ).

%% wear(Key, State, NewState)
%
% Equip armour.
wear(i(N), State, NewState) :-
  if_(
    choose_type_t(N, armour, Item, State, S0),
    wear_item(Item, S0, NewState),
    set_state_message("~d not a valid selection!", N, State, NewState)
  ).

%% drop_item(Key, State, NewState)
%
% Drop an item from the inventory.
drop_item(i(N), State, NewState) :-
  if_(
    choose_t(N, Item, State, S0),
    do_drop_item(Item, S0, NewState),
    set_state_message("~d not a valid selection!", N, State, NewState)
  ).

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
help(o('?'), State, NewState) :-
  help(List),
  set_state_recap_fields([active(true), corpus(List)], State, S),
  more(_, S, NewState).

%% inventory(Key, State, NewState)
%
% Try to display player's inventory.
inventory(o(i), State, NewState) :-
  state_player_data(inventory, State, I),
  show_inventory(I, State, S),
  more(_, S, NewState).

%% messages(Key, State, NewState)
%
% Print message log
messages(o(m), State, NewState) :-
  state_data(messages, State, List),
  set_state_recap_fields([active(true), corpus(List)], State, S),
  more(_, S, NewState).

%% down(Key, State, NewState)
%
% Try to move down a staircase.
down(o('>'), State, NewState) :-
  if_(
    standing_on_t(State, stair_down),
    go_down(State, NewState),
    set_state_message("Can only go down via stairs (>)", State, NewState)
  ).

%% up(Key, State, NewState)
%
% Move up a staircase.
up(Key, State, NewState) :-
  todo(Key, State, NewState).

%% rest(Key, State, NewState)
%
% Rest for a turn.
rest(o('.'), State, NewState) :-
  set_state_message("", State, NewState).

%% more(Key, State, NewState)
%
% Show next page of text.
more(o(' '), State, NewState) :-
  state_recap_data(n, State, N),
  page(N, Start, Next),
  (  state_recap_data(corpus, State, List),
     sub_list(List, Start, Next, "", Sub)
  -> append(Sub, ["", "--Press space to continue--"], Page),
     set_state_recap_next(Page, State, NewState)
  ;  set_state_recap_reset(State, NewState)
  ).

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
