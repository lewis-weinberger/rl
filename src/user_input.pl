%% user_input.pl
%
%TODO
:- module(user_input, [handle_input/3]).

%% handle_input(+Key, +State, -NewState)
%
%TODO
handle_input(Key, _, NewState) :-
  NewState = [Key].
