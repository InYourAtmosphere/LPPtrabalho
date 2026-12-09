# Relatório do Trabalho Final da Disciplina — PFD (Parte 2)

**Universidade Federal de Goiás (UFG) — Instituto de Informática (INF)**  
**Disciplina:** INF0288 – Linguagens e Paradigmas de Programação (LPP)  
**Professor:** Dirson Santos de Campos  
**Paradigma Escolhido:** Paradigma Lógico (Programação Lógica / IA Simbólica)  
**Linguagem Principal:** Prolog (SWI-Prolog)  

### Integrantes do Grupo

| # | Nome Completo | Matrícula |
| :-: | :--- | :--- |
| 1 | Finéias Antônio | `[Inserir matrícula]` |
| 2 | Gabriela Brasileiro | `[Inserir matrícula]` |
| 3 | Heitor Marx Vaz | `[Inserir matrícula]` |
| 4 | Túlio Vitorette | `[Inserir matrícula]` |

---

## 1. Introdução e Contextualização do Problema

No cotidiano universitário, a gestão de espaços físicos enfrenta conflitos recorrentes entre a grade fixa de disciplinas, reservas pontuais para eventos ou reuniões e salas interditadas para manutenção. Além da disponibilidade de uso, a alocação adequada de um espaço depende de restrições físicas e de infraestrutura — como a capacidade mínima de assentos e a presença de equipamentos específicos (projetor, ar-condicionado, quadro branco, computadores ou sistema de som).

Esta microaplicação acadêmica consiste em um **sistema especialista em Prolog** (`salas.pl`) desenvolvido para verificar e prever a disponibilidade de salas em um dia e intervalo de horário específicos. O sistema permite:

1. Consultar se uma sala específica está disponível ou indisponível em determinado dia e horário;
2. Identificar o **motivo exato** de impedimento (seja por aula regular, reserva de evento, sala com a propriedade de manutenção ativa, capacidade insuficiente ou ausência de recurso exigido);
3. Recomendar automaticamente todas as **salas alternativas livres** que atendam aos requisitos mínimos de capacidade e infraestrutura informados.

---

## 2. Fundamentação no Paradigma Lógico e Uso do Prolog

Diferentemente dos paradigmas Imperativo (C) e Orientado a Objetos (Java), nos quais o programador descreve passo a passo *como* iterar sobre estruturas de dados e controlar estados mutáveis, o **Paradigma Lógico** é declarativo e fundamentado na lógica de primeira ordem (cláusulas de Horn).

Na solução implementada em **Prolog**, a arquitetura separa claramente o **conhecimento do domínio** (fatos) da **lógica de dedução** (regras de inferência). Essa escolha traz benefícios diretos para o problema proposto:

* **Ausência de laços imperativos e estado mutável:** A verificação de recursos exigidos é feita por recursão estrutural sobre listas, enquanto a busca por salas e conflitos é conduzida nativamente pelo motor de inferência.
* **Unificação e representação simbólica:** Os motivos de indisponibilidade são representados por átomos e termos compostos semânticos (`aula(...)`, `reserva(...)`, `em_manutencao`, `falta_recurso(...)`, `capacidade_insuficiente(...)`), facilitando consultas legíveis e expressivas.
* **Mecanismo de *Backtracking*:** As mesmas regras que validam uma sala específica também respondem a consultas abertas (com variáveis livres), enumerando automaticamente todas as salas ou todos os dias disponíveis na semana sem código adicional.

---

## 3. Modelagem e Arquitetura da Solução (`salas.pl`)

O código-fonte no arquivo `salas.pl` está organizado em três camadas principais, detalhadas a seguir.

### 3.1. Base de Conhecimento (Fatos)

A base de conhecimento modela o calendário acadêmico, o estado operacional e a infraestrutura das salas por meio de quatro predicados de fatos:

* `dia_semana(Dia)`: define os dias letivos válidos (`segunda` a `sabado`), garantindo o aterramento (*grounding*) de variáveis antes de operações de negação.
* `sala(Id, Capacidade, ListaDePropriedades)`: cadastra cada espaço físico, sua lotação máxima e sua lista de propriedades — contendo os equipamentos disponíveis e, quando o espaço encontra-se interditado, a propriedade `em_manutencao`.
* `aula(Sala, Dia, HoraInicio, HoraFim, Disciplina)`: registra a grade regular de aulas.
* `reserva(Sala, Dia, HoraInicio, HoraFim, Evento)`: registra reservas avulsas de eventos e reuniões.

