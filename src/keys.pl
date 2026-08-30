%% keys.pl
%
% Translate user input strings into keys

:- module(keys, [string_to_key/2]).

%% string_to_key(+String, -Key)
%
% Map String to a Key
string_to_key(String, Key) :-
  once(key(String, Key)).

%% key(String, Key)
%
% Map user inputs to keys.
% The following wrappers are used:
%     a(_): a direction key
%     i(_): a number key
%     d(_): a key preceding a direction
%     n(_): a key preceding a number
%     o(_): any other (recognised) input
%     u(_): undefined input
key("ArrowUp", a(up)).
key("ArrowDown", a(down)). 
key("ArrowRight", a(right)).
key("ArrowLeft", a(left)).
key("h", a(left)).
key("j", a(down)).
key("k", a(up)). 
key("l", a(right)). 
key("0", i('0')). 
key("1", i('1')). 
key("2", i('2')).
key("3", i('3')).
key("4", i('4')).
key("5", i('5')).
key("6", i('6')).
key("7", i('7')).
key("8", i('8')).
key("9", i('9')).
key("f", d(f)).
key("z", d(z)).
key("t", d(t)).
key("w", n(w)).
key("W", n('W')).
key("d", n(d)).
key("q", n(q)).
key("e", n(e)).
key("Escape", o(escape)).
key("Shift", o(shift)).
key("Control", o(ctrl)).
key("Alt", o(alt)).
key("?", o('?')).
key("m", o(m)).
key("i", o(i)). 
key(">", o('>')).
key("<", o('<')).
key(".", o('.')).
key(" ", o(' ')). 
key(S, u(A)) :-
  atom_string(A, S).
