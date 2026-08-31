%% game.pl
%
% The basic game loop

:- module(game, [game_loop/5]).
:- use_module(user_input).
:- use_module(effects).
:- use_module(entities).
:- use_module(view).
:- use_module(state).

%% update_game(Key, State, NewState)
%
% One turn of gameplay involves:
%   - responding to user input
%   - enacting any active effects
%   - updating the activity of game entities
update_game(K) --> handle_input(K), handle_effects, handle_entities.

%% game_loop(+State, +View, +Input)
%
% Main game loop, which:
%   - renders a View of the game
%   - reads in a Key via goal Input
%   - updates the game State
game_loop(_, State, _, _, Exit) :-
  (state_data(command, State, u('Q')) -> call(Exit, State)).
game_loop(Colourise, State, View, Input, Exit) :-
  render(Colourise, State, View),
  call(Input, Key),
  call_dcg(update_game(Key), State, NewState),
  game_loop(Colourise, NewState, View, Input, Exit).
