:- use_module(library(clpfd)).

% room_square(+Rows) : valide/complète un carré de Room dordre N.
room_square(Rows) :-
    length(Rows, N),
    N #> 0,
    maplist(length_(N), Rows),

    % Convertit Rows -> matrices A,B,M (valeurs et masque couple)
    to_abm(Rows, N, AMat, BMat, MMat),

    % Contraintes cellule
    constrain_cells(AMat, BMat, MMat, N),

    % Chaque symbole 0..N exactement 1 fois par ligne
    symbols_once_rows(AMat, BMat, N),
    % ...et par colonne
    transpose(AMat, AT), transpose(BMat, BT),
    symbols_once_rows(AT, BT, N),

    % Chaque paire (A,B) (A<B) apparaît exactement 1 fois au total
    pair_ids(AMat, BMat, N, Ids),
    TotalPairs #= (N+1)*N // 2,
    count_nonvoid(Ids, CountPairs),
    CountPairs #= TotalPairs,
    all_distinct_nonvoid(Ids),

    % Labeling : complète A,B,M
    append(AMat, Aflat), append(BMat, Bflat), append(MMat, Mflat),
    append([Aflat,Bflat,Mflat], All),
    labeling([], All).

length_(N, L) :- length(L, N).

% ---------- Rows -> A,B,M ----------
to_abm([], _, [], [], []).
to_abm([Row|Rs], N, [AR|As], [BR|Bs], [MR|Ms]) :-
    maplist(cell_to_abm(N), Row, AR, BR, MR),
    to_abm(Rs, N, As, Bs, Ms).

% Cellules autorisées :
%  - var ; -1 ; 100  => TROU À COMPLÉTER (on laisse M/A/B ouverts mais contraints)
%  - (X-Y)           => couple imposé
%  - autre           => invalide -> échec
cell_to_abm(N, Cell, A, B, M) :-
    ( var(Cell) ->
        M in 0..1, A in -1..N, B in -1..N
    ; integer(Cell), (Cell =:= -1 ; Cell =:= 100) ->
        M in 0..1, A in -1..N, B in -1..N
    ; Cell = (X-Y) ->
        M = 1, A = X, B = Y
    ; fail).

% Contraintes élémentaires d’une cellule
constrain_cells([], [], [], _).
constrain_cells([AR|As], [BR|Bs], [MR|Ms], N) :-
    maplist(constrain_cell(N), AR, BR, MR),
    constrain_cells(As, Bs, Ms, N).

constrain_cell(N, A, B, M) :-
    M in 0..1,
    (M #= 0) #==> (A #= -1 #/\ B #= -1),
    (M #= 1) #==> (A in 0..N #/\ B in 0..N #/\ A #< B).

% ------ chaque symbole apparaît exactement 1 fois par ligne/colonne ------
symbols_once_rows([], [], _).
symbols_once_rows([AR|As], [BR|Bs], N) :-
    numlist(0, N, Syms),
    maplist(exactly_once_in_row(AR,BR), Syms),
    symbols_once_rows(As, Bs, N).

exactly_once_in_row(AR, BR, S) :-
    maplist(eq_reif(S), AR, ARb),
    maplist(eq_reif(S), BR, BRb),
    sum(ARb, #=, C1),
    sum(BRb, #=, C2),
    C1 + C2 #= 1.

eq_reif(S, X, B) :- B in 0..1, (X #= S) #<==> B.

% ------ unicité globale des paires (A,B), A<B ------
pair_ids(AMat, BMat, N, Ids) :-
    append(AMat, Aflat), append(BMat, Bflat),
    maplist(pair_id(N), Aflat, Bflat, Ids).

pair_id(N, A, B, Id) :-
    (A #= -1 #/\ B #= -1) #<==> Void,
    ( Void #= 1 ->
        Id #= -1
    ;
        N1 #= N + 1,
        Id #= N1*A + B
    ).

count_nonvoid([], 0).
count_nonvoid([Id|T], C) :-
    B in 0..1, (Id #\= -1) #<==> B,
    count_nonvoid(T, C1),
    C #= C1 + B.

all_distinct_nonvoid(Ids) :-
    only_nonvoid(Ids, Keep),
    all_distinct(Keep).

only_nonvoid([], []).
only_nonvoid([X|Xs], Ys) :-
    ( X = -1 -> only_nonvoid(Xs, Ys)
    ; Ys = [X|T], only_nonvoid(Xs, T)
    ).

% ---- Exemple + affichage (fourni) ----
make_example([
[(0-7), 100, 100, (1-5), 100, (4-6), (2-3)],
[(3-4), (1-7), 100, 100, (2-6), 100, (0-5)],
[(1-6), (4-5), (2-7), 100, 100, (0-3), 100],
[ 100, (0-2), (5-6), (3-7), 100, 100, (1-4)],
[(2-5), 100, (1-3), (0-6), (4-7), 100, 100],
[ 100, (3-6), 100, (2-4), (0-1), (5-7), 100],
[ 100, 100, (0-4), 100, (3-5), (1-2), (6-7)]
]).

affichage_matrice([]).
affichage_matrice([First|Rest]) :-
    format('|'), affichage_ligne(First), format('\n'),
    affichage_matrice(Rest).
affichage_ligne([]).
affichage_ligne([100|Rest]) :- format(' - |'), affichage_ligne(Rest).
affichage_ligne([-1|Rest])  :- format(' - |'), affichage_ligne(Rest).
affichage_ligne([A-B|Rest]) :- format('~w-~w|', [A,B]), affichage_ligne(Rest).
