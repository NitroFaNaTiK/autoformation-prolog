:- use_module(library(clpfd)).

arithgeo(_Q, _R, U0, N, UN) :-
    N #= 0,
    UN #= U0, !.

arithgeo(Q, R, U0, N, UN) :-
    N #> 0,
    N1 #= N - 1,
    arithgeo(Q, R, U0, N1, UP),
    UN #= Q * UP + R.

arithgeo(_, _, _, N, _) :-
    N #< 0, !, fail.