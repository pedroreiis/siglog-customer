# 01 — Visão do Produto

> **Legenda:** **[Oficial]** = definido no material do projeto · **[Proposta]** = sugestão da equipe, a validar.

## 1. Contexto **[Oficial]**

O SIG-Log é um ecossistema corporativo de logística multimodal para uma grande empresa nacional que administra Centros de Distribuição, transporte multimodal, clientes, financeiro, motoristas/operadores e rastreamento IoT. Ele é formado por seis módulos, cada um sob responsabilidade de um Squad:

1. WMS e Estoque/CD
2. Frota/Modais e Roteirização
3. Rastreamento de Cargas e Telemetria IoT
4. Financeiro e Faturamento
5. RH/Jornada e Escalonamento
6. **CRM/SAC e Portal do Cliente** (Squad 06 — este projeto)

Nenhum módulo é isolado: eles se integram por APIs e por mensageria para formar um sistema distribuído coerente.

## 2. Declaração do problema **[Oficial]**

O módulo cobre **autoatendimento, cotação, suporte, sinistros/avarias e satisfação de entrega**, criando uma interface única de relacionamento entre o cliente e o SIG-Log.

## 3. Visão **[Proposta]**

> Para clientes que contratam transporte e logística, o **SIG-Log Customer** é o portal que reúne cotação, pedido, rastreamento, suporte, sinistro e avaliação em um só lugar, reduzindo a necessidade de contato manual e dando transparência sobre cada entrega.

## 4. Objetivos

**Objetivo geral [Oficial]:** oferecer um ambiente digital para que clientes interajam com a empresa, consultem pedidos, solicitem cotações, acompanhem entregas, abram chamados, registrem sinistros e avaliem serviços.

**Objetivos específicos [Proposta]:**

- Permitir que o cliente execute o ciclo completo (cadastro → cotação → pedido → acompanhamento) sem contato manual.
- Centralizar o atendimento (SAC) e o registro de sinistros em um único canal.
- Coletar a satisfação do cliente após o atendimento e após a entrega.
- Servir como porta de entrada do SIG-Log, publicando eventos que acionam os demais módulos.

## 5. Escopo

**Dentro do escopo [Oficial]** — casos de uso UC01 a UC10:

| Código | Caso de uso |
|---|---|
| UC01 | Cadastrar cliente |
| UC02 | Solicitar cotação |
| UC03 | Criar pedido |
| UC04 | Consultar pedido |
| UC05 | Consultar rastreamento |
| UC06 | Abrir atendimento |
| UC07 | Registrar sinistro |
| UC08 | Consultar sinistro |
| UC09 | Avaliar atendimento |
| UC10 | Avaliar entrega |

**Fora do escopo [Proposta]:**

- Cálculo de frete e cobrança (responsabilidade do módulo Financeiro).
- Separação e estoque (WMS), roteirização (Frota) e telemetria (Rastreamento): este módulo apenas consome ou consulta esses dados.
- Pagamento de indenizações (Financeiro).

## 6. Proposta de valor **[Proposta]**

| Para o cliente | Para a empresa |
|---|---|
| Autoatendimento 24h | Menos carga manual no atendimento |
| Transparência do pedido e da entrega | Dados de satisfação para melhoria contínua |
| Canal único para dúvidas e sinistros | Fluxo padronizado de pedidos para os demais módulos |

## 7. Partes interessadas **[Proposta]**

- Clientes (pessoa física e jurídica)
- Atendentes do SAC
- Gestores de relacionamento/qualidade
- Squads dos módulos integrados (WMS, Financeiro, Frota, Rastreamento, RH)

## 8. Indicadores de sucesso **[Proposta]**

- Pedidos criados pelo portal vs. canais manuais
- Tempo médio de resposta a chamados (SLA)
- Nota média de satisfação (atendimento e entrega)
- Taxa de erro e disponibilidade da API

## 9. Riscos e premissas **[Proposta]**

- **Premissa:** os demais Squads publicarão contratos de API/eventos compatíveis com o Event Catalog corporativo.
- **Risco:** mudança nos contratos dos outros módulos. Mitigação: testes de contrato e [contratos de integração](integration_contracts.md).
- **Risco:** divergência entre documentação, OpenAPI e banco. Mitigação: revisão conjunta a cada mudança.
