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
:- use_module(utils).

%% move(State, Key, NewState)
%
% Move the player (if possible).
move(State, a(Key), NewState) :-
  get_xy(State, X0, Y0),
  direction(Key, X0, Y0, X, Y),
  if_(
    can_move_t(State, X, Y),
    do_move(State, X, Y, NewState),
    state_set_message(State, "That way is obstructed.", NewState)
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

%% do_move(State, Key, NewState)
%
% Move the player.
do_move(State, X, Y, NewState) :-
  set_xy(State, X, Y, S0),
  if_(
    can_pick_up_t(S0, X, Y),
    pick_up(S0, X, Y, NewState),
    NewState = S0
  ).

%% fmove(State, Key, NewState)
%
% Move in a direction until an obstacle
fmove(State, Key, NewState) :-
  get_xy(State, X0, Y0),
  move(State, Key, S),
  get_xy(S, X1, Y1),
  if_(
    (dif(X0, X1) ; dif(Y0, Y1)),
    fmove(S, Key, NewState),
    NewState = State
  ).

%% zap(State, Key, NewState)
%
% Zap a monster with a wand.
zap(State, _, NewState) :-
  todo(State, d(z), NewState).

%% throw_item(State, Key, NewState)
%
% Throw an object.
throw_item(State, _, NewState) :-
  todo(State, d(t), NewState).

%% wield(State, Key, NewState)
%
% Equip a weapon.
wield(State, _, NewState) :-
  todo(State, n(w), NewState).

%% wear(State, Key, NewState)
%
% Equip armour.
wear(State, _, NewState) :-
  todo(State, n('W'), NewState).

%% drop_item(State, Key, NewState)
%
% Drop an item from the inventory.
drop_item(State, _, NewState) :-
  todo(State, n(d), NewState).

%% quaff(State, Key, NewState)
%
% Drink a potion.
quaff(State, _, NewState) :-
  todo(State, n(q), NewState).

%% eat(State, Key, NewState)
%
% Eat a food item.
eat(State, _, NewState) :-
  todo(State, n(e), NewState).

%% help(State, Key, NewState)
%
% Print a list of available commands
help(State, _, NewState) :-
  help(List),
  recap_corpus(State, List, S),
  more(S, _, NewState).

%% inventory(State, Key, NewState)
%
% Display player's inventory.
inventory(State, Key, NewState) :-
  todo(State, Key, NewState).

%% messages(State, Key, NewState)
%
% Print message log
messages(State, _, NewState) :-
  state_get_messages(State, List),
  recap_corpus(State, List, S),
  more(S, _, NewState).

%% down(State, Key, NewState)
%
% Try to move down a staircase.
down(State, _, NewState) :-
  if_(
    standing_on_t(State, stair_down),
    go_down(State, NewState),
    state_set_message(State, "Can only go down via stairs (>)", NewState)
  ).

%% go_down(State, NewState)
%
% Move down a staircase.
go_down(State, NewState) :-
  state_get_level(State, N),
  M is N + 1,
  state_set_level(State, M, S),
  format(string(X), "Moved down to level ~d", M),
  state_set_message(S, X, NewState).

%% up(State, Key, NewState)
%
% Move up a staircase.
up(State, Key, NewState) :-
  todo(State, Key, NewState).

%% rest(State, Key, NewState)
%
% Rest for a turn.
rest(State, Key, NewState) :-
  todo(State, Key, NewState).

%% more(State, Key, NewState)
%
% Show next page of text.
more(State, _, NewState) :-
  recap_page(State, N, List),
  page(N, Start, Next),
  (  sub_list(List, Start, Next, "", Sub)
  -> append(Sub, ["", "--Press space to continue--"], Page),
     recap_next(State, Page, NewState)
  ;  recap_reset(State, NewState)
  ).

%% page(+N, -Start, -Next)
%
% A "page" has space for 23 lines of text
page(N, Start, 23) :-
  Start is N * 23.

% Placeholder
todo(State, Key, NewState) :-
  arg(1, Key, K),
  format(string(M), "Command ~s not (yet) implemented.", K),
  state_set_message(State, M, NewState).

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
