%% user_input.pl
%
% Update game state based on user input.
:- module(user_input, [handle_input/3]).
:- use_module(state).
:- use_module(commands).
:- use_module(utils).

%% handle_input(Key, State, NewState)
%
% Update game state based on user commands.
handle_input(Key, State, NewState) :-
  dispatch(Key, Goal),
  call(Goal, State, Key, S),
  state_set_command(S, Key, NewState).

%% not_recognised(State, Key, String)
%
% Status message for unknown input Key.
not_recognised(State, Key, NewState) :-
  arg(1, Key, K),
  format(string(S), "Command ~s not recognised.", K),
  state_set_message(State, S, NewState).

%% previous_direction(State, Key, NewState)
%
% Get previous key to evaluate direction command.
previous_direction(State, Key, NewState) :-
  state_get_command(State, Prev),
  dir(Prev, State, Key, NewState).

%% dir(Prev, State, Key, NewState)
%
% Respond to direction key.
dir(d(f), State, Key, NewState) :-
  fmove(State, Key, NewState).
dir(d(t), State, Key, NewState) :-
  throw_item(State, Key, NewState).
dir(d(z), State, Key, NewState) :-
  zap(State, Key, NewState).
dir(o(_), State, Key, NewState) :-
  move(State, Key, NewState).
dir(a(_), State, Key, NewState) :-
  move(State, Key, NewState).
dir(i(_), State, Key, NewState) :-
  move(State, Key, NewState).
dir(u(_), State, Key, NewState) :-
  move(State, Key, NewState).

%% previous_numeric(State, Key, NewState)
%
% Get previous key to evaluate numeric command.
previous_numeric(State, Key, NewState) :-
  state_get_command(State, Prev),
  num(Prev, State, Key, NewState).

%% num(Prev, State, Key, NewState)
%
% Respond to a numeric key.
num(n(w), State, Key, NewState) :-
  wield(State, Key, NewState).
num(n('W'), State, Key, NewState) :-
  wear(State, Key, NewState).
num(n(d), State, Key, NewState) :-
  drop_item(State, Key, NewState).
num(n(q), State, Key, NewState) :-
  quaff(State, Key, NewState).
num(n(e), State, Key, NewState) :-
  eat(State, Key, NewState).
num(a(_), State, Key, NewState) :-
  not_recognised(State, Key, NewState).
num(i(_), State, Key, NewState) :-
  not_recognised(State, Key, NewState).
num(o(_), State, Key, NewState) :-
  not_recognised(State, Key, NewState).
num(u(_), State, Key, NewState) :-
  not_recognised(State, Key, NewState).

%% prompt_direction(State, Key, NewState)
%
% Prompt for direction.
prompt_direction(State, Key, NewState) :-
  arg(1, Key, K),
  format(string(M), "~s: input a direction.", K),
  state_set_message(State, M, NewState).

%% prompt_numeric(State, Key, NewState)
%
% Prompt for a number.
prompt_numeric(State, Key, NewState) :-
  arg(1, Key, K),
  format(string(M), "~s: input a number (0 - 9).", K),
  state_set_message(State, M, NewState).

%% cancel(State, Key, NewState)
%
% Cancel multi-key sequence.
% NB: unexpected keys will also interrupt the sequence
% so this is a bit redundant.
cancel(State, _, NewState) :-
  recap_reset(State, S),
  state_set_message(S, "Command cancelled.", NewState).

%% nowt(State, Key, NewState)
%
% Do nothing!
nowt(State, _, State).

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
