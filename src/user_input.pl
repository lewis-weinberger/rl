%% user_input.pl
%
%TODO
:- module(user_input, [handle_input/3]).
:- use_module(game_state).

%% handle_input(+Key, +State, -NewState)
%
%TODO
handle_input(Key, State, NewState) :-
  set_last_command(State, Key, NewState).
