# Operação do Carvalhos Hub

## Preparar o ambiente

Use Python 3.13 (definido em `.python-version`). Crie e ative `.venv`, instale
`pip install -r requirements.lock`, copie `.env.example` para `.env` e execute
`python manage.py migrate`. Para desenvolvimento local use `DEBUG=1` e
`python manage.py runserver`. Não use `seed_demo` em ambientes com dados reais.

`requirements.txt` declara dependências; `requirements.lock` fixa as versões
validadas. Atualize ambos ao mudar dependências, execute os testes e revise o diff.

## Validação antes do merge

O workflow `CI` executa em PRs: migrações, testes com Postgres 17, coleta de
estáticos e `check --deploy --fail-level WARNING`, usando Python 3.13.
Configure a proteção de `main` para exigir o check `Django / Postgres` e PR.
O arquivo de workflow sozinho não ativa a proteção da branch.

Localmente:

```bash
python manage.py makemigrations --check --dry-run
python manage.py test --noinput
python manage.py collectstatic --noinput
DEBUG=0 python manage.py check --deploy --fail-level WARNING
```

O último comando exige `SECRET_KEY` forte no ambiente ou `.env`. Não coloque
segredos em argumentos compartilhados, logs ou capturas de tela.

## Homologação e produção

Projeto Railway: `CARVALHOS`. Homologação deve ter Postgres próprio, `SECRET_KEY`
própria e domínio próprio; nunca apontar para o banco de produção. Configurar
`DATABASE_URL` pela referência ao Postgres do mesmo ambiente. Antes de publicar,
conferir `DEBUG=0`, `ALLOWED_HOSTS`, `CSRF_TRUSTED_ORIGINS` e armazenamento de mídia.
O domínio de `RAILWAY_PUBLIC_DOMAIN` é incluído automaticamente.

Configure a sonda em `/saude/`. Ela consulta o banco e retorna 200 quando pronto,
503 quando indisponível, sem detalhes da conexão. Aceita GET/HEAD, não usa APIs
externas e não deve ser armazenada em cache. A sonda não verifica migrações nem
o worker; esses precisam de verificações separadas quando forem implantados.

HTTPS é obrigatório fora do desenvolvimento. HSTS começa em 3600 segundos;
aumente `SECURE_HSTS_SECONDS` após validar o domínio. A política inclui subdomínios
e o sinalizador preload, mas não cadastra o domínio na lista dos navegadores.
Use apenas domínio cujo site e subdomínios sejam exclusivamente HTTPS.
O proxy deve controlar
`X-Forwarded-Proto`; não exponha diretamente o Gunicorn à internet.
Referência: [SecurityMiddleware do Django](https://docs.djangoproject.com/en/6.1/ref/middleware/).

## Dados e recuperação

Decisão de 30/11/2026: os dados legados são fictícios; não há necessidade de
exportá-los ou restaurá-los. Isso não autoriza apagar o ambiente automaticamente.

Antes da primeira sincronização real, habilite backup do Postgres e teste uma
restauração em banco isolado. Use `pg_dump --format=custom` com conexão fornecida
por ambiente protegido; armazene o dump fora do Git. Restaure com `pg_restore`
em banco vazio de homologação, execute migrações e confira contagens e fluxos.
Nunca use produção como destino do ensaio. Registre data, origem, destino e
resultado sem credenciais. Este procedimento ainda precisa de execução real.

## Primeira entrega

Esta alteração prepara CI, configuração e saúde. Não publica a nova aplicação,
não cria homologação, não conecta Mercado Livre nem habilita proteção no GitHub.
Esses passos devem ter seu resultado verificado antes de serem marcados prontos.
