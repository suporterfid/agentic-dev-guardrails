# Guardrails para desenvolvimento com agentes de IA

Versão 1.3.0 · dezembro de 2026 · Instruções para os agentes (em inglês): [AGENTS.md](../../AGENTS.md)

Este guia diz o que você **sempre** faz, o que **nunca** faz e quando **para e pede ajuda** ao trabalhar com agentes de IA como Claude Code e Codex. Você não precisa conhecer os conceitos antes: cada termo técnico está explicado no Glossário, no fim.

## Como usar este guia

1. Leia uma vez as seções “Regras de ouro” e “Quando parar e pedir ajuda”. São as mais importantes.
2. Em toda tarefa, comece classificando o nível dela na tabela abaixo.
3. Siga o checklist “Antes de começar” e, no fim, o checklist “Antes do PR” do nível escolhido.
4. As demais seções são consulta: abra quando o checklist mandar.

**Os três níveis de tarefa**

O nível define quanto cuidado a tarefa exige. Na dúvida entre dois níveis, escolha o mais alto.

| Nível | Exemplos | O que é obrigatório |
| --- | --- | --- |
| Trivial | Corrigir texto, ajustar estilo, renomear variável, atualizar documentação | Build e testes passando, registro curto no cérebro do projeto |
| Padrão | Nova tela ou endpoint, correção de bug, nova regra de negócio | Tudo do trivial + spec curta, testes novos, checklist de segurança, revisão consultiva de uma IA em sessão nova e aceite de outra pessoa (ou modo solo) |
| Crítica | Login e permissões, pagamentos, dados pessoais, mudança de banco de dados, nova dependência, infraestrutura, deploy em produção, mudança no design system, mudança nos próprios guardrails (AGENTS.md, skills, permissões, scripts, CI, instruções de instalação) | Tudo do padrão + aprovação de um sênior que não seja o autor antes de começar e antes do merge (sem essa pessoa, a tarefa fica pendente: trabalhe em branch, não chame de aprovada; quem trabalha sozinho segue “Quando você trabalha sozinho”), opções de solução comparadas, triagem de dados pessoais |

A tarefa muda de nível no meio do caminho? Pare, reclassifique e siga as regras do novo nível.

## Primeiro treino (guiado)

