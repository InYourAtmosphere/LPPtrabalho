% ==============================================================================
% UNIVERSIDADE FEDERAL DE GOIAS (UFG) - INSTITUTO DE INFORMATICA (INF)
% Disciplina: INF0288 - Linguagens e Paradigmas de Programacao (LPP)
% Professor:  Dirson Santos de Campos
% Grupo:      Fineias Antonio, Gabriela Brasileiro,
%             Heitor Marx Vaz, Tulio Vitorette
%
% Microaplicacao (Paradigma Logico - Prolog):
% Sistema especialista para verificacao de disponibilidade e recomendacao de
% salas academicas considerando conflitos de horario, estado de manutencao,
% capacidade e recursos.
%
% Como executar no SWI-Prolog:
%   swipl salas.pl
% ==============================================================================


% ==============================================================================
% 1. BASE DE CONHECIMENTO (FATOS)
% ==============================================================================

% dia_semana(Dia).
dia_semana(segunda).
dia_semana(terca).
dia_semana(quarta).
dia_semana(quinta).
dia_semana(sexta).
dia_semana(sabado).

% sala(Id, Capacidade, ListaDePropriedades).
% A lista contem os recursos disponiveis e, quando aplicavel, 'em_manutencao'.
sala(cab_101,     40,  [projetor, ar_condicionado, quadro_branco]).
sala(cab_102,     60,  [projetor, ar_condicionado, som]).
sala(cab_103,     45,  [projetor, ar_condicionado, quadro_branco]).
sala(cab_201,     40,  [projetor, ar_condicionado, quadro_branco, em_manutencao]).
sala(cab_202,     40,  [projetor, ar_condicionado, quadro_branco]).
sala(cab_203,     60,  [ar_condicionado, quadro_branco]).
sala(lab_inf_1,   30,  [computadores, projetor, ar_condicionado]).
sala(lab_inf_2,   30,  [computadores, ar_condicionado, em_manutencao]).
sala(lab_inf_3,   35,  [computadores, projetor, ar_condicionado, quadro_branco]).
sala(lab_inf_4,   40,  [computadores, projetor, ar_condicionado, quadro_branco]).
sala(auditorio,   120, [projetor, ar_condicionado, som]).
sala(auditorio_2, 80,  [projetor, ar_condicionado, som, quadro_branco]).

% aula(Sala, Dia, HoraInicio, HoraFim, Disciplina).
aula(cab_101,   segunda, 19, 21, 'Linguagens e Paradigmas de Programacao').
aula(cab_101,   quarta,  19, 21, 'Linguagens e Paradigmas de Programacao').
aula(lab_inf_1, segunda, 19, 21, 'Banco de Dados').
aula(lab_inf_4, segunda, 19, 21, 'Estrutura de Dados').
aula(cab_102,   terca,   19, 22, 'Projeto de Software').
aula(cab_203,   terca,   19, 21, 'Calculo Numerico').
aula(lab_inf_3, quarta,  19, 21, 'Inteligencia Artificial').
aula(cab_202,   quarta,  19, 21, 'Redes de Computadores').
aula(cab_103,   quinta,  19, 21, 'Engenharia de Software').

% reserva(Sala, Dia, HoraInicio, HoraFim, Evento).
reserva(auditorio,   segunda, 18, 22, 'Semana da Computacao').
reserva(cab_102,     segunda, 20, 22, 'Reuniao de Colegiado').
reserva(auditorio_2, quinta,  18, 21, 'Palestra de Seguranca da Informacao').


% ==============================================================================
% 2. REGRAS AUXILIARES DE INFERENCIA
% ==============================================================================

% Valida se o intervalo [Inicio, Fim) representa um horario valido no dia (0h as 24h).
horario_valido(Inicio, Fim) :-
    number(Inicio),
    number(Fim),
    Inicio >= 0,
    Fim =< 24,
    Inicio < Fim.

% Garante que o marcador de estado 'em_manutencao' nao seja passado como recurso exigido.
sem_marcador_estado([]).
sem_marcador_estado([Item | Resto]) :-
    Item \== em_manutencao,
    sem_marcador_estado(Resto).

