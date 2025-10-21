:- use_module(library(clpfd)).

sudoku(Rows) :-
    % 1 & 2 : matrice 9x9
    length(Rows, 9),
    maplist(same_length_9, Rows),

    % 3 : domaine 1..9
    append(Rows, Vars),
    Vars ins 1..9,

    % 4 : lignes distinctes
    maplist(all_distinct, Rows),

    % 5 : colonnes distinctes (via transpose/2)
    transpose(Rows, Cols),
    maplist(all_distinct, Cols),

    % 6 : blocs 3x3 distincts
    blocks_3x3(Rows),

    % Labeling pour compléter les variables
    labeling([ffc,bisect], Vars).

same_length_9(Row) :- length(Row, 9).

% Parcourt les blocs par groupes de 3 lignes,
% et à l’intérieur, par paquets de 3 colonnes.
blocks_3x3([]).
blocks_3x3([A,B,C|Rest]) :-
    blocks_row_triplet(A,B,C),
    blocks_3x3(Rest).

blocks_row_triplet([], [], []).
blocks_row_triplet([A1,A2,A3|AR],
                   [B1,B2,B3|BR],
                   [C1,C2,C3|CR]) :-
    all_distinct([A1,A2,A3,B1,B2,B3,C1,C2,C3]),
    blocks_row_triplet(AR, BR, CR).

% ------------------------------------------------------------
% Grille fournie (énoncé)
% ------------------------------------------------------------

problem(1, [[_,_,_,_,_,_,_,_,_],
            [_,_,_,_,_,3,_,8,5],
            [_,_,1,_,2,_,_,_,_],
            [_,_,_,5,_,7,_,_,_],
            [_,_,4,_,_,_,1,_,_],
            [_,9,_,_,_,_,_,_,_],
            [5,_,_,_,_,_,_,7,3],
            [_,_,2,_,1,_,_,_,_],
            [_,_,_,_,4,_,_,_,9]]).