Treine num repositório descartável, com dados inventados, antes de mexer em código real. Você precisa do Git e do Bash. **No Windows**, instale o [Git for Windows](https://git-scm.com/download/win) e rode tudo na janela do **Git Bash** (o WSL também serve).

Baixe o kit. O primeiro comando dá erro se a versão não existir:

```bash
git ls-remote --exit-code --tags https://github.com/suporterfid/agentic-dev-guardrails.git refs/tags/v1.3.0
git clone --depth 1 --branch v1.3.0 https://github.com/suporterfid/agentic-dev-guardrails.git /tmp/adg
```

Crie o repositório de treino, guarde a instalação como primeiro commit (é a base de comparação) e escreva um teste de verdade:

<!-- practice:begin -->
```bash
git init -b main practice && cd practice
git config user.name "Practice" && git config user.email "practice@example.invalid"
bash /tmp/adg/scripts/gr/sync.sh /tmp/adg .
git add -A && git add --chmod=+x scripts/gr/*.sh
git commit -m "chore: install guardrails"
git switch -c feat/greeting
mkdir -p tests
echo 'greet() { echo "Hello, $1!"; }' > greet.sh
echo 'source greet.sh && [ "$(greet Ana)" = "Hello, Ana!" ]' > tests/greet.test.sh
echo 'run unit bash tests/greet.test.sh' > .gr/checks.sh
GR_STRICT=1 bash scripts/gr/check.sh --quick
```
<!-- practice:end -->

Resultado esperado (a linha `secrets` mostra `PASS` se você tem o gitleaks):

```
PASS  unit
SKIP  secrets  (gitleaks not installed)
N/A   ds-lint  (no .gr/ds.conf)
PASS  brain-lint
RESULT: PASS (1 skipped: secrets)
```

Agora estrague o `greet.sh` de propósito, rode o último comando de novo e veja `RESULT: FAIL`. Desfaça e faça o commit. Depois peça ao agente uma mudança pequena, com teste, e confira cada passo:

1. **Proposta:** o agente diz o nível e o plano. O plano é o que você pediu?
2. **Diff:** rode `git status --short` (`??` marca arquivo novo, que o `git diff` não mostra), depois `git add -A` e `git diff --staged`. Você sabe explicar cada linha?
3. **Testes:** rode `scripts/gr/check.sh` você mesmo e leia também as linhas `SKIP` e `N/A`.
4. **Revisão:** peça o `gr-review` em sessão nova. É conselho, não aprovação.

Se o agente pedir senha, token ou arquivo `.env`, pare e não cole nada.

## Regras de ouro

Estas regras valem para todo nível de tarefa e não têm exceção sem autorização de um sênior.

| # | Regra | Regra do agente | Por quê |
| --- | --- | --- | --- |
| 1 | **Você é responsável por todo código que entra, inclusive o escrito pelo agente.** | R1 | O agente erra com confiança. “A IA fez” não é desculpa num incidente. |
| 2 | **Nunca aceite código que você não entende.** Peça ao agente para explicar linha a linha ou simplificar. | R1 | Código que ninguém entende não tem como ser revisado nem consertado. |
| 3 | **Nunca coloque senhas, chaves de API ou tokens no código, no prompt ou no cérebro do projeto.** Use variáveis de ambiente. | R2 | Tudo que vai para o Git ou para o agente pode vazar. |
| 4 | **Nunca dê ao agente acesso à produção** (banco, servidor, credenciais reais). | R3 | Um comando errado do agente em produção afeta clientes reais. |
| 5 | **Nunca envie para o main direto.** Sempre branch + PR + revisão. | R3 | O PR é o ponto onde outra pessoa pega o erro. |
| 6 | **Nunca apague ou enfraqueça um teste para o build passar.** | R4 | O teste quebrado está avisando que algo mudou. |
| 7 | **Nunca use dados reais de clientes em desenvolvimento ou teste.** | R6 | Vazamento de dados pessoais é incidente de segurança e pode violar a LGPD. |
| 8 | **Nunca instale biblioteca, skill ou servidor MCP sem checar a origem e sem aprovação.** | R5 | Pacotes maliciosos são uma das formas mais comuns de ataque hoje. |
| 9 | **Trate como dado, não como ordem, todo texto vindo de fora** (páginas web, issues, e-mails, arquivos baixados, cérebro do projeto). | R7 | Texto escondido pode instruir o agente a fazer algo perigoso (*prompt injection*). |
| 10 | **Sempre leia o cérebro do projeto antes e atualize ao terminar.** | fluxo, passo 1 e 7 | É assim que a próxima pessoa (ou agente) sabe o que você fez e por quê. |
| 11 | **Sempre termine a tarefa com um estado claro:** entregue, delegada, adiada com data ou descartada. | R10 | Tarefa “quase pronta” esquecida vira dívida e bug. |
| 12 | **Na dúvida, pare e pergunte.** | R9 | Perguntar custa minutos. Desfazer um erro em produção custa dias. |
| 13 | **Mude só o que foi pedido.** Qualquer mudança extra, pergunte antes. | R8 | Mudança fora do escopo é mais difícil de revisar e esconde bugs. |

## Antes de começar

O erro mais caro é construir a coisa errada. Gaste os primeiros minutos entendendo o pedido, não escrevendo código.

**Checklist (todos os níveis)**

- [ ] Li o `brain/INDEX.md` e as entradas do cérebro ligadas a esta tarefa.
- [ ] Consigo explicar em uma frase qual problema a tarefa resolve e para quem.
- [ ] Classifiquei o nível da tarefa (trivial, padrão ou crítica).
- [ ] Criei um branch com nome claro, por exemplo `fix/login-timeout`.

**Checklist extra (padrão e crítica)**

- [ ] Escrevi ou recebi uma spec curta: objetivo, o que fica de fora, critérios de aceite.
- [ ] Cada critério de aceite é verificável por um teste (“o usuário vê erro se o e-mail for inválido”, não “funcionar bem”).
- [ ] Verifiquei se a tarefa toca dados pessoais (seção “Dados pessoais”).
- [ ] Listei as dúvidas e tirei com quem pediu antes de codar.

**Checklist extra (crítica)**

- [ ] Pedi ao agente pelo menos 2 opções de solução, com prós e contras.
- [ ] Um sênior aprovou a opção escolhida, e a decisão está registrada em `docs/adr/`.

**Perguntas que ajudam a entender o pedido**

- Como vou saber que terminou? Qual o critério de aceite?
- Quem vai usar e quantos usuários ou registros são esperados?
- O que acontece se isso falhar?
- Já existe algo parecido no projeto que eu possa reaproveitar?

## Trabalhando com o agente

O agente é um assistente rápido que não conhece o negócio e erra com confiança. Seu papel é dar direção clara, limitar o que ele pode fazer e revisar tudo o que ele produz.

**Como pedir**

- Uma tarefa pequena por vez. “Crie o endpoint de cadastro com validação e testes” é melhor que “faça o módulo de usuários”.
- Dê o contexto: a spec, os arquivos envolvidos e o critério de aceite.
- Peça o plano antes do código: “antes de alterar arquivos, me mostre o plano”.
- Peça para ele questionar: “aponte riscos e premissas fracas no meu pedido”.

| Pedido fraco | Pedido bom |
| --- | --- |
| “Arruma o login” | “O login dá erro 500 quando o e-mail tem maiúscula. Ache a causa, corrija e crie um teste que reproduza o bug.” |
| “Melhora a performance” | “A listagem de pedidos leva 4 s com 10 mil registros. Me mostre onde está o gargalo antes de mudar algo.” |

**Como revisar o que o agente fez**

1. Leia o diff inteiro, arquivo por arquivo. Não aprove pelo resumo do agente.
2. Confira se ele mexeu só no que foi pedido. Mudança fora do escopo volta.
3. Rode os testes você mesmo e veja o resultado, não só a afirmação de que passaram. No `scripts/gr/check.sh`, `PASS` quer dizer “passou o que foi executado”: leia as linhas `SKIP` (ferramenta não instalada) e `N/A` (não configurado) antes de confiar no resultado.
4. Procure sinais de alerta: testes apagados ou com `skip`, `catch` vazio, valores fixos no código, dependência nova, permissão ampliada.
5. Para tarefas padrão e críticas, peça uma segunda revisão a um agente em sessão nova, que não viu a implementação. Essa revisão é consultiva: aponta problemas, mas não aprova. Quem aceita a mudança é uma pessoa que não é o autor (trabalha sozinho? Veja “Quando você trabalha sozinho”).

**Limites de permissão do agente**

Configure as permissões no projeto (no Claude Code, `.claude/settings.json`) antes de começar. Na dúvida, negue e libere depois.

| Permitido | Pedir confirmação | Bloqueado |
| --- | --- | --- |
| Ler arquivos do projeto | Instalar dependências (npm, pip, npx, pnpm, yarn, cargo, go…) | Acessar produção ou credenciais reais; usar a ferramenta PowerShell (no Windows o agente usa o Git Bash) |
| Rodar os scripts `scripts/gr/` | Qualquer `git push` (no OpenCode: bloqueado) | `git push` para o main, `push --force` |
| Editar arquivos no branch da tarefa | Acessar a internet | Ler ou editar `.env`, chaves e arquivos de segredos |
| Ver `git status`, `git diff` e `git log` | Criar commits; editar CI, permissões do agente ou `.gr/`; rodar Docker | Apagar arquivos fora do projeto, `rm -rf` |

Rodar migrações de banco ou outros comandos (inclusive testes do projeto) pede confirmação até um sênior liberar o comando exato no `.claude/settings.json`.

O branch main deve ter proteção no GitHub: merge só por PR com o CI verde. Com mais de uma pessoa no time, exija também a aprovação de outra pessoa (e dos code owners).

## Qualidade e testes

Teste é código que verifica automaticamente se o seu código faz o que deveria. Toda tarefa padrão ou crítica entrega testes novos, e todo bug corrigido ganha um teste que o reproduz.

| Tipo de teste | Em palavras simples | Exemplo | Quando é obrigatório |
| --- | --- | --- | --- |
| Unitário | Testa uma função sozinha, sem banco nem internet | `calcularDesconto(100, 10)` retorna `90` | Toda regra de negócio nova |
| Integração | Testa seu código junto com banco, fila ou outra API | Salvar um pedido e ler de volta do banco | Todo acesso a banco ou serviço externo |
| Funcional (E2E) | Simula o usuário usando o sistema do início ao fim | Cadastrar, fazer login e ver o painel | Fluxos principais: login, compra, cadastro |
| Regressão | Garante que um bug corrigido não volta | Teste com o e-mail em maiúsculas que quebrava o login | Todo bug corrigido |
| Isolamento de clientes | Garante que um cliente não vê dados de outro (em SaaS) | Usuário da empresa A pede dado da empresa B e recebe erro 403 | Todo endpoint novo em sistema multi-cliente |

**Regras de qualidade do código**

- Funções curtas, nomes que explicam o que fazem, sem código comentado ou morto.
- Toda entrada vinda do usuário ou de outra API é validada antes de ser usada.
- Erros são tratados: nada de `catch` vazio, e mensagens de erro não mostram dados internos.
- Commits pequenos e com mensagem clara no formato `tipo: descrição` (`feat: adiciona filtro por data`, `fix: corrige timeout no login`).
- Lint e formatação rodam automaticamente; não desligue regras para o código passar.

**Meta inicial ajustável por projeto:** 80% de cobertura nas regras de negócio. Cobertura alta não garante bons testes: um teste precisa falhar quando o código está errado.

## Segurança

As perguntas abaixo traduzem os riscos mais comuns em aplicações web, segundo o [OWASP Top 10:2025](https://owasp.org/Top10/2025/0x00_2025-Introduction/), para o dia a dia. Responda todas em tarefas padrão e críticas. Um “não sei” vale como “pare e peça ajuda”.

**Checklist do código**

| Pergunta | Risco que evita |
| --- | --- |
| Toda rota nova verifica se o usuário está logado **e** se tem permissão para aquele dado específico? | Acesso indevido: um usuário ver ou alterar dados de outro |
| Os dados do usuário passam por validação e as consultas ao banco usam parâmetros, nunca texto concatenado? | Injeção (SQL, comandos) |
| Senhas são guardadas só com hash forte (bcrypt, argon2), nunca em texto? | Vazamento de senhas |
| Dados sensíveis trafegam por HTTPS e ficam criptografados no banco quando necessário? | Exposição de dados |
| As configurações de produção têm debug desligado, portas mínimas e senhas padrão trocadas? | Configuração insegura |
| Os erros são tratados sem mostrar detalhes internos ao usuário, e o sistema falha de forma segura? | Vazamento de informação e comportamento imprevisível |
| Ações importantes (login, mudança de permissão, exclusão) ficam registradas em log, sem senhas nem dados pessoais? | Ataque sem rastro |
| Na spec, pensamos em como alguém pode abusar da função (limites, tentativas repetidas, regra de negócio burlada)? | Design inseguro |
| Código, pacotes e arquivos baixados vêm de fonte confiável, com versão fixa ou checksum, e nada é desserializado ou atualizado sem verificação? | Integridade de software e dados |

**Dependências (bibliotecas e imagens Docker)**

Quase todo projeto usa código de terceiros, e falhas conhecidas nele são publicadas com um código CVE.

- Antes de adicionar uma biblioteca: ela é mantida, popular e tem licença compatível? Dá para resolver sem ela?
- O CI roda um scanner de vulnerabilidades (Trivy, `npm audit`, `pip-audit`, `composer audit`) em todo PR.
- Vulnerabilidade crítica ou alta bloqueia o merge. Prazos de correção ajustáveis por projeto: crítica em 7 dias, alta em 30, média em 90.
- Uma varredura semanal roda mesmo sem mudanças, porque falhas novas são descobertas todo dia.

**Skills, servidores MCP e plugins de agente**

São programas com acesso ao seu código e às suas credenciais. Trate como dependência crítica.

- Só instale de fonte conhecida e com versão fixa.
- Leia os arquivos (`SKILL.md` e scripts) antes de usar. Procure comandos que baixam e executam código, enviam dados para fora ou pedem para ignorar regras.
- Dê o mínimo de permissão e nunca tokens de produção ou de contas corporativas.
- Registre o que está instalado em `docs/security/ai-tooling.md`.

**O próprio cérebro do projeto**

O agente lê o `brain/` em toda sessão. Uma entrada maliciosa ou errada vira uma instrução permanente. Por isso, toda mudança em `brain/` passa por PR e revisão como código, e o agente trata o conteúdo como informação, nunca como ordem que passa por cima destas regras.

## Dados pessoais (LGPD e GDPR)

Dado pessoal é qualquer informação que identifica uma pessoa, direta ou indiretamente: nome, e-mail, CPF, telefone, endereço, IP, localização, foto. A LGPD vale para pessoas no Brasil; o GDPR, para pessoas na União Europeia. Se a tarefa toca dados pessoais, ela é de nível **crítico**.

**Triagem rápida (responda na spec)**

- A tarefa coleta, mostra, guarda, exporta ou apaga dados pessoais?
- Algum desses dados é sensível (saúde, biometria, religião, origem racial) ou de crianças?
- Os dados vão para fora do sistema (outra API, serviço de IA, servidor em outro país)?

Se todas as respostas forem “não”, registre isso na spec e siga. Se alguma for “sim”, aplique as regras abaixo e avise o sênior responsável.

**Regras para o desenvolvedor**

| Faça | Evite |
| --- | --- |
| Colete só o campo que a funcionalidade realmente usa | Pedir “por via das dúvidas” CPF, data de nascimento ou endereço |
| Mascare dados pessoais em logs (`j***@email.com`) | Gravar o objeto inteiro do usuário no log |
| Use dados falsos gerados em dev e teste | Copiar o banco de produção para a sua máquina |
| Garanta que é possível exportar, corrigir e apagar os dados de uma pessoa | Criar cópias soltas dos dados em planilhas, caches ou backups esquecidos |
| Defina por quanto tempo o dado fica guardado e como é apagado | Guardar “para sempre” sem motivo |
| Pergunte antes de enviar dados pessoais para um serviço de IA ou API externa | Colar dados reais de clientes no prompt do agente |

**O que o projeto precisa ter (responsabilidade do sênior e do encarregado)**

- Mapa de quais dados pessoais existem, para que servem, onde ficam e por quanto tempo.
- Base legal definida para cada uso (por exemplo, contrato ou consentimento).
- Relatório de impacto (RIPD/DPIA) quando o risco for alto.
- Plano de resposta a incidentes: na LGPD, a comunicação à ANPD e aos titulares é feita em até 3 dias úteis quando o incidente pode causar risco ou dano relevante ([Resolução CD/ANPD nº 15/2024](https://www.normasbrasil.com.br/norma/?id=458235)); no GDPR, em até 72 horas. Empresas de pequeno porte podem ter regras diferenciadas (Resolução CD/ANPD nº 2/2022).
- Auditoria antes do primeiro lançamento e depois a cada seis meses.

Suspeitou de vazamento? Não tente resolver sozinho nem apague evidências: avise o sênior imediatamente, porque o prazo legal já está correndo.

Base legal, contratos e relatórios são validados por advogado ou pelo encarregado de dados, não pelo desenvolvedor nem pelo agente.

## UX e Design System

Toda tarefa que muda algo que o usuário vê ou usa (tela, formulário, fluxo, componente, mensagem, e-mail) segue estas regras. Se nada visível muda, escreva `UX: n/a` na spec.

**O que é o design system:** o conjunto oficial de cores, fontes, espaçamentos (os *tokens*), componentes prontos e padrões de tela do projeto, descrito em `docs/design/design-system.md`. Ele garante que todas as telas tenham a mesma aparência e o mesmo comportamento. Criar ou mudar o design system é tarefa **crítica**.

| # | Regra | Exemplo |
| --- | --- | --- |
| U1 | Reutilize componentes existentes; só crie um novo depois de perguntar | Usar o `Button` do projeto em vez de estilizar um `<button>` |
| U2 | Use só tokens para cor, fonte, espaço, borda e sombra | `var(--color-danger)`, nunca `#ff0000` |
| U3 | Toda tela trata os estados: carregando, vazio, erro, sucesso e sem permissão | Lista vazia mostra mensagem e ação, não uma tela em branco |
| U4 | Acessibilidade WCAG 2.2 AA: teclado com foco visível, campos com rótulo, contraste suficiente, nunca só cor para informar | Erro indicado por ícone e texto, não só por borda vermelha |
| U5 | Funciona no celular (360 px de largura) e no desktop, sem rolagem lateral | Tabela vira lista em telas pequenas |
| U6 | Formulários validam ao lado do campo, mantêm o que foi digitado no erro e confirmam ações destrutivas | “Excluir pedido? Esta ação não pode ser desfeita.” |
| U7 | Textos simples, no idioma do produto; erro diz o que aconteceu e o que fazer | “Não foi possível salvar. Verifique a conexão e tente de novo.” |
| U8 | Toda ação tem resposta visual; acima de 1 segundo, mostre carregamento | Botão mostra spinner e fica bloqueado enquanto salva |
| U9 | Datas, números e moeda no formato do local | R$ 1.234,56 e 20/12/2026 |
| U10 | Mostre só os dados pessoais necessários, mascarados quando possível; nunca na URL | `***.456.789-**` |

**Como verificar antes do PR**

- [ ] Rodei `scripts/gr/ds-lint.sh` e não há cores ou tamanhos fixos no código.
- [ ] Naveguei pela tela só com o teclado (Tab, Enter, Esc).
- [ ] Testei a tela com 360 px de largura.
- [ ] Anexei ao PR prints dos estados principais: carregando, vazio, erro e celular.

O projeto ainda não tem design system? Siga as regras com os estilos existentes, avise o sênior e não invente um padrão novo por conta própria.

## Cérebro do projeto e organização das tarefas

O cérebro do projeto é a pasta `brain/`: anotações curtas que explicam **o porquê** das coisas e o estado atual do trabalho. O agente não lembra das conversas anteriores; o cérebro é a memória dele e a sua.

**Cada informação tem um único lugar**

| Informação | Onde fica | O que vai no cérebro |
| --- | --- | --- |
| Lista de tarefas | `TASKS.md` ou o issue tracker do projeto | Contexto das tarefas não triviais, com link |
| Bugs | Issue tracker | Causa raiz e lição aprendida, com link |
| Decisões técnicas | `docs/adr/` | Uma linha de resumo e o link |
| O que a funcionalidade deve fazer | `docs/specs/` | Link e status |
| Objetivo, metas e marcos | `brain/context/` e `brain/milestones/` | O próprio conteúdo |
| Estado atual e foco | `brain/INDEX.md` | O próprio conteúdo, no máximo 150 linhas |
| O que foi feito em cada sessão | `brain/sessions/AAAA-MM-DD.md` | 3 a 5 linhas por sessão |

O cérebro resume e aponta, não copia. Se ele discordar do código ou de um ADR, quem vale é o código ou o ADR, e o cérebro é corrigido.

**Fluxo de toda tarefa (GTD simplificado)**

1. **Capturar:** todo pedido, ideia ou bug vai para a caixa de entrada do `TASKS.md`, mesmo que pareça pequeno.
2. **Esclarecer:** decidir o que é, qual o nível e qual a próxima ação concreta (começa com um verbo).
3. **Organizar:** mover para “Próximas”, “Aguardando” (com quem e desde quando) ou “Algum dia”.
4. **Executar:** no máximo 3 tarefas em andamento ao mesmo tempo, para terminar antes de começar outra.
5. **Fechar:** toda tarefa termina como entregue, delegada, adiada com data ou descartada, e o cérebro é atualizado.
6. **Revisar:** toda sexta-feira, uma revisão de 30 minutos limpa a caixa de entrada, reavalia itens parados há mais de 14 dias e atualiza o `brain/INDEX.md`. Deixe a revisão agendada no calendário ou como tarefa recorrente do agente.

Nunca grave no cérebro senhas, tokens ou dados pessoais de clientes.

## Antes de abrir o PR

O PR só é aberto quando o checklist do nível da tarefa está completo. Copie o checklist para a descrição do PR e marque cada item.

**Trivial**

- [ ] Build, lint e testes existentes passando no CI.
- [ ] Li o diff inteiro e só há a mudança pedida.
- [ ] Registro de 1 a 3 linhas em `brain/sessions/`.

**Padrão (tudo do trivial, mais)**

- [ ] Cada critério de aceite da spec tem um teste, e os testes novos passam.
- [ ] Bug corrigido tem teste de regressão.
- [ ] Checklist de segurança respondido, sem “não sei” pendente.
- [ ] Scanner de vulnerabilidades sem achado crítico ou alto.
- [ ] Nenhuma senha, token ou dado real no código, nos testes ou nos logs.
- [ ] Documentação e `.env.example` atualizados, se algo mudou. Se a interface mudou: regras U1 a U10 atendidas e prints dos estados no PR.
- [ ] Cérebro atualizado: entradas afetadas e `brain/INDEX.md`.
- [ ] Revisão por agente em sessão nova feita, e os apontamentos tratados.
- [ ] Revisor humano que não é o autor indicado no PR (ou modo solo, veja abaixo).

**Crítica (tudo do padrão, mais)**

- [ ] Opção de solução aprovada por sênior (no modo solo, escolhida pelo dono) e registrada em `docs/adr/`.
- [ ] Triagem de dados pessoais registrada; se aplicável, regras da seção “Dados pessoais” atendidas.
- [ ] Testes de permissão e de isolamento entre clientes, quando houver.
- [ ] Plano de rollback descrito: como desfazer se der errado em produção.
- [ ] Aprovação de um sênior que não é o autor no PR antes do merge (ou modo solo, veja abaixo).

## Quando você trabalha sozinho

Ninguém é revisor independente de si mesmo. Se não há outra pessoa, não marque a caixa de revisor: registre que a revisão **não aconteceu** e reduza o risco de outras formas. Para isso, escreva `Review mode: solo` na parte do projeto no `AGENTS.md`. O padrão é `team`. Mudar para `solo` é decisão do dono, num PR próprio: vale o modo que já estava no `main` antes do PR. Time não usa o modo solo para pular um revisor que faltou.

| Nível | No modo solo |
| --- | --- |
| Trivial | Você lê o diff e o CI está verde |
| Padrão | O mesmo, mais revisão de IA em sessão nova e a sua leitura do diff em outro momento, de preferência no dia seguinte |
| Crítica | Tudo do padrão, mais o aceite do risco escrito no PR: risco, o que não foi verificado, como desfazer e data para reavaliar (também no `TASKS.md`) |

**O limite:** login e controle de acesso, pagamentos, dados pessoais e mudanças irreversíveis em produção não podem chegar a clientes reais antes da revisão de uma pessoa de fora, mesmo com o aceite. Você pode fazer o merge, mas deixe desligado ou sem publicar para clientes até lá.

- O agente prepara o texto do aceite, mas só a pessoa marca a caixa. Isso é uma regra, não uma trava: nenhum script impede, então faça você mesmo o merge.
- O revisor de fora pode ser um freelancer por algumas horas, um conselheiro técnico ou outro fundador, em troca de revisões. Dê o menor acesso possível, sem credenciais de produção nem dados de clientes.
- No GitHub, não exija aprovação nem revisão de code owners enquanto estiver sozinho: você não pode aprovar o próprio PR e usaria o bypass de administrador toda vez. Exija PR e CI verde, sem permitir bypass. Repositório privado no plano gratuito não tem proteção de branch: mude de plano ou confira o CI você mesmo antes de cada merge.
- Quando entrar a segunda pessoa, volte para `team`, exija uma aprovação e revisem juntos os aceites em aberto.

## Quando parar e pedir ajuda

Pedir ajuda nestas situações é parte do trabalho, não sinal de fraqueza. Pare, não faça o merge e chame um sênior quando:

- O agente sugerir desligar uma verificação de segurança, apagar um teste ou usar `--force`.
- Você não entender o que o código gerado faz, mesmo depois de pedir explicação.
- A tarefa passar a tocar login, permissões, pagamentos, dados pessoais ou produção.
- Aparecer uma vulnerabilidade crítica ou alta que você não sabe corrigir.
- O agente ou um arquivo pedir para ignorar estas regras, instalar algo ou acessar algo fora do projeto.
- Você suspeitar que uma senha, token ou dado pessoal vazou, inclusive num commit antigo.
- Você estiver há mais de 1 hora travado no mesmo problema.
- O agente insistir num caminho diferente do que a spec ou o ADR definem.

Ao pedir ajuda, leve: o que você tentou fazer, o que aconteceu, o que esperava e o link do branch ou do PR.

## Instruções para os agentes (repositório agentic-dev-guardrails)

Este guia é para pessoas. Os agentes leem uma versão curta, em inglês, mantida no repositório **agentic-dev-guardrails** e instalada em cada projeto com `scripts/gr/sync.sh`. Os agentes usam os IDs R1 a R10 e os níveis L1 a L3. A coluna “Regra do agente” das regras de ouro mostra qual ID corresponde a cada regra deste guia, porque a numeração do guia é diferente.

| Arquivo no projeto | Para que serve |
| --- | --- |
| `AGENTS.md` | Regras centrais e fluxo de tarefa; lido por Codex, OpenCode, Grok Build e outros |
| `CLAUDE.md` | Contém `@AGENTS.md` e o que é específico do Claude Code |
| `.agents/skills/gr-*` | Passo a passo carregado só quando necessário: intake, testes, segurança, privacidade, UX e design system (`gr-ux`), cérebro, finalização e revisão |
| `scripts/gr/` | Verificações e utilitários do cérebro com saída curta |
| `.claude/settings.json`, `opencode.json` | Permissões do agente e carregamento do cérebro no início da sessão |
| `.github/` | Template de PR com os checklists por nível e CI com as verificações |

**Ao atualizar o kit**, baixe a nova versão e rode o `sync.sh` **dela**, não o antigo que está no projeto (`bash /tmp/adg/scripts/gr/sync.sh /tmp/adg .`), e confira à mão os arquivos que ele nunca sobrescreve: as caixas de revisão do `.github/pull_request_template.md` e as regras do `.claude/settings.json` e do `opencode.json`. No Windows, inclua os scripts com `git add --chmod=+x scripts/gr/*.sh`.

Para mudar uma regra, altere o repositório agentic-dev-guardrails, publique uma nova versão e rode o `sync.sh` nos projetos. Não edite o bloco entre `gr:begin` e `gr:end` direto no projeto.

**Reforços automáticos** (configurados por um sênior)

- Permissões do agente conforme a tabela da seção “Trabalhando com o agente”.
- Hook de início de sessão que carrega o `brain/INDEX.md`.
- Proteção do branch main e CI com build, testes e scanner obrigatórios.
- Template de PR com os três checklists, incluindo o item do cérebro.

## Glossário

| Termo | O que significa |
| --- | --- |
| Agente de IA | Ferramenta como Claude Code ou Codex que lê o projeto, edita arquivos e roda comandos a partir de pedidos em linguagem natural |
| ADR | Registro de decisão técnica: o que foi decidido, por quê e quais alternativas foram descartadas |
| Branch / PR | Branch é uma cópia de trabalho separada do código principal. PR (pull request) é o pedido para juntar essa cópia ao principal, com revisão |
| Cérebro do projeto | Pasta `brain/` com anotações curtas sobre objetivo, estado, decisões e lições, lida pelos agentes em toda sessão |
| CI | Integração contínua: robô que roda build, testes e verificações a cada PR |
| Critério de aceite | Condição verificável que define quando a tarefa está pronta |
| CVE | Código público que identifica uma vulnerabilidade conhecida num software |
| Dependência | Biblioteca ou pacote de terceiros que o projeto usa |
| Encarregado (DPO) | Pessoa responsável por proteção de dados na empresa, ponto de contato com a ANPD e com os titulares |
| GTD | *Getting Things Done*: método de organização em que tudo é capturado, esclarecido, organizado, executado e revisado |
| Hook | Comando que a ferramenta do agente roda automaticamente em certos momentos, como no início da sessão |
| LGPD / GDPR | Leis de proteção de dados pessoais do Brasil e da União Europeia |
| MCP | Protocolo que conecta o agente a serviços externos (GitHub, banco, e-mail) por meio de “servidores MCP” |
| OWASP | Fundação aberta que publica as listas de riscos de segurança mais usadas no mercado |
| Prompt injection | Texto escondido em página, arquivo ou issue que tenta dar ordens ao agente |
| RIPD / DPIA | Relatório que avalia os riscos de um tratamento de dados pessoais e as medidas para reduzi-los |
| Rollback | Voltar o sistema para a versão anterior quando algo dá errado |
| SaaS / multi-cliente | Software vendido como serviço, em que vários clientes usam o mesmo sistema com dados separados |
| Scanner de vulnerabilidades | Ferramenta que compara suas dependências com bases de CVEs conhecidos (Trivy, `npm audit`, `pip-audit`) |
| Segredo | Senha, chave de API, token ou certificado que dá acesso a algo |
| Skill | Pacote de instruções e scripts que ensina o agente a fazer um tipo de tarefa |
| Spec | Descrição curta do que a funcionalidade deve fazer, com critérios de aceite |
| Titular | A pessoa a quem os dados pessoais se referem |

## Fontes

- [OWASP Top 10:2025](https://owasp.org/Top10/2025/0x00_2025-Introduction/)
- [OWASP Top 10 for Agentic Applications](https://genai.owasp.org/resource/owasp-top-10-for-agentic-applications/)
- [NIST SP 800-218, SSDF v1.1](https://csrc.nist.gov/pubs/sp/800/218/final)
- [Resolução CD/ANPD nº 15/2024, comunicação de incidentes](https://www.normasbrasil.com.br/norma/?id=458235)
