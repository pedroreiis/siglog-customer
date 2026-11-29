# 12 — Avaliação Arquitetural (ATAM)

> **Legenda:** **[Oficial]** = definido no material do projeto · **[Proposta]** = sugestão da equipe, a validar.
> **Status:** análise preliminar baseada no projeto, sem sistema implementado. Deve ser revisada após a implementação.

O material exige no mínimo quatro cenários, discutindo **Decisão → Benefício → Custo → Trade-off**. **[Oficial]** Os cenários (títulos) são oficiais; as respostas abaixo são **[Proposta]**.

## Cenário 1 — Performance: aumento repentino de requisições

| Item | Descrição |
|---|---|
| Estímulo | Pico de acessos ao portal (ex.: 500 a 1000 req/s) |
| Decisão | API sem estado (*stateless*); processamento pesado e integrações por mensageria; índices no banco |
| Benefício | Resposta rápida ao cliente; trabalho demorado vai para filas |
| Custo | Mais componentes (broker) e necessidade de monitoramento |
| Trade-off | Menor latência na resposta × consistência eventual nos outros módulos |
| Evidência esperada | Resultados do [teste de carga](13_load_test.md) (p95, p99, taxa de erros) |

## Cenário 2 — Disponibilidade: dependência externa indisponível

| Item | Descrição |
|---|---|
| Estímulo | O módulo de Rastreamento (ou o broker) fica fora do ar |
| Decisão | Timeout curto, nova tentativa limitada e resposta degradada (`503` com mensagem clara); eventos com fila e reenvio |
| Benefício | Cotação, pedido e SAC continuam funcionando |
| Custo | Código extra de tolerância a falhas |
| Trade-off | Exibir informação possivelmente desatualizada × indisponibilidade total |

## Cenário 3 — Segurança: usuário não autorizado tenta acessar dados

| Item | Descrição |
|---|---|
| Estímulo | Um cliente tenta ler pedido ou sinistro de outro cliente |
| Decisão | Autenticação por token; verificação de propriedade do recurso em cada requisição; perfis de acesso |
| Benefício | Evita vazamento de dados pessoais |
| Custo | Verificação extra em cada operação |
| Trade-off | Segurança × um pouco mais de complexidade e latência |

## Cenário 4 — Escalabilidade: volume de transações cresce

| Item | Descrição |
|---|---|
| Estímulo | Crescimento contínuo de clientes e pedidos |
| Decisão | Serviço *stateless* escalável horizontalmente em contêineres; banco com índices; consumidores de fila independentes |
| Benefício | Basta aumentar instâncias para absorver carga |
| Custo | Orquestração e custo de infraestrutura maiores |
| Trade-off | Escalar horizontalmente × complexidade operacional |

## Riscos identificados **[Proposta]**

- Contratos dos outros Squads ainda não validados (integração).
- Dependência de um único banco compartilhado no Supabase durante o desenvolvimento.
- Sistema ainda não implementado: afirmações de desempenho precisam ser medidas.
