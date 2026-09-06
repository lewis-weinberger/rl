%% items.pl
%
% Predicates for creating and interacting with items

:- module(items, [
  spawn_items/2,
  items_set/5,
  items_remove/5,
  items_at/4
]).
:- use_module(library(assoc)).

%% spawn_items(+Map, -Items).
%
% Generate Items within Map.
spawn_items(_, Items) :-
  %TODO randomly generate
  list_to_assoc([
    4-2-potion("Recover Health", 25, 0, 0),
    27-3-potion("Recover Magic", 0, 25, 0),
    35-6-potion("Gain Experience", 0, 0, 25),
    36-8-potion("Damage Health", -25, 0, 0),
    %6-12-weapon("Iron Sword", 1, 10),
    4-3-weapon("Iron Sword", 1, 10),
    49-9-armour("Leather Armour", 50)
  ], Items).

%% items_set(+Items, +X, +Y, +Item, -NewItems)
%
% Update item at coordinate X, Y
items_set(Items, X, Y, Item, NewItems) :-
  put_assoc(X-Y, Items, Item, NewItems).

%% items_remove(+Items, +X, +Y, -Item, -NewItems)
%
% Remove item at coordinate X, Y
items_remove(Items, X, Y, Item, NewItems) :-
  once(del_assoc(X-Y, Items, Item, NewItems)).

%% items_at(+Items, ?X, ?Y, ?Item)
%
% Query if there is an item at coordinate X, Y
items_at(Items, X, Y, Item) :-
  gen_assoc(X-Y, Items, Item).
