%% utils.pl
%
% Useful predicates

:- module(utils, [
  adjacent/5,
  replace_nth1/4,
  sub_list/5
]).
:- use_module(library(clpfd)).

%% adjacent(X0, Y0, X, Y, D)
%
% Determine if coordinates are adjacent within a distance D.
adjacent(X0, Y0, X, Y, D) :-
  X #=< X0 + D,
  X #>= X0 - D,
  Y #=< Y0 + D,
  Y #>= Y0 - D,
  label([X, Y]).

%% sub_list(List, Start, Next, Fill, Sub)
%
% Extract Sub list from List at position Start,
% until position Next, filling with Fill if List
% is finished. Fails if start is beyond length of List
sub_list(List, Start, Next, Fill, Sub) :-
  length(List, L),
  L > Start,
  drop_while(Start, List, D), !,
  take_while(Next, Fill, D, Sub).

%% drop_while(N, L, S)
%
% Find sublist S subtracting the first N elements of L
drop_while(0, L, L).
drop_while(_, [], []).
drop_while(N, [_|T], L) :-
  M is N - 1,
  drop_while(M, T, L).

%% take_while(N, F, L, S)
%
% Find sublist S containing the first N elements of L
% or a filler if N is greater than the length of L
take_while(0, _, _, []).
take_while(N, F, [], [F|T]) :-
  N > 0,
  M is N - 1,
  take_while(M, F, [], T).
take_while(N, F, [H|T0], [H|T1]) :-
  N > 0,
  M is N - 1,
  take_while(M, F, T0, T1).

%% replace_nth1(N, List, Item, NewList)
%
% Replace the Nth item in List with new Item (1-indexed)
replace_nth1(N, List, Item, NewList) :-
  nth1(N, List, _, R),
  nth1(N, NewList, Item, R).
