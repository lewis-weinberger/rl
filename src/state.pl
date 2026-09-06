%% state.pl
%
% Predicates to create and query the game state.

:- module(state, [
  initial_state/1,

  % automatically defined by state record
  set_state_fields/3,
  state_data/3,

  % derived from state record relating to message
  set_state_message/3,
  set_state_message/4,
  state_message/2,

  % derived from state record relating to level
  set_state_level_fields/3,
  state_level_data/3,
  set_state_level_xy/6,
  remove_state_level_xy/6,
  state_level_xy/5,
  set_state_level_n/3,

  % derived from state record relating to player
  set_state_player_fields/3,
  state_player_data/3,
  state_player_xy/3,
  set_state_pc_fields/3,
  state_pc_data/3,

  % automatically defined by recap record
  set_recap_fields/3,
  recap_data/3,

  % derived from state record relating to recap
  set_state_recap_fields/3,
  state_recap_data/3,
  set_state_recap_next/3,
  set_state_recap_reset/2
]).
:- use_module(library(record)).
:- use_module(library(lists)).
:- use_module(level).
:- use_module(player).
:- use_module(utils).

% Define the game state as a record to automatically
% create getters and setters
:- record state(
  command:compound,       % last command entered
  messages:list(string),  % log of messages
  player:compound,        % player's current state
  level:compound,         % current level
  levels=list(compound),  % list of all generated levels
  effects=list(compound), % list of active effects
  recap=compound          % recap for displaying pages of text
).

% A recap can be used to display pages of text
:- record recap(
  active:boolean=false,   % whether the recap is in use
  n:nonneg=0,             % page number to be displayed
  page:list(string)=[],   % page of text to display
  corpus:list(string)=[]  % all pages of text
).

%% initial_state(-State)
%
% Generate the initial game state
initial_state(State) :-
  spawn_player(P),
  generate_levels(LS),
  nth1(1, LS, L),
  default_recap(R),
  make_state(
    [
      command(u(null)),
      messages(["Welcome to RL (name tbd)!"]),
      player(P),
      level(L),
      levels(LS),
      effects([]),
      recap(R)
    ],
    State
  ).

%% set_state_message(+M, +State, -NewState)
%
% Update log with new message
set_state_message(H, State, NewState) :-
  state_data(messages, State, T0),
  delete(T0, "", T),
  set_state_fields([messages([H|T])], State, NewState).

%% set_state_message(+Format, +Arguments, +State, -NewState)
%
% Update log with new message
set_state_message(Format, Arguments, State, NewState) :-
  state_data(messages, State, T0),
  delete(T0, "", T),
  format(string(H), Format, Arguments),
  set_state_fields([messages([H|T])], State, NewState).

%% state_message(+State, -M)
%
% Query the latest message from the log
state_message(State, H) :-
  state_data(messages, State, [H|_]).

%% set_state_level_field(+Fields, +State, -NewState)
%
%  Update the fields of the current level
set_state_level_fields(Fields, State, NewState) :-
  state_data(level, State, Level),
  set_level_fields(Fields, Level, NewLevel),
  set_state_fields([level(NewLevel)], State, NewState).

%% state_level_data(+Field, +State, -Value)
%
% Query a field of the current level
state_level_data(Field, State, Value) :-
  state_data(level, State, Level),
  level_data(Field, Level, Value).

%% set_state_level_xy(+Field, +X, +Y, +NewValue, +State, -NewState)
%
% Update part of a level at coordinate X, Y
set_state_level_xy(Field, X, Y, NewValue, State, NewState) :-
  state_data(level, State, Level),
  level_put(Field, X, Y, Level, NewValue, NewLevel),
  set_state_fields([level(NewLevel)], State, NewState).

%% state_level_xy(+Field, +State, +X, +Y, -Value)
%
% Query part of a level at coordinate X, Y
state_level_xy(Field, State, X, Y, Value) :-
  state_data(level, State, Level),
  level_get(Field, X, Y, Level, Value).

%% remove_state_level_xy(+Field, +X, +Y, +Value, +State, -NewState)
%
% Remove part of a level at coordinate X, Y
remove_state_level_xy(Field, X, Y, Value, State, NewState) :-
  state_data(level, State, Level),
  level_remove(Field, X, Y, Level, Value, NewLevel),
  set_state_fields([level(NewLevel)], State, NewState).

%% set_state_level_n(+N, +State, -NewState)
%
% Move to another level
set_state_level_n(N, State, NewState) :-
  state_data(level, State, Level),
  state_data(levels, State, Levels),
  level_data(n, Level, N0),
  replace_nth1(N0, Levels, Level, NewLevels),
  nth1(N, NewLevels, NewLevel),
  set_state_fields([level(NewLevel), levels(NewLevels)], State, NewState).

%% set_state_player_fields(+Fields, +State, -NewState)
%
% Update the fields of the player
set_state_player_fields(Fields, State, NewState) :-
  state_data(player, State, Player),
  set_player_fields(Fields, Player, NewPlayer),
  set_state_fields([player(NewPlayer)], State, NewState).

%% state_player_data(+Field, +State, -Value)
%
% Query a field of the player
state_player_data(Field, State, Value) :-
  state_data(player, State, Player),
  player_data(Field, Player, Value).

%% state_player_xy(+State, -X, -Y)
%
% Query the player's current coordinates X, Y
state_player_xy(State, X, Y) :-
  state_player_data(x, State, X),
  state_player_data(y, State, Y).

%% set_state_pc_fields(+Fields, +State, -NewState)
%
% Set player's character fields
set_state_pc_fields(Fields, State, NewState) :-
  state_data(player, State, Player),
  set_player_character_fields(Fields, Player, NewPlayer),
  set_state_fields([player(NewPlayer)], State, NewState).

%% state_pc_data(+Field, +State, -Value)
%
% Query the player's character Field
state_pc_data(Field, State, Value) :-
  state_data(player, State, Player),
  player_character_data(Field, Player, Value).

%% set_state_recap_fields(+Fields, +State, -NewState)
%
% Update fields of the recap
set_state_recap_fields(Fields, State, NewState) :-
  state_data(recap, State, Recap),
  set_recap_fields(Fields, Recap, NewRecap),
  set_state_fields([recap(NewRecap)], State, NewState).

%% state_recap_data(+Field, +State, -Value)
%
% Query a field of the recap
state_recap_data(Field, State, Value) :-
  state_data(recap, State, Recap),
  recap_data(Field, Recap, Value).

%% set_state_recap_next(+Page, +State, -NewState)
%
% Update recap with next page
set_state_recap_next(Page, State, NewState) :-
  state_recap_data(n, State, N0),
  N is N0 + 1,
  set_state_recap_fields([n(N), page(Page)], State, NewState).

%% set_state_recap_reset(+State, -NewState)
%
% Reset the recap to a blank (inactive) state
set_state_recap_reset(State, NewState) :-
  default_recap(R),
  set_state_fields([recap(R)], State, NewState).

:- multifile user:portray/1.

% simplify how the state is printed
user:portray(state(C, [H|_], P, L, _, _, _)) :-
  level_data(n, L, N),
  format(
    "state(~n  ~w,~n  ~w,~n  ~w,~n  Lv ~d,~n  ...,~n  ...,~n  ...~n)",
    [C, H, P, N]
  ).
