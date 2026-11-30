# Carvalhos Hub: guia para o Codex

## Produto
Cliente real: loja Carvalhos (vendedora no Mercado Livre, CNPJ, estoque no Full e estoque próprio). Quatro pessoas da equipe usam o sistema e todas fazem de tudo: estoque, pedidos, vendas, pós-venda.

**Product Goal (até 22/12/2026):** ao abrir o sistema, qualquer pessoa da equipe vê em menos de 1 minuto quanto a loja vendeu hoje, na semana e no mês, quais anúncios merecem investimento e o que precisa ser reposto.

Telas principais, em ordem de prioridade:
1. Vendas (Hoje | 7 dias | Mês) com visão em calendário.
2. Anúncios: ranking dos que mais e menos vendem e sinal de ação.
3. Estoque: Full x próprio, com cobertura em dias.

Os dados começam do zero na plataforma. Vendas, pedidos, visitas e anúncios vêm da API do Mercado Livre. Custos e estoque próprio são digitados.

Fora do escopo agora: pós-venda (perguntas e mensagens), projeção de vendas, chatbot, escrita na API (alterar preço ou estoque no ML).

## Decisões aprovadas em 30/11/2026
- Área pública institucional e vitrine com compra no Mercado Livre; checkout interno e cadastro de clientes serão descontinuados.
- Dados legados são fictícios e descartáveis. Não importar nem exigir backup desses registros; proteger os dados reais desde o início da nova operação.
- Resultado financeiro deve considerar produto, tarifas, impostos, frete, embalagem e despesas operacionais, sem duplicar deduções. Distinguir valores conhecidos, estimados e pendentes; nunca tratar custo ausente como zero.
- Estoque centralizado por produto/variação, com Full, próprio e movimentações claramente separados. Aplicar IHC: origem visível, ações inequívocas, prevenção de erro e confirmação de movimentações.
- API do Mercado Livre é o caminho principal; importação de relatório é contingência quando a conexão não estiver disponível.

## Estado atual
Django 6.1 no ar em https://carvalhos.up.railway.app (Railway + Postgres). Já existem: login e cadastro, produtos (model `Servico`, rótulo Produto), pedidos internos, custos fixo e variável, entrada de estoque em lote (tela e CSV), relatórios, exportação Excel e 26 testes. O Supabase só guarda a equipe e será removido.

## Stack decidida
- Python 3.13, Django 6.1, Postgres do Railway como único banco.
- Remover o Supabase: migrar `integrantes` para um model Django, apagar `supabase_client.py`, a dependência e as variáveis `SUPABASE_*`.
- Fila e agendamentos: django-q2 com broker ORM (sem Redis). Serviço worker no Railway: `python manage.py qcluster`.
- Interface: templates Django + HTMX + Chart.js, sem etapa de build. Siga `docs/DESIGN.md`.
- Tokens do Mercado Livre criptografados em repouso (Fernet; chave em `FIELD_ENCRYPTION_KEY`).
- Erros em Sentry (DSN em variável). Estáticos com WhiteNoise. Servidor gunicorn.

## Regras que não podem ser quebradas
1. A implantação atual contém apenas dados de teste; a nova operação receberá usuários e dados reais. Nunca commitar na `main`. Um PR por história, com testes passando.
2. Migrações retrocompatíveis (adicionar antes de remover). Não renomear tabelas agora: `Servico` continua no banco; mude só rótulos e URLs.
3. Após o início da operação real, todo PR com migração avisa no corpo que é preciso tirar backup do Postgres antes do merge.
4. Segredos só em variáveis de ambiente. Nunca em código, issue, log ou captura de tela.
5. Webhook do Mercado Livre: validar, gravar o evento, enfileirar e responder 200 em menos de 500 ms. Processar fora da requisição e de forma idempotente.
6. Sincronização com o Mercado Livre é somente leitura nesta fase.
7. Dinheiro sempre em `Decimal`. Fuso `America/Sao_Paulo`. Formato `R$ 1.234,56` e datas `dd/mm/aaaa`.
8. Acessibilidade WCAG 2.2 AA e textos em português simples.
9. Regras de negócio (métricas, ranking, cobertura de estoque) ficam em `app/services/` com testes unitários.

## Definição de pronto
Critérios de aceite da issue atendidos; testes novos e existentes passando; `python manage.py check --deploy` sem avisos novos; sem segredos no diff; telas conferidas em 360 px e 1280 px; PR descreve migração, variáveis novas e como testar.

## Comandos
- `python manage.py test`
- `python manage.py check --deploy`
- `python manage.py qcluster` (worker)
- `python manage.py seed_demo` (somente desenvolvimento)

## Mercado Livre (referências)
Portal: https://developers.mercadolivre.com.br. Recursos usados: itens e busca, pedidos, visitas, notificações (webhooks) e Full (inventory). O estoque do Full é gerenciado pelo ML e não é editável pela API. Conferir na documentação os limites de janela de datas das visitas e se o estoque separado Full/próprio por anúncio vale para o Brasil.

## Como trabalhar
Pegue as issues do milestone aberto, na ordem de prioridade (P0, P1, P2). Leia `docs/DESIGN.md` antes de mexer em qualquer tela. Em caso de dúvida de produto, registre a pergunta no PR em vez de supor.
