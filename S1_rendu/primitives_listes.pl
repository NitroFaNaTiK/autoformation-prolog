:- use_module(library(clpfd)).

% --------------------------
% taille/2 : longueur dune liste
% Relatif (CLPFD) : fonctionne dans les deux sens.
% --------------------------
taille([], 0).
taille([_|R], N) :-
    N #> 0,
    N #= N1 + 1,
    taille(R, N1).

% --------------------------
% membre/2 : appartenance
% --------------------------
membre(X, [X|_]).
membre(X, [_|R]) :- membre(X, R).

% --------------------------
% supprime/3 : retire TOUTES les occurrences dun élément
% supprime(E, L1, L2) : L2 = L1 sans les E
% --------------------------
supprime(_, [], []).
supprime(E, [E|R], R2) :-            % si tête = E, on saute
    supprime(E, R, R2).
supprime(E, [X|R], [X|R2]) :-        % sinon on garde X
    X \= E,
    supprime(E, R, R2).

% --------------------------
% miroir/2 : inversion dune liste (version efficace avec accu)
% --------------------------
miroir(L, R) :- miroir_(L, [], R).
miroir_([], Acc, Acc).
miroir_([X|Xs], Acc, R) :-
    miroir_(Xs, [X|Acc], R).

% (exemple du cours) somme dune liste dentiers, style déclaratif
somme([], 0).
somme([First|Rest], S) :-
    somme(Rest, S1),
    S #= S1 + First.
