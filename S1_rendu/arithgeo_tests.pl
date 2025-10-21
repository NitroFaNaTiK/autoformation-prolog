% ============================================================
% Tests unitaires pour arithgeo/5
% Convention: arithgeo(Q, R, U0, N, UN)
%   u0 = U0
%   u_{n+1} = Q * u_n + R
% ============================================================

:- use_module(library(clpfd)).
:- use_module(library(plunit)).
:- ['arithgeo.pl'].

:- begin_tests(arithgeo).

% ---- Cas de base & petites valeurs
test(n0,        [nondet]) :- arithgeo(2, 3, 1, 0, 1).      % u0
test(n1,        [nondet]) :- arithgeo(2, 3, 1, 1, 5).      % 2*1+3=5
test(n3,        [nondet]) :- arithgeo(2, 3, 1, 3, 29).     % 1,5,13,29

% ---- Paramètres particuliers
test(q0_const1, [nondet]) :- arithgeo(0, 5, 7, 1, 5).
test(q0_const3, [nondet]) :- arithgeo(0, 5, 7, 3, 5).
test(r0_geo,    [nondet]) :- arithgeo(3, 0, 2, 4, 162).     % 2*3^4
test(q1_arith,  [nondet]) :- arithgeo(1, 4, 10, 6, 34).     % 10 + 6*4
test(u0_zero,   [nondet]) :- arithgeo(5, 9, 0, 2, 54).      % 0 -> 9 -> 54
test(r_neg,     [nondet]) :- arithgeo(2, -3, 10, 2, 31).
test(q_neg,     [nondet]) :- arithgeo(-2, 1, 1, 3, -5).     % 1 -> -1 -> 3 -> -5

% ---- Valeurs plus grandes (sanity)
test(big_geo,   [nondet]) :- arithgeo(2, 0, 1, 10, 1024).
test(big_mix,   [nondet]) :- arithgeo(2, 1, 0, 8, 255).     % 2^8 - 1

% ---- Échecs attendus / propriétés
test(n_negative, [fail])  :- arithgeo(2, 3, 1, -1, _).

% Multi-solutions attendues (set)
% Q=0, R=5, U0=7  => U_N = 7 si N=0 ; 5 si N>0
test(q0_solutions, [set(U == [7,5])]) :-
    member(N, [0,3]),
    arithgeo(0, 5, 7, N, U).

:- end_tests(arithgeo).
