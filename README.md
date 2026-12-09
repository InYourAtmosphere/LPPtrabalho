# Trabalho Final de LPP — Sistema Especialista de Salas em Prolog

**Universidade Federal de Goiás (UFG) — Instituto de Informática (INF)**  
**Disciplina:** INF0288 – Linguagens e Paradigmas de Programação (LPP)  
**Professor:** Dirson Santos de Campos  
**Grupo:** Finéias Antônio, Gabriela Brasileiro, Heitor Marx Vaz e Túlio Vitorette  

### Arquivos do Projeto
* `salas.pl` — Base de conhecimento e regras de inferência em Prolog.
* `RELATORIO_PFD_PARTE2.md` — Relatório técnico explicando a modelagem, regras e casos de teste.

---

## Como Iniciar e Rodar o Programa

Em Prolog, o programa funciona de forma interativa: primeiro você **inicia o interpretador carregando o arquivo `salas.pl`** e, quando aparecer o símbolo **`?-`**, você digita as consultas.

Você pode rodar **localmente no computador** (Opção 1) ou **direto pelo navegador sem instalar nada** (Opção 2).

---

### Opção 1 — Rodando no Computador (Windows / VS Code)

#### Passo 1: Instalar o SWI-Prolog (apenas na primeira vez)
Abra o terminal do VS Code (`Ctrl + '`) e execute:
```powershell
winget install SWI-Prolog.SWI-Prolog
```
*(Ou baixe o instalador oficial em [swi-prolog.org/download/stable](https://www.swi-prolog.org/download/stable) marcando a opção **"Add swipl to the system PATH"**).*

#### Passo 2: Iniciar o Prolog carregando o `salas.pl`
No terminal do VS Code, dentro da pasta do projeto, execute:
```powershell
swipl salas.pl
```

> **Dica:** Se você acabou de instalar o SWI-Prolog e o VS Code ainda não reconhecer o comando `swipl`, rode pelo caminho completo (ou feche e abra o VS Code novamente):
> ```powershell
> & "C:\Program Files\swipl\bin\swipl.exe" salas.pl
> ```
> *(Você também pode abrir o aplicativo **SWI-Prolog** pelo Menu Iniciar do Windows e ir em `File` → `Consult...` → selecionar `salas.pl`).*

#### Passo 3: Digitar as consultas no prompt `?-`
Assim que o Prolog iniciar, o terminal mudará de `PS C:\...>` para **`?-`**.  
> **Atenção:** Nunca digite consultas Prolog enquanto o terminal estiver mostrando `PS C:\...>` (isso é o PowerShell). Digite apenas depois que aparecer **`?-`**, e **sempre termine cada consulta com um ponto final (`.`)**.

#### Atalhos úteis dentro do `?-`
| Tecla / Comando | O que faz |
| :--- | :--- |
| **`;`** *(ponto e vírgula)* | Mostra a **próxima resposta** encontrada pelo *backtracking* |
| **`Enter`** *(ou `.`)* | Encerra a consulta atual e volta para o `?-` |
| **`make.`** | Recarrega o `salas.pl` após você editar e salvar o arquivo no VS Code |
| **`halt.`** | Fecha o SWI-Prolog e volta para o terminal normal do Windows |

---

### Opção 2 — Rodando Online no Navegador (Sem Instalar Nada)

1. Acesse **[https://swish.swi-prolog.org/](https://swish.swi-prolog.org/)** e clique em **Program**.
2. Copie todo o conteúdo do arquivo `salas.pl` e cole no editor à esquerda.
3. No campo **`?-`** (canto inferior direito), cole qualquer consulta da lista abaixo.
4. Clique em **Run!** (e clique em **Next** para ver as próximas soluções quando houver mais de uma resposta).

---

## Consultas Prontas para Testar (Copiar e Colar no `?-`)

Com o prompt `?-` aberto, basta copiar qualquer linha abaixo, colar e apertar `Enter`:

**1. Verificar uma sala específica (ocupada vs. disponível):**
```prolog
verificar_sala(cab_101, segunda, 19, 21, Status).
```
```prolog
verificar_sala(cab_103, segunda, 19, 21, Status).
```

**2. Listar a situação de TODAS as salas na segunda das 19h às 21h** *(aperte `;` repetidamente para ver todas)*:
```prolog
verificar_sala(Sala, segunda, 19, 21, Status).
```

**3. Descobrir em quais dias a `cab_101` está livre das 19h às 21h** *(aperte `;` para ver cada dia)*:
```prolog
sala_disponivel(cab_101, Dia, 19, 21).
```

**4. Buscar salas alternativas livres por capacidade e recursos:**
```prolog
salas_alternativas(segunda, 19, 21, 30, [projetor, ar_condicionado], Salas).
```

**5. Consulta completa — sala ocupada pela aula de LPP (retorna o motivo e sugere alternativas):**
```prolog
consultar_reserva(cab_101, segunda, 19, 21, 35, [projetor, ar_condicionado], Resultado).
```

**6. Consulta completa — sala bloqueada pela propriedade `em_manutencao` (`cab_201`):**
```prolog
consultar_reserva(cab_201, terca, 19, 21, 35, [projetor, ar_condicionado], Resultado).
```

**7. Consulta completa — sala de 60 lugares livre no horário, mas sem `projetor` (`cab_203`):**
```prolog
consultar_reserva(cab_203, segunda, 19, 21, 50, [projetor, ar_condicionado], Resultado).
```

**8. Consulta completa — sala disponível e atendendo a todos os requisitos:**
```prolog
consultar_reserva(cab_103, segunda, 19, 21, 35, [projetor, ar_condicionado], Resultado).
```