% Valida os parametros de capacidade minima e lista de recursos exigidos.
requisitos_validos(CapacidadeMin, RecursosExigidos) :-
    number(CapacidadeMin),
    CapacidadeMin >= 0,
    is_list(RecursosExigidos),
    sem_marcador_estado(RecursosExigidos).

% Verifica se dois intervalos validos [I1, F1) e [I2, F2) se sobrepoem.
% Exemplo: 19-21 e 21-22 NAO se sobrepoem; 19-21 e 20-22 SIM.
horarios_sobrepostos(I1, F1, I2, F2) :-
    horario_valido(I1, F1),
    horario_valido(I2, F2),
    I1 < F2,
    I2 < F1.

% Verifica se a sala possui a propriedade 'em_manutencao' em sua lista.
sala_em_manutencao(Sala) :-
    sala(Sala, _, PropriedadesSala),
    memberchk(em_manutencao, PropriedadesSala).

% Verifica recursivamente (sem lacos imperativos) se todos os recursos exigidos
% estao presentes na lista de propriedades da sala.
tem_todos_recursos([], _).
tem_todos_recursos([Recurso | Resto], PropriedadesSala) :-
    memberchk(Recurso, PropriedadesSala),
    tem_todos_recursos(Resto, PropriedadesSala).

% Verifica se a sala atende simultaneamente a capacidade minima e aos recursos.
atende_requisitos(Sala, CapacidadeMin, RecursosExigidos) :-
    requisitos_validos(CapacidadeMin, RecursosExigidos),
    sala(Sala, Capacidade, PropriedadesSala),
    Capacidade >= CapacidadeMin,
    tem_todos_recursos(RecursosExigidos, PropriedadesSala).


% ==============================================================================
% 3. REGRAS PRINCIPAIS (DISPONIBILIDADE, MOTIVO, ALTERNATIVAS E CONSULTA INTEGRADA)
% ==============================================================================

% Identifica o motivo exato de indisponibilidade (conflito de agenda ou manutencao).
motivo_indisponibilidade(Sala, Dia, Inicio, Fim, aula(Disciplina)) :-
    aula(Sala, Dia, I, F, Disciplina),
    sala(Sala, _, _),
    dia_semana(Dia),
    horarios_sobrepostos(Inicio, Fim, I, F).

motivo_indisponibilidade(Sala, Dia, Inicio, Fim, reserva(Evento)) :-
    reserva(Sala, Dia, I, F, Evento),
    sala(Sala, _, _),
    dia_semana(Dia),
    horarios_sobrepostos(Inicio, Fim, I, F).

motivo_indisponibilidade(Sala, Dia, Inicio, Fim, em_manutencao) :-
    sala_em_manutencao(Sala),
    dia_semana(Dia),
    horario_valido(Inicio, Fim).

% Identifica qualquer impedimento para uso da sala (indisponibilidade,
% capacidade insuficiente ou ausencia de recurso exigido).
motivo_impedimento(Sala, Dia, Inicio, Fim, CapacidadeMin, RecursosExigidos, MotivoIndisp) :-
    requisitos_validos(CapacidadeMin, RecursosExigidos),
    motivo_indisponibilidade(Sala, Dia, Inicio, Fim, MotivoIndisp).

motivo_impedimento(Sala, Dia, Inicio, Fim, CapacidadeMin, RecursosExigidos,
                   capacidade_insuficiente(CapacidadeSala, CapacidadeMin)) :-
    dia_semana(Dia),
    horario_valido(Inicio, Fim),
    requisitos_validos(CapacidadeMin, RecursosExigidos),
    sala(Sala, CapacidadeSala, _),
    CapacidadeSala < CapacidadeMin.

motivo_impedimento(Sala, Dia, Inicio, Fim, CapacidadeMin, RecursosExigidos,
                   falta_recurso(Recurso)) :-
    dia_semana(Dia),
    horario_valido(Inicio, Fim),
    requisitos_validos(CapacidadeMin, RecursosExigidos),
    sala(Sala, _, PropriedadesSala),
    member(Recurso, RecursosExigidos),
    \+ memberchk(Recurso, PropriedadesSala).

% Uma sala esta disponivel se existe, o dia/horario sao validos e NAO ha conflito/manutencao.
sala_disponivel(Sala, Dia, Inicio, Fim) :-
    sala(Sala, _, _),
    dia_semana(Dia),
    horario_valido(Inicio, Fim),
    \+ motivo_indisponibilidade(Sala, Dia, Inicio, Fim, _).

