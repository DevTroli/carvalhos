#!/usr/bin/env bash
# Cria labels, milestones e issues do backlog do Carvalhos Hub.
# Requer o GitHub CLI autenticado (gh auth login). Rode UMA vez na raiz do repositório.
set -euo pipefail

label() { gh label create "$1" --color "$2" --description "$3" --force >/dev/null; }
milestone() { gh api repos/{owner}/{repo}/milestones -f title="$1" -f due_on="$2" -f description="$3" >/dev/null; }
issue() { local corpo; corpo="$(cat)"; gh issue create --title "$1" --milestone "$2" --label "$3" --body "$corpo"; }

label feature 1B6B4A 'Funcionalidade para o usuario'
label tech 5C6B64 'Trabalho tecnico'
label decisao C8962E 'Precisa de decisao do dono'
label contingencia B3261E 'Plano B se algo atrasar'
label P0 B3261E 'Bloqueia o Product Goal'
label P1 B26A00 'Importante'
label P2 1F5FA8 'Desejavel'
label sprint-1 EEF2F0 '30/11 a 06/12'
label sprint-2 EEF2F0 '07/12 a 13/12'
label sprint-3 EEF2F0 '14/12 a 20/12'
label estabilizacao EEF2F0 '21/12 a 22/12'

milestone 'M0 Fundacao' 2026-12-04T23:59:59Z 'Base tecnica, perfis, design system, filas e CI'
milestone 'M1 Mercado Livre' 2026-12-09T23:59:59Z 'Conta conectada, notificacoes, anuncios e pedidos sincronizados'
milestone 'M2 Vendas' 2026-12-11T23:59:59Z 'Tela principal: vendas do dia, semana e mes'
milestone 'M3 Anuncios' 2026-12-16T23:59:59Z 'Desempenho e ranking dos anuncios'
milestone 'M4 Estoque' 2026-12-18T23:59:59Z 'Full x proprio, cobertura e reposicao'
milestone 'M5 Estabilizacao' 2026-12-22T23:59:59Z 'Hardening, guia de uso e entrega final'

issue 'Ambientes, backup e CI' 'M0 Fundacao' 'tech,P0,sprint-1' <<'EOF'
**História:** Como dono da loja, quero ambiente de teste e backup, para que mudanças não derrubem a operação.

**Critérios de aceite**
- Dado um PR aberto, quando o CI roda, então testes e `check --deploy` executam e o merge é bloqueado se falharem.
- Dado o Postgres de produção, quando o backup roda, então existe um dump restaurável, testado uma vez em staging.

**Tarefas:** ambiente staging no Railway com Postgres próprio; GitHub Actions; procedimento de backup e restauração em docs/OPERACAO.md; rota /saude/ retornando 200.
EOF

issue 'Remover Supabase e migrar a Equipe para o Postgres' 'M0 Fundacao' 'tech,P0,sprint-1' <<'EOF'
**História:** Como mantenedor, quero um único banco, para reduzir custo e pontos de falha.

**Critérios de aceite**
- Dado o site em produção, quando Quem Somos abre, então a equipe vem do Postgres.
- Dado o código, então não há import de supabase nem variáveis SUPABASE_*.

**Tarefas:** model MembroEquipe e data migration copiando os integrantes; edição pelo Django admin; remover supabase_client, rotas, dependência e testes antigos; atualizar README.
EOF

issue 'Perfis Dono e Equipe' 'M0 Fundacao' 'feature,P0,sprint-1' <<'EOF'
**História:** Como dono, quero dois perfis (Dono e Equipe), para que as 4 pessoas façam o trabalho diário sem mexer em configurações sensíveis.

**Critérios de aceite**
- Dado um usuário da Equipe, quando acessa Vendas, Anúncios, Estoque e Custos, então vê e edita normalmente.
- Dado um usuário da Equipe, quando acessa Configurações ou Usuários, então recebe 403 com mensagem clara.
- Dado o Dono, então gerencia usuários e a conexão com o Mercado Livre.

