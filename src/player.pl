%% player.pl
%
%TODO
:- module(player, [spawn_player/2]).
:- use_module(levels).

%% spawn_player(+Map, -Player)
%
% Spawn the player somewhere within the map. 
spawn_player(_, Player) :-
  %TODO randomly spawn
  Player = player(2, 2).
