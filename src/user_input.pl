%% user_input.pl
%
% Update game state based on user input.

:- module(user_input, [handle_input/3]).
:- use_module(state).
:- use_module(commands).
:- use_module(helpers).

%% handle_input(Key, State, NewState)
%
% Update game state based on user commands.
handle_input(Key, State, NewState) :-
  dispatch(Key, Goal),
  call(Goal, Key, State, S),
  set_state_fields([command(Key)], S, NewState).

%% not_recognised(State, Key, String)
%
% Status message for unknown input Key.
not_recognised(Key, State, NewState) :-
  arg(1, Key, K),
  set_state_message("Command ~s not recognised.", K, State, NewState).

%% previous_direction(Key, State, NewState)
%
% Get previous key to evaluate direction command.
previous_direction(Key, State, NewState) :-
  state_data(command, State, Prev),
  dir(Prev, Key, State, NewState).

%% dir(Prev, Key, State, NewState)
%
% Respond to direction key.
dir(d(f), Key, State, NewState) :-
  fmove(Key, State, NewState).
dir(d(t), Key, State, NewState) :-
  throw_item(Key, State, NewState).
dir(d(z), Key, State, NewState) :-
  zap(Key, State, NewState).
dir(o(_), Key, State, NewState) :-
  move(Key, State, NewState).
dir(a(_), Key, State, NewState) :-
  move(Key, State, NewState).
dir(i(_), Key, State, NewState) :-
  move(Key, State, NewState).
dir(u(_), Key, State, NewState) :-
  move(Key, State, NewState).

%% previous_numeric(Key, State, NewState)
%
% Get previous key to evaluate numeric command.
previous_numeric(Key, State, NewState) :-
  state_data(command, State, Prev),
  num(Prev, Key, State, NewState).

%% num(Prev, Key, State, NewState)
%
% Respond to a numeric key.
num(n(w), Key, State, NewState) :-
  wield(Key, State, NewState).
num(n('W'), Key, State, NewState) :-
  wear(Key, State, NewState).
num(n(d), Key, State, NewState) :-
  drop_item(Key, State, NewState).
num(n(q), Key, State, NewState) :-
  quaff(Key, State, NewState).
num(n(e), Key, State, NewState) :-
  eat(Key, State, NewState).
num(a(_), Key, State, NewState) :-
  not_recognised(Key, State, NewState).
num(i(_), Key, State, NewState) :-
  not_recognised(Key, State, NewState).
num(o(_), Key, State, NewState) :-
  not_recognised(Key, State, NewState).
num(u(_), Key, State, NewState) :-
  not_recognised(Key, State, NewState).

%% prompt_direction(Key, State, NewState)
%
% Prompt for direction.
prompt_direction(Key, State, NewState) :-
  arg(1, Key, K),
  set_state_message("~s: input a direction.", K, State, NewState).

%% prompt_numeric(Key, State, NewState)
%
% Prompt for a number.
prompt_numeric(Key, State, NewState) :-
  arg(1, Key, K),
  set_state_message("~s: input a number (0 - 9).", K, State, NewState).

%% cancel(Key, State, NewState)
%
% Cancel multi-key sequence.
% NB: unexpected keys will also interrupt the sequence
% so this is a bit redundant.
cancel(_, State, NewState) :-
  set_state_recap_reset(State, S),
  set_state_message("Command cancelled.", S, NewState).

%% nowt(Key, State, NewState)
%
% Do nothing!
nowt(_, State, State).

%% dispatch(Key, Goal)
%
% Map user Key input to the desired Goal.
dispatch(a(_), previous_direction).
dispatch(i(_), previous_numeric).
dispatch(n(_), prompt_numeric).
dispatch(d(_), prompt_direction).
dispatch(o(escape), cancel).
dispatch(o('?'), help).
dispatch(o(m), messages).
dispatch(o('i'), inventory).
dispatch(o('>'), down).
dispatch(o('<'), up).
dispatch(o('.'), rest).
dispatch(o(' '), more).
dispatch(o(shift), nowt).
dispatch(o(ctrl), nowt).
dispatch(o(alt), nowt).
dispatch(u(_), not_recognised).