% Consulta declarativa: retorna 'disponivel' ou 'indisponivel(Motivo)'.
% Funciona tanto para uma sala especifica quanto com variaveis livres (backtracking).
verificar_sala(Sala, Dia, Inicio, Fim, indisponivel(Motivo)) :-
    motivo_indisponibilidade(Sala, Dia, Inicio, Fim, Motivo).

verificar_sala(Sala, Dia, Inicio, Fim, disponivel) :-
    sala_disponivel(Sala, Dia, Inicio, Fim).

% Lista, sem duplicatas, todas as salas livres no horario que atendem aos criterios.
salas_alternativas(Dia, Inicio, Fim, CapacidadeMin, RecursosExigidos, SalasLivres) :-
    dia_semana(Dia),
    horario_valido(Inicio, Fim),
    requisitos_validos(CapacidadeMin, RecursosExigidos),
    findall(
        Sala,
        (
            atende_requisitos(Sala, CapacidadeMin, RecursosExigidos),
            \+ motivo_indisponibilidade(Sala, Dia, Inicio, Fim, _)
        ),
        ListaSalas
    ),
    sort(ListaSalas, SalasLivres).

% Consulta integrada completa (conforme proposto no TFD):
% - Retorna disponivel(Sala) se a sala desejada estiver livre e atender aos requisitos;
% - Caso contrario, informa o motivo exato do impedimento e sugere automaticamente
%   todas as salas alternativas disponiveis que atendem aos criterios.
consultar_reserva(Sala, Dia, Inicio, Fim, CapacidadeMin, RecursosExigidos, disponivel(Sala)) :-
    atende_requisitos(Sala, CapacidadeMin, RecursosExigidos),
    sala_disponivel(Sala, Dia, Inicio, Fim).

consultar_reserva(Sala, Dia, Inicio, Fim, CapacidadeMin, RecursosExigidos,
                  indisponivel(Motivo, alternativas(SalasAlternativas))) :-
    motivo_impedimento(Sala, Dia, Inicio, Fim, CapacidadeMin, RecursosExigidos, Motivo),
    salas_alternativas(Dia, Inicio, Fim, CapacidadeMin, RecursosExigidos, SalasAlternativas).


% ==============================================================================
% 4. EXEMPLOS DE CONSULTAS PARA EXECUCAO E DEMONSTRACAO
% ==============================================================================
%
% 1) Verificar uma sala especifica (ocupada por aula vs. disponivel):
%    ?- verificar_sala(cab_101, segunda, 19, 21, Status).
%    ?- verificar_sala(cab_103, segunda, 19, 21, Status).
%
% 2) Listar o status de TODAS as salas na segunda das 19h as 21h (backtracking):
%    ?- verificar_sala(Sala, segunda, 19, 21, Status).
%
% 3) Descobrir em quais dias a cab_101 esta livre das 19h as 21h:
%    ?- sala_disponivel(cab_101, Dia, 19, 21).
%
% 4) Buscar salas livres na segunda (19h-21h) para 30 alunos com projetor e ar:
%    ?- salas_alternativas(segunda, 19, 21, 30, [projetor, ar_condicionado], Salas).
%
% 5) Consulta integrada - sala ocupada na aula de LPP (sugere alternativas automaticamente):
%    ?- consultar_reserva(cab_101, segunda, 19, 21, 35, [projetor, ar_condicionado], Resultado).
%
% 6) Consulta integrada - sala interditada pela propriedade 'em_manutencao' (cab_201 ou lab_inf_2):
%    ?- consultar_reserva(cab_201, terca, 19, 21, 35, [projetor, ar_condicionado], Resultado).
%
% 7) Consulta integrada - sala livre no horario, mas sem projetor (cab_203 de 60 lugares):
%    ?- consultar_reserva(cab_203, segunda, 19, 21, 50, [projetor, ar_condicionado], Resultado).
%
% 8) Consulta integrada - sala disponivel e atendendo todos os requisitos:
%    ?- consultar_reserva(cab_103, segunda, 19, 21, 35, [projetor, ar_condicionado], Resultado).
% ==============================================================================
