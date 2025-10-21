:- use_module(library(clpfd)).

pgcd(A, 0, D) :- 
    D #= A, !.

pgcd(A, B, D) :-
    B #> 0,
    R #= A mod B,
    pgcd(B, R, D).
