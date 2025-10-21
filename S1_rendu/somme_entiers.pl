:- use_module(library(clpfd)).

entiers(0, 0).
entiers(N, S) :-
    N #> 0,
    N1 #= N - 1,
    entiers(N1, S1),
    S #= S1 + N.