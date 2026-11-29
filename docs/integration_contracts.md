# Contratos de Integração

> **Legenda:** **[Oficial]** = definido no material do projeto · **[Proposta]** = sugestão da equipe, **a validar com os demais Squads**.
> Regra da plataforma **[Oficial]**: nenhum Squad pode consumir uma API sem respeitar o contrato publicado pelo Squad fornecedor. Antes de implementar, consultar o Event Catalog corporativo, o Context Map geral e os OpenAPI dos outros módulos.

## 1. Resumo

| # | Integração | Tipo | Direção | Origem |
|---|---|---|---|---|
| 1 | `PedidoCriado` → WMS | Evento | CRM publica, WMS consome | **[Oficial]** |
| 2 | `PedidoCriado` → Financeiro | Evento | CRM publica, Financeiro consome | **[Oficial]** |
| 3 | `SinistroRegistrado` → Financeiro | Evento | CRM publica, Financeiro consome | **[Oficial]** |
| 4 | Consulta de rastreamento (Tracking) | REST | CRM consome API do Tracking | **[Proposta]** |
| 5 | Demais eventos (`CotacaoSolicitada`, `ChamadoAberto`, `EntregaAvaliada`, `ClienteNotificado`) | Evento | CRM publica; consumidores a definir | Consumidores a definir |

## 2. Contratos de eventos

Envelope e payloads em [08_events.md](08_events.md).

### 2.1 PedidoCriado → WMS

| Item | Descrição |
|---|---|
| Produtor | CRM (siglog-customer) |
| Consumidor | WMS |
| Finalidade | Iniciar o fluxo de separação **[Oficial]** |
| Routing key | `customer.pedido.criado` **[Proposta]** |
| Dados que o WMS precisa | `pedidoId`, `numero`, `descricaoCarga`, `pesoKg`, `volumeM3`, origem **[Proposta]** |
| Responsabilidade do CRM | Publicar uma vez por pedido, com `eventId` único |
| Responsabilidade do WMS | Consumir de forma idempotente e tratar falhas |
| Pendência | Confirmar com o Squad do WMS os campos necessários |

### 2.2 PedidoCriado → Financeiro

| Item | Descrição |
|---|---|
| Produtor | CRM |
| Consumidor | Financeiro |
| Finalidade | Calcular o frete e gerar a cobrança **[Oficial]** |
| Dados que o Financeiro precisa | `pedidoId`, `clienteId`, `cotacaoId`, origem, destino, `pesoKg`, `volumeM3`, `valorDeclarado` **[Proposta]** |
| Responsabilidade do CRM | Publicar dados completos do pedido e do cliente (por referência) |
| Responsabilidade do Financeiro | Calcular frete, gerar cobrança e responder pelo faturamento |
| Pendência | Confirmar campos e se o Financeiro precisa de dados fiscais do cliente |

### 2.3 SinistroRegistrado → Financeiro

| Item | Descrição |
|---|---|
| Produtor | CRM |
| Consumidor | Financeiro |
| Finalidade | Eventuais estornos/indenizações **[Oficial]** |
| Routing key | `customer.sinistro.registrado` **[Proposta]** |
| Dados | `sinistroId`, `pedidoId`, `clienteId`, `tipo`, `valorEstimadoPrejuizo` **[Proposta]** |
| Responsabilidade do CRM | Publicar o registro e manter o status do sinistro |
| Responsabilidade do Financeiro | Decidir e executar estorno ou indenização |
| Pendência | Definir como o Financeiro devolve o resultado (evento de volta ao CRM?) |

## 3. Contrato de API consumida

### 3.1 Rastreamento (Tracking) **[Proposta]**

| Item | Descrição |
|---|---|
| Uso | Atender `GET /orders/{id}/tracking` (UC05) |
| Fornecedor | Squad de Rastreamento |
| Chamada esperada | Consulta por identificador do pedido/carga (formato a ser definido pelo fornecedor) |
| Tratamento de falha | Timeout curto; se indisponível, retornar `503` e mensagem amigável |
| Camada anticorrupção | O CRM converte a resposta para o próprio modelo de `statusRastreamento` |
| Pendência | Obter o `openapi.yaml` do módulo de Rastreamento |

## 4. Testes de contrato **[Oficial: exigência de testes de contrato]**

Cada integração deve ter teste de contrato verificando a compatibilidade fornecedor ↔ consumidor.

## 5. Checklist antes de implementar cada integração

- [ ] Contrato do fornecedor lido e entendido
- [ ] Campos e versões confirmados com o Squad parceiro
- [ ] Evento/endpoint registrado no Event Catalog
- [ ] Teste de contrato escrito
- [ ] Tratamento de falha definido