**Tarefas:** Grupos do Django (Dono, Equipe) criados por migração; decorator único de permissão; testes de acesso por perfil; convite de usuário pelo Dono.
EOF

issue 'Design system base e layout com barra lateral' 'M0 Fundacao' 'tech,P0,sprint-1' <<'EOF'
**História:** Como usuário da equipe, quero uma interface consistente e profissional, para localizar tudo rápido no dia a dia.

**Critérios de aceite**
- Dado qualquer tela, então usa os tokens de docs/DESIGN.md (cores, tipografia, espaçamento).
- Dado 360 px e 1280 px, então a navegação funciona (barra lateral no desktop, barra inferior no celular).
- Dado teclado, então todo o menu é navegável com foco visível.

**Tarefas:** CSS com tokens; base.html; componentes KPI, seletor de período, tabela, selo, estados vazio/erro/carregando; Inter local; HTMX e Chart.js servidos pelo WhiteNoise.
EOF

issue 'Worker de tarefas, Sentry e rota de saúde' 'M0 Fundacao' 'tech,P0,sprint-1' <<'EOF'
**História:** Como mantenedor, quero tarefas em segundo plano e monitoramento de erros, para sincronizar dados sem travar o site e saber quando algo falha.

**Critérios de aceite**
- Dado um serviço worker no Railway, quando uma tarefa é enfileirada, então ela executa e o resultado fica registrado.
- Dado um erro não tratado, então ele aparece no Sentry sem expor segredos.

**Tarefas:** django-q2 com broker ORM; serviço qcluster no Railway; agendamento de exemplo; Sentry com DSN em variável.
EOF

issue 'Conectar a conta do Mercado Livre (OAuth)' 'M1 Mercado Livre' 'feature,P0,sprint-1' <<'EOF'
**História:** Como dono, quero conectar a conta da loja ao sistema, para que vendas e anúncios apareçam sem digitação.

**Critérios de aceite**
- Dado o Dono em Configurações, quando clica em Conectar, então autoriza no Mercado Livre e volta ao sistema com status Conectado.
- Dado o token vencendo, então é renovado sozinho; se falhar, o Dono vê um aviso para reconectar.
- Dado o banco, então tokens ficam criptografados.

**Pré-requisito:** o dono da conta cria a aplicação no portal de desenvolvedores (App ID, Client Secret, URL de retorno). Variáveis: ML_CLIENT_ID, ML_CLIENT_SECRET, ML_REDIRECT_URI, FIELD_ENCRYPTION_KEY.
EOF

issue 'Receber notificações do Mercado Livre (webhook)' 'M1 Mercado Livre' 'feature,P0,sprint-2' <<'EOF'
**História:** Como equipe, quero que vendas e mudanças cheguem sozinhas, para ver os números atualizados sem apertar nada.

**Critérios de aceite**
- Dado uma notificação, quando chega ao endpoint, então é gravada, enfileirada e respondida com 200 em menos de 500 ms.
- Dado a mesma notificação repetida, então o processamento é idempotente.
- Dado um tópico desconhecido, então é registrado e ignorado sem erro.

**Tarefas:** endpoint público; modelo EventoML; tarefa de processamento; testes de duplicidade; tópicos de pedidos e itens.
EOF

issue 'Sincronizar anúncios' 'M1 Mercado Livre' 'feature,P0,sprint-2' <<'EOF'
**História:** Como equipe, quero ver todos os anúncios da loja no sistema, para acompanhar preço, status e estoque em um só lugar.

**Critérios de aceite**
- Dado a conta conectada, quando a sincronização roda, então todos os anúncios ativos e pausados aparecem com título, preço, status, foto e estoque.
- Dado uma alteração no ML, então o sistema reflete em até 15 minutos.
- Dado falha da API, então mostra 'Atualizado há X' e não apaga dados.

**Tarefas:** modelo AnuncioML; sincronização inicial e incremental; vínculo opcional com Produto; leitura em lotes.
EOF

