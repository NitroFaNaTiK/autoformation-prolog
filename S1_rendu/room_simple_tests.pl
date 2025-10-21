:- ['room_simple.pl'].
:- use_module(library(clpfd)).

:- begin_tests(room_suite).

% 1) Refuser si cellule invalide (ni trou ni couple)
test(refuse_bad_cell, [fail]) :-
    Rows = [[(0-1), foo, (2-3)],
            [100,   (1-2), -1],
            [(3-4),  -1,   (4-5)]],
    once(room_square(Rows)).

% 2) Refuser si la matrice n'est pas carrée
test(bad_size, [fail]) :-
    Rows = [[(0-1),(2-3)],
            [(0-2),(1-3)],
            [(0-3),(1-2)]],
    once(room_square(Rows)).

% 3) Accepter l'exemple fourni
test(accept_example) :-
    make_example(Mat),
    once(room_square(Mat)).

% 4) Compléter si une colonne entière manque (colonne 2)
%    (marqué nondet pour éviter le warning de choicepoint)
test(complete_missing_col, [nondet]) :-
    make_example(Mat),
    maplist(blank_col(2), Mat, WithHole),
    room_square(WithHole).

% 5) Compléter si une ligne entière manque (ligne 3)
test(complete_missing_row) :-
    make_example(Mat),
    length(Mat, N),
    length(Blank, N), maplist(=( -1 ), Blank),
    replace_nth(3, Mat, Blank, WithHole),
    once(room_square(WithHole)).

% 6) Très incomplet mais faisable rapidement : on garde 3 couples par ligne
test(complete_very_incomplete, [nondet]) :-
    make_example(Mat),
    maplist(keep_first_k_couples(3), Mat, Sparse),
    room_square(Sparse).

:- end_tests(room_suite).

% ---------- Helpers ----------
blank_col(N, Row, Out) :- blank_col_(Row, N, 1, Out).
blank_col_([], _, _, []).
blank_col_([_|T], N, I, [-1|R]) :- I =:= N, I1 is I+1, blank_col_(T, N, I1, R).
blank_col_([X|T], N, I, [X|R])  :- I =\= N, I1 is I+1, blank_col_(T, N, I1, R).

replace_nth(1, [_|Rs], New, [New|Rs]) :- !.
replace_nth(N, [R|Rs], New, [R|Out])  :- N1 is N-1, replace_nth(N1, Rs, New, Out).

% Garde les K premiers couples (A-B) d'une ligne, met le reste à -1.
keep_first_k_couples(K, RowIn, RowOut) :-
    keep_first_k_couples_(K, RowIn, 0, RowOut).

keep_first_k_couples_(_, [], _, []).
keep_first_k_couples_(K, [Cell|T], Kept, [Cell|R]) :-
    Kept < K,
    nonvar(Cell),
    Cell = (_-_), !,
    Kept1 is Kept + 1,
    keep_first_k_couples_(K, T, Kept1, R).
keep_first_k_couples_(K, [Cell|T], Kept, [-1|R]) :-
    ( var(Cell)
    ; Cell == 100
    ; Cell == -1
    ; (nonvar(Cell), Cell = (_-_) )  % couples après les K premiers
    ; true                             % toute autre forme -> -1
    ),
    keep_first_k_couples_(K, T, Kept, R).