**Espaços cadastrados na base de demonstração (12 salas):**

| ID da Sala | Capacidade | Propriedades (Recursos e Estado) |
| :--- | :-: | :--- |
| `cab_101` | 40 | `projetor`, `ar_condicionado`, `quadro_branco` |
| `cab_102` | 60 | `projetor`, `ar_condicionado`, `som` |
| `cab_103` | 45 | `projetor`, `ar_condicionado`, `quadro_branco` |
| `cab_201` | 40 | `projetor`, `ar_condicionado`, `quadro_branco`, `em_manutencao` |
| `cab_202` | 40 | `projetor`, `ar_condicionado`, `quadro_branco` |
| `cab_203` | 60 | `ar_condicionado`, `quadro_branco` *(sem projetor)* |
| `lab_inf_1` | 30 | `computadores`, `projetor`, `ar_condicionado` |
| `lab_inf_2` | 30 | `computadores`, `ar_condicionado`, `em_manutencao` |
| `lab_inf_3` | 35 | `computadores`, `projetor`, `ar_condicionado`, `quadro_branco` |
| `lab_inf_4` | 40 | `computadores`, `projetor`, `ar_condicionado`, `quadro_branco` |
| `auditorio` | 120 | `projetor`, `ar_condicionado`, `som` |
| `auditorio_2` | 80 | `projetor`, `ar_condicionado`, `som`, `quadro_branco` |

### 3.2. Regras Auxiliares de Inferência

* **`horario_valido(Inicio, Fim)` e `requisitos_validos(CapacidadeMin, RecursosExigidos)`:** validam a consistência dos parâmetros de entrada (intervalo numérico coerente dentro de `0h` a `24h` com `Inicio < Fim`, capacidade não negativa e lista válida de recursos sem o marcador de estado `em_manutencao`).
* **`horarios_sobrepostos(I1, F1, I2, F2)`:** modela os horários como intervalos semiabertos `[Inicio, Fim)`. Dois intervalos se sobrepõem se, e somente se, `I1 < F2` e `I2 < F1`. Assim, atividades consecutivas (como `19h–21h` e `21h–22h`) não geram falso conflito, enquanto interseções parciais (como `19h–21h` e `20h–22h`) são detectadas imediatamente.
* **`sala_em_manutencao(Sala)`:** verifica, com `memberchk/2`, se a propriedade `em_manutencao` está presente na lista de propriedades da sala.
* **`tem_todos_recursos(RecursosExigidos, PropriedadesSala)`:** percorre recursivamente a lista de requisitos — o caso base `tem_todos_recursos([], _)` sucede para a lista vazia, e o passo recursivo verifica a pertinência da cabeça com `memberchk/2` antes de validar a cauda.
* **`atende_requisitos(Sala, CapacidadeMin, RecursosExigidos)`:** confirma se a sala possui `Capacidade >= CapacidadeMin` e satisfaz todos os recursos solicitados.

### 3.3. Regras Principais de Disponibilidade e Recomendação

* **`motivo_indisponibilidade(Sala, Dia, Inicio, Fim, Motivo)`:** verifica se há sobreposição de horário com `aula/5` ou `reserva/5`, ou se a sala possui a propriedade `em_manutencao` ativa (`sala_em_manutencao/1`), unificando o motivo exato em `Motivo`.
* **`motivo_impedimento(Sala, Dia, Inicio, Fim, CapacidadeMin, RecursosExigidos, Motivo)`:** estende a análise de indisponibilidade para também identificar impedimentos estruturais na sala desejada: `capacidade_insuficiente(CapacidadeSala, CapacidadeMin)` e `falta_recurso(Recurso)`.
* **`sala_disponivel(Sala, Dia, Inicio, Fim)`:** utiliza a **negação por falha** (`\+ motivo_indisponibilidade(...)`) após validar/aterrar `Sala`, `Dia` e o intervalo de horário, deduzindo se o espaço está livre e operacional.
* **`verificar_sala(Sala, Dia, Inicio, Fim, Status)`:** consulta declarativa pura (sem uso do operador de corte `!`) que unifica `Status` com `disponivel` ou `indisponivel(Motivo)`, preservando o *backtracking* para consultas abertas.
* **`salas_alternativas(Dia, Inicio, Fim, CapacidadeMin, RecursosExigidos, SalasLivres)`:** utiliza o metapredicado `findall/3` aliado a `sort/2` para reunir, sem duplicatas, todas as salas livres e operacionais que cumprem os requisitos desejados.
* **`consultar_reserva(Sala, Dia, Inicio, Fim, CapacidadeMin, RecursosExigidos, Resultado)`:** regra principal integradora do sistema especialista. Retorna `disponivel(Sala)` se a sala escolhida estiver livre e adequada; caso haja qualquer impedimento, retorna `indisponivel(Motivo, alternativas(SalasAlternativas))`.