issue 'Importar e manter pedidos' 'M1 Mercado Livre' 'feature,P0,sprint-2' <<'EOF'
**História:** Como equipe, quero os pedidos da loja no sistema, para analisar as vendas por dia, semana e mês.

**Critérios de aceite**
- Dado a conta conectada, quando a carga inicial roda, então os pedidos dos últimos 90 dias são importados sem duplicar.
- Dado um novo pedido ou cancelamento, então o sistema atualiza via notificação.
- Dado um pedido cancelado, então não conta no faturamento.

**Tarefas:** modelos PedidoML e ItemPedidoML; carga inicial paginada; atualização incremental; testes de cancelamento e reprocessamento.
EOF

issue 'Tela Vendas: hoje, 7 dias e mês' 'M2 Vendas' 'feature,P0,sprint-2' <<'EOF'
**História:** Como pessoa da equipe, quero abrir o sistema e ver quanto vendemos hoje, na semana e no mês, para saber como está o dia.

**Critérios de aceite**
- Dado o seletor de período, quando escolho Hoje, 7 dias ou Mês, então faturamento, pedidos, ticket médio e unidades atualizam sem recarregar a página.
- Dado cada KPI, então mostra a variação em relação ao período anterior.
- Dado o gráfico, então mostra as vendas por dia do período e tem tabela alternativa.
- Dado a tela inicial, então é esta (login leva direto a Vendas).

**Tarefas:** services de métricas com testes; view e partial HTMX; gráfico de barras; estados vazio e erro.
EOF

issue 'Vendas em calendário' 'M2 Vendas' 'feature,P1,sprint-2' <<'EOF'
**História:** Como pessoa da equipe, quero ver o mês em calendário, para identificar rapidamente os melhores e piores dias.

**Critérios de aceite**
- Dado o mês, então cada dia mostra o valor em R$ e uma intensidade de cor em 5 níveis.
- Dado um dia, quando clico, então vejo os pedidos daquele dia.
- Dado leitor de tela, então cada célula tem texto com data e valor.

**Tarefas:** alternância Lista | Calendário; navegação mês a mês; detalhe do dia.
EOF

issue 'Visitas e conversão por anúncio' 'M3 Anuncios' 'feature,P0,sprint-2' <<'EOF'
**História:** Como equipe, quero saber quantas pessoas viram cada anúncio e quantas compraram, para entender o que funciona.

**Critérios de aceite**
- Dado um anúncio e um período, então o sistema mostra visitas, vendas e conversão (vendas ÷ visitas).
- Dado visitas zero, então a conversão aparece como traço, sem erro de divisão.
- Dado o limite de janela da API, então o sistema consulta em partes e guarda o histórico diário.

**Tarefas:** coleta diária agendada; modelo VisitaDia; services de conversão com testes.
EOF

issue 'Ranking: mais e menos vendidos' 'M3 Anuncios' 'feature,P0,sprint-3' <<'EOF'
**História:** Como dono, quero um ranking dos anúncios, para decidir o que vale investir em novas entradas de produto.

**Critérios de aceite**
- Dado o período, então posso ordenar por receita, unidades, conversão e tendência.
- Dado as abas Mais vendem, Menos vendem e Muita visita pouca venda, então cada uma lista os anúncios correspondentes.
- Dado cada linha, então mostra mini gráfico de tendência e estoque.

**Tarefas:** view com filtros HTMX; barras de ranking; exportação do ranking em CSV.
EOF

issue 'Sinal de ação e custo do produto' 'M3 Anuncios' 'feature,P1,sprint-3' <<'EOF'
**História:** Como dono, quero um sinal simples por anúncio (Investir, Manter, Revisar, Repensar), para decidir sem analisar planilha.

**Critérios de aceite**
- Dado o custo do produto cadastrado, então o sistema calcula quanto sobra por venda.
- Dado as regras iniciais (Investir: conversão acima da mediana, sobra acima de 15% e vendas em alta; Revisar: muitas visitas e conversão baixa; Repensar: poucas visitas e poucas vendas por 60 dias), então o sinal é calculado e a regra aparece ao clicar.
- Dado o limiar, então o Dono pode ajustá-lo em Configurações.

