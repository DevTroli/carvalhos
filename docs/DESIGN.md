# Identidade visual e design: Carvalhos Hub

## Princípios
1. Clareza antes de enfeite. Cada tela responde a uma pergunta: Vendas (quanto vendemos?), Anúncios (onde investir?), Estoque (o que repor?).
2. Poucos números, grandes e comparáveis (hoje x ontem, semana x semana anterior).
3. Cor significa estado, nunca decoração, e sempre vem com texto ou ícone.
4. Português simples, sem jargão: 'quanto sobra por venda', não 'margem de contribuição'.
5. Uso diário por 4 pessoas, em desktop e celular: rápido, sem cliques desnecessários.

## Marca
Nome: Carvalhos Hub. Personalidade: confiável, direta, discreta. Logotipo: monograma 'C' em verde profundo, em SVG, sem ilustração. Não usar o amarelo do Mercado Livre como cor da marca. Dados vindos do ML levam apenas um selo de texto 'Mercado Livre'.

## Tokens
```css
:root{
  --verde-900:#0A2E21; --verde-800:#0E3F2D; --verde-700:#14573C; --verde-600:#1B6B4A; --verde-100:#E4F2EA; --verde-50:#F3F8F5;
  --cinza-900:#16201B; --cinza-700:#3B4943; --cinza-500:#5C6B64; --cinza-300:#C9D3CE; --cinza-100:#EEF2F0; --cinza-50:#F7F9F8;
  --ouro-500:#C8962E; --ouro-700:#7A5A12;
  --ok:#1B7F4B; --alerta:#B26A00; --perigo:#B3261E; --info:#1F5FA8;
  --ok-bg:#E3F4EA; --alerta-bg:#FFF1D6; --perigo-bg:#FDE8E6; --info-bg:#E5EEF9;
  --raio-sm:6px; --raio:10px; --raio-lg:14px;
  --sombra:0 1px 2px rgba(10,46,33,.06),0 2px 8px rgba(10,46,33,.06);
  --esp-1:4px; --esp-2:8px; --esp-3:12px; --esp-4:16px; --esp-6:24px; --esp-8:32px;
}
```
Meta de contraste: texto 4,5:1 e componentes 3:1 (WCAG 2.2 AA). Validar cada par com uma ferramenta de contraste antes do merge. Ouro só para destaque e gráficos; texto em ouro usa `--ouro-700`.

## Tipografia
Inter (variável, hospedada localmente). Escala: 12, 14, 16, 20, 24, 32 px. Corpo 16 px, linha 1,5. Números em colunas e KPIs com `font-variant-numeric: tabular-nums`. Títulos em peso 600.

## Layout
- Desktop: barra lateral fixa de 240 px (Vendas, Anúncios, Estoque, Custos, Configurações), topo com o período e o usuário, conteúdo até 1280 px em grade de 12 colunas.
- Celular (360 px): barra inferior com 4 itens (Vendas, Anúncios, Estoque, Mais). Tabelas viram listas de cartões.
- Espaçamento em múltiplos de 4 px. Um único `h1` por página.

## Componentes
- **KPI:** rótulo pequeno, valor grande, variação (seta + % + texto 'vs ontem'). Positivo em verde, negativo em vermelho, sempre com o sinal escrito.
- **Seletor de período:** controle segmentado (Hoje | 7 dias | Mês), navegável por teclado, estado atual com `aria-current`.
- **Tabela:** cabeçalho fixo, alinhamento numérico à direita, ordenação clicável, linha de total quando fizer sentido.
- **Selo de status:** texto + ícone. Estoque: OK, Baixo, Zerado. Anúncio: Investir, Manter, Revisar, Repensar.
- **Barra de ranking:** nome do anúncio, barra proporcional e valor.
- **Estados:** vazio (o que é, por que está vazio e a ação), carregando (esqueleto), erro (o que houve e como tentar de novo), sincronizado ('Atualizado há 3 min').
- **Mensagens:** toast para sucesso, faixa para aviso, nunca só cor.

## Telas

### Vendas (página inicial)
```
Vendas                [Hoje | 7 dias | Mês]      Atualizado há 3 min
[Faturamento] [Pedidos] [Ticket médio] [Unidades]   (cada um com variação)
[ Gráfico de barras por dia          ] [ Precisa de atenção ]
[ Mais vendidos no período (top 5)   ] [ estoque baixo, sem sincronizar ]
[Lista | Calendário]  (alternância da mesma visão)
```
Calendário: grade do mês, cada dia com o valor em R$ escrito e 5 níveis de verde (nunca só cor). Clicar no dia abre o detalhe dos pedidos.

### Anúncios
Abas: Mais vendem | Menos vendem | Muita visita, pouca venda | Pouco lucro. Colunas: anúncio, visitas, vendas, conversão, receita, quanto sobra (%), tendência (mini gráfico) e sinal de ação. O sinal precisa ser explicável: ao clicar, mostra a regra que o gerou.

### Estoque
Por produto: Full e próprio lado a lado, total, cobertura em dias (estoque ÷ média diária de vendas dos últimos 30 dias) e selo de status. Ação rápida: 'Registrar entrada'. Aviso fixo: 'O estoque do Full é controlado pelo Mercado Livre'.

## Gráficos
Barras e linhas. Evitar pizza e medidores. Eixo começando em zero nas barras. Título que diz a conclusão ('Vendas caíram 12% na semana'). Legenda direta. Toda série tem alternativa em tabela.

## Microcopy
Verbos no imperativo ('Registrar entrada'), valores em `R$ 1.234,56`, datas `dd/mm/aaaa`, sem siglas sem explicação (Full é explicado no primeiro uso). Erros dizem o problema e o próximo passo.

## Acessibilidade
Navegação completa por teclado com foco visível, rótulos em todos os campos, `aria-live` em atualizações assíncronas (HTMX), alvos de toque de pelo menos 44 px, respeito a `prefers-reduced-motion`, `lang=pt-BR`.

## Revisão de design (checklist por PR)
- A tela responde a uma pergunta clara?
- Os números principais cabem sem rolagem em 1280 px?
- Existe estado vazio, de carregamento e de erro?
- Contraste e teclado verificados?
- Funciona em 360 px?
