%% user_input.pl
%
%TODO
:- module(user_input, [handle_input/3]).
:- use_module(state).
:- use_module(player).

%% handle_input(+Key, +State, -NewState)
%
% Update game state based on user commands.
handle_input(Key, State, NewState) :-
  (  dispatch(Key, Goal)
  -> call(Goal, State, Key, S)
  ;  format(string(M), "Command ~s not recognised.", Key),
     set_message(State, M, S)
  ),
  set_last_command(S, Key, NewState).

%% previous(+State, +Key, -NewState)
%
% Get previous key to evaluate direction command.
previous(State, Key, NewState) :-
  get_last_command(State, Prev),
  dir(Prev, State, Key, NewState).

%% dir(+Prev, +State, +Key, -NewState)
%
% Respond to direction key.
dir(Prev, State, Key, NewState) :-
  (  Prev == "f"
  -> fmove(State, Key, NewState)
  ;  Prev == "t"
  -> throw(State, Key, NewState)
  ;  Prev == "z"
  -> zap(State, Key, NewState)
  ;  move(State, Key, NewState)
  ).

%% fmove(+State, +Key, -NewState)
%
% Move in a direction until an obstacle
fmove(State, Key, NewState) :-
  get_xy(State, X0, Y0),
  move(State, Key, S),
  get_xy(S, X1, Y1),
  (  (X0 =\= X1; Y0 =\= Y1)
  -> fmove(S, Key, NewState)
  ;  NewState = State
  ).

%% move(+State, +Key, -NewState)
%
% Move the player (if possible).
move(State, Key, NewState) :-
  get_xy(State, X0, Y0),
  (  direction(Key, X0, Y0, X, Y),
     can_move(State, X, Y)
  -> set_xy(State, X, Y, S),
     set_message(S, "", NewState)
  ;  set_message(State, "That way is obstructed.", NewState)
  ).

%% direction(+Key, +X0, +Y0, -X, -Y)
%
% Find adjacent coordinates in Key direction.
direction("arrowup", X0, Y0, X0, Y) :-
  Y is Y0 - 1.
direction("k", X0, Y0, X0, Y) :-
  Y is Y0 - 1.
direction("arrowdown", X0, Y0, X0, Y) :-
  Y is Y0 + 1.
direction("j", X0, Y0, X0, Y) :-
  Y is Y0 + 1.
direction("arrowright", X0, Y0, X, Y0) :-
  X is X0 + 1.
direction("l", X0, Y0, X, Y0) :-
  X is X0 + 1.
direction("arrowleft", X0, Y0, X, Y0) :-
  X is X0 - 1.
direction("h", X0, Y0, X, Y0) :-
  X is X0 - 1.

%% help(State, Key, NewState)
%
% Print a list of available commands
help(State, Key, NewState) :-
  todo(State, Key, NewState).

%% inventory(State, Key, NewState)
%
% Display player's inventory.
inventory(State, Key, NewState) :-
  todo(State, Key, NewState).

%% wield(State, Key, NewState)
%
% Equip a weapon.
wield(State, Key, NewState) :-
  todo(State, Key, NewState).

%% wear(State, Key, NewState)
%
% Equip armour.
wear(State, Key, NewState) :-
  todo(State, Key, NewState).

%% drop_item(State, Key, NewState)
%
% Drop an item from the inventory.
drop_item(State, Key, NewState) :-
  todo(State, Key, NewState).

%% quaff(State, Key, NewState)
%
% Drink a potion.
quaff(State, Key, NewState) :-
  todo(State, Key, NewState).

%% eat(State, Key, NewState)
%
% Eat a food item.
eat(State, Key, NewState) :-
  todo(State, Key, NewState).

%% zap(State, Key, NewState)
%
% Zap a monster with a wand.
zap(State, _, NewState) :-
  todo(State, "z", NewState).

%% throw(State, Key, NewState)
%
% Throw an object.
throw(State, _, NewState) :-
  todo(State, "t", NewState).

%% down(State, Key, NewState)
%
% Move down a staircase.
down(State, Key, NewState) :-
  todo(State, Key, NewState).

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

%% cancel(State, Key, NewState)
%
% Cancel a command.
cancel(State, Key, NewState) :-
  todo(State, Key, NewState).

%% unequip(State, Key, NewState)
%
% Unequip armour.
unequip(State, Key, NewState) :-
  todo(State, Key, NewState).

%% more(State, Key, NewState)
%
% Show next page of text.
more(State, Key, NewState) :-
  todo(State, Key, NewState).

%% nowt(State, _, State)
%
% Do nothing (used for multi-key commands).
nowt(State, Key, NewState) :-
  format(string(M), "~s: input a direction.", Key),
  set_message(State, M, NewState).

% Placeholder
todo(State, Key, NewState) :-
  format(string(M), "Command ~s not (yet) implemented.", Key),
  set_message(State, M, NewState).

%% dispatch(+Key, -Goal)
%
% Map user Key input to the desired Goal.
dispatch("arrowup", previous).
dispatch("arrowdown", previous).
dispatch("arrowright", previous).
dispatch("arrowleft", previous).
dispatch("h", previous).
dispatch("j", previous).
dispatch("k", previous).
dispatch("l", previous).
dispatch("?", help).
dispatch("i", inventory).
dispatch("w", wield).
dispatch("W", wear).
dispatch("d", drop_item).
dispatch("q", quaff).
dispatch("e", eat).
dispatch("f", nowt).
dispatch("z", nowt).
dispatch("t", nowt).
dispatch(">", down).
dispatch("<", up).
dispatch(".", rest).
dispatch("escape", cancel).
dispatch("T", unequip).
dispatch(" ", more).