**Tarefas:** campo de custo por anúncio; services com testes por regra; tela de configuração dos limiares.
EOF

issue 'Estoque Full x próprio com cobertura em dias' 'M4 Estoque' 'feature,P0,sprint-3' <<'EOF'
**História:** Como equipe, quero ver o estoque do Full e o próprio lado a lado, para saber o que repor e quando.

**Critérios de aceite**
- Dado um produto, então vejo estoque Full, próprio e total.
- Dado a média diária de vendas dos últimos 30 dias, então a cobertura em dias é mostrada e o selo muda para Baixo abaixo do limite configurado.
- Dado o Full, então aparece o aviso de que o estoque é controlado pelo Mercado Livre e não é editável aqui.

**Atenção:** conferir na documentação se a separação Full/próprio por anúncio está disponível para o Brasil. Se não estiver, o estoque próprio é digitado e o Full é lido do que a API informar.
EOF

issue 'Entrada de carregamento e alertas de reposição' 'M4 Estoque' 'feature,P1,sprint-3' <<'EOF'
**História:** Como equipe, quero registrar a chegada de mercadoria em lote e ser avisada do que está acabando, para agir antes de faltar.

**Critérios de aceite**
- Dado a tela de entrada existente, então ela segue funcionando com o novo layout (tabela editável e CSV).
- Dado um produto abaixo do limite, então aparece em Precisa de atenção na tela de Vendas.
- Dado uma entrada, então fica registrado quem lançou e quando.

**Tarefas:** adaptar a tela ao design system; bloco de atenção; teste de transação.
EOF

issue 'Hardening de produção' 'M5 Estabilizacao' 'tech,P0,estabilizacao' <<'EOF'
**História:** Como dono, quero o sistema seguro e estável, para confiar nele no dia a dia.

**Critérios de aceite**
- Dado `check --deploy`, então não há avisos pendentes.
- Dado tentativas repetidas de login, então há limite de tentativas.
- Dado o backup, então uma restauração foi testada em staging.

**Tarefas:** HSTS e redirect HTTPS; limite de tentativas de login; revisão de permissões; teste de restauração; revisão de logs sem dados pessoais.
EOF

issue 'Guia de uso de uma página para a equipe' 'M5 Estabilizacao' 'feature,P1,estabilizacao' <<'EOF'
**História:** Como pessoa da equipe, quero um guia curto, para aprender o sistema em 10 minutos.

**Critérios de aceite**
- Dado o guia, então explica Vendas, Anúncios, Estoque e como registrar uma entrada, com capturas de tela.
- Dado o menu, então há um link Ajuda que abre o guia.
EOF

issue 'Decisão: área pública e checkout interno' 'M5 Estabilizacao' 'decisao,P1,sprint-3' <<'EOF'
**Contexto:** as vendas reais acontecem no Mercado Livre. O site tem Comprar e Meus Pedidos internos.

**Proposta:** Home institucional, vitrine com link para cada anúncio no ML e remoção do checkout interno e das contas de cliente.

**Critérios de aceite**
- Dado a decisão do dono, então a área pública reflete a proposta aprovada.
- Dado a remoção, então pedidos internos antigos são preservados (somente leitura) ou exportados.
EOF

issue 'Contingência: importar relatório de vendas do Mercado Livre' 'M1 Mercado Livre' 'contingencia,P1,sprint-2' <<'EOF'
**Quando usar:** se a aplicação do Mercado Livre atrasar e as vendas não chegarem por API.

**História:** Como equipe, quero importar o relatório de vendas exportado do Mercado Livre, para ter a tela de Vendas funcionando mesmo sem a API.

**Critérios de aceite**
- Dado um arquivo CSV ou XLSX de vendas, quando envio, então os pedidos são importados sem duplicar e a tela de Vendas é preenchida.
- Dado uma linha inválida, então o sistema informa a linha e não importa o arquivo pela metade.
EOF

echo 'Backlog criado: 6 milestones e 19 issues.'