---

## 4. Instruções para Executar a Aplicação

O arquivo `salas.pl` utiliza apenas predicados padrão compatíveis com o **SWI-Prolog** e não exige bibliotecas externas. Ele pode ser executado de duas maneiras:

### Opção A — Execução Online via Navegador (SWISH SWI-Prolog)
1. Acesse [https://swish.swi-prolog.org/](https://swish.swi-prolog.org/) e clique em **Program**.
2. Cole todo o conteúdo do arquivo `salas.pl` no editor à esquerda.
3. No campo de consultas (`?-`) no canto inferior direito, digite qualquer uma das consultas da Seção 5 e clique em **Run!** (use **Next** para explorar múltiplas respostas via *backtracking*).

### Opção B — Execução Local via Terminal (SWI-Prolog)
1. Com o [SWI-Prolog](https://www.swi-prolog.org/) instalado, abra o terminal no diretório onde está o arquivo `salas.pl`.
2. Inicie o interpretador carregando a base de conhecimento:
   ```bash
   swipl salas.pl
   ```
3. Digite as consultas no prompt `?-` (pressione `;` para solicitar próximas soluções pelo *backtracking* ou `Enter` para encerrar a consulta).

---

## 5. Casos de Teste e Resultados Obtidos

Abaixo estão os cenários de validação executados sobre a base de conhecimento, demonstrando todas as funcionalidades especificadas na proposta.

### Caso 1 — Consulta direta de sala ocupada vs. sala disponível
Verifica individualmente uma sala ocupada por aula regular e outra livre no mesmo horário:
```prolog
?- verificar_sala(cab_101, segunda, 19, 21, Status).
Status = indisponivel(aula('Linguagens e Paradigmas de Programacao')).

?- verificar_sala(cab_103, segunda, 19, 21, Status).
Status = disponivel.
```

### Caso 2 — Listagem geral de todas as salas por *Backtracking*
Passando `Sala` como variável livre, o motor de inferência percorre toda a base e informa a situação exata de cada um dos 12 espaços na segunda-feira das 19h às 21h (incluindo os bloqueios por `em_manutencao` na `cab_201` e no `lab_inf_2`):
```prolog
?- verificar_sala(Sala, segunda, 19, 21, Status).
Sala = cab_101,     Status = indisponivel(aula('Linguagens e Paradigmas de Programacao')) ;
Sala = lab_inf_1,   Status = indisponivel(aula('Banco de Dados')) ;
Sala = lab_inf_4,   Status = indisponivel(aula('Estrutura de Dados')) ;
Sala = auditorio,   Status = indisponivel(reserva('Semana da Computacao')) ;
Sala = cab_102,     Status = indisponivel(reserva('Reuniao de Colegiado')) ;
Sala = cab_201,     Status = indisponivel(em_manutencao) ;
Sala = lab_inf_2,   Status = indisponivel(em_manutencao) ;
Sala = cab_103,     Status = disponivel ;
Sala = cab_202,     Status = disponivel ;
Sala = cab_203,     Status = disponivel ;
Sala = lab_inf_3,   Status = disponivel ;
Sala = auditorio_2, Status = disponivel.
```

### Caso 3 — Descoberta de dias livres para uma sala específica
Passando `Dia` como variável livre, o sistema deduz em quais dias da semana a `cab_101` está disponível das 19h às 21h:
```prolog
?- sala_disponivel(cab_101, Dia, 19, 21).
Dia = terca ;
Dia = quinta ;
Dia = sexta ;
Dia = sabado.
```

### Caso 4 — Recomendação integrada quando há conflito na aula de LPP
Ao tentar reservar a `cab_101` na segunda-feira (19h–21h) para 35 alunos exigindo projetor e ar-condicionado, o sistema aponta o conflito com a aula de LPP e lista automaticamente as salas substitutas compatíveis (note que a `cab_203`, apesar de livre e com 60 lugares, é descartada automaticamente por não possuir `projetor`):
```prolog
?- consultar_reserva(cab_101, segunda, 19, 21, 35, [projetor, ar_condicionado], Resultado).
Resultado = indisponivel(
    aula('Linguagens e Paradigmas de Programacao'),
    alternativas([auditorio_2, cab_103, cab_202, lab_inf_3])
).
```

### Caso 5 — Recomendação integrada quando a sala está em manutenção
Mesmo sem aulas ou eventos agendados na terça-feira (19h–21h), a `cab_201` possui a propriedade `em_manutencao` em seu cadastro. O sistema bloqueia a reserva informando o motivo e sugere todas as salas livres compatíveis:
```prolog
?- consultar_reserva(cab_201, terca, 19, 21, 35, [projetor, ar_condicionado], Resultado).
Resultado = indisponivel(
    em_manutencao,
    alternativas([auditorio, auditorio_2, cab_101, cab_103, cab_202, lab_inf_3, lab_inf_4])
).
```

### Caso 6 — Recomendação integrada quando falta recurso ou capacidade
Na segunda-feira (19h–21h), a `cab_203` está livre e comporta 60 alunos, mas não possui `projetor`. Ao solicitar uma sala para 50 alunos com `projetor` e `ar_condicionado`, o sistema identifica `falta_recurso(projetor)` e recomenda o `auditorio_2` (única sala livre nesse horário com capacidade para 50+ alunos e projetor):
```prolog
?- consultar_reserva(cab_203, segunda, 19, 21, 50, [projetor, ar_condicionado], Resultado).
Resultado = indisponivel(
    falta_recurso(projetor),
    alternativas([auditorio_2])
).
```
De forma análoga, caso a sala desejada não comporte a turma (ex.: solicitar 50 lugares no `lab_inf_1` na quarta-feira das 19h às 21h), o sistema aponta `capacidade_insuficiente(30, 50)` e sugere salas maiores disponíveis com projetor:
```prolog
?- consultar_reserva(lab_inf_1, quarta, 19, 21, 50, [projetor, ar_condicionado], Resultado).
Resultado = indisponivel(
    capacidade_insuficiente(30, 50),
    alternativas([auditorio, auditorio_2, cab_102])
).
```

### Caso 7 — Confirmação de reserva válida e compatível
Quando a sala solicitada está livre, operacional e atende integralmente à capacidade e aos recursos:
```prolog
?- consultar_reserva(cab_103, segunda, 19, 21, 35, [projetor, ar_condicionado], Resultado).
Resultado = disponivel(cab_103).
```

> *[Opcional: inserir aqui capturas de tela das consultas acima executadas no SWISH ou no terminal do SWI-Prolog antes de exportar para PDF.]*

---

## 6. Declaração de Uso de Inteligência Artificial

Em conformidade com as diretrizes estabelecidas para a entrega do PFD (Parte 2), declara-se que ferramentas de Inteligência Artificial generativa foram utilizadas como apoio técnico nas seguintes etapas:

1. **Revisão de casos de borda em Prolog:** análise do comportamento da negação por falha (`\+`) com variáveis livres, validação de intervalos de horário e remoção de cortes procedimentais (`!`) desnecessários em `verificar_sala/5` para preservar o *backtracking* completo;
2. **Refinamento da regra integradora (`consultar_reserva/7`):** unificação da verificação de agenda, estado de manutenção, capacidade e recursos com a sugestão automática de salas alternativas;
3. **Apoio na estruturação e revisão textual deste relatório técnico.**

Toda a modelagem da base de conhecimento, regras lógicas de inferência e validações dos casos de teste foram revisadas, testadas e compreendidas integralmente pelos membros do grupo.

---

## 7. Conclusão

O desenvolvimento desta microaplicação demonstrou na prática a expressividade do **Paradigma Lógico** e da linguagem **Prolog** para problemas de decisão, alocação e sistemas especialistas baseados em regras. Com uma base declarativa enxuta e modular, foi possível verificar múltiplos tipos de impedimento, validar restrições de infraestrutura recursivamente e recomendar alternativas sem escrever laços imperativos ou controles manuais de estado, aproveitando diretamente a unificação e o *backtracking* do motor de inferência.
