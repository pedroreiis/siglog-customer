# 08 — Catálogo de Eventos

> **Legenda:** **[Oficial]** = definido no material do projeto · **[Proposta]** = sugestão da equipe, a validar com os outros Squads.

## 1. Eventos **[Oficial]**

| Evento | Produtor | Consumidores |
|---|---|---|
| `CotacaoSolicitada` | CRM | A definir |
| `PedidoCriado` | CRM | **WMS** (inicia separação) e **Financeiro** (calcula frete e gera cobrança) **[Oficial]** |
| `ChamadoAberto` | CRM | A definir |
| `SinistroRegistrado` | CRM | **Financeiro** (estornos/indenizações) **[Oficial]** |
| `EntregaAvaliada` | CRM | A definir |
| `ClienteNotificado` | CRM | A definir |

> Consumidores marcados "A definir" não constam no material e dependem de validação com os outros Squads.

## 2. Envelope padrão **[Proposta]**

```json
{
  "eventId": "uuid",
  "eventType": "PedidoCriado",
  "occurredAt": "2026-11-28T10:30:00Z",
  "producer": "siglog-customer",
  "version": 1,
  "correlationId": "uuid",
  "data": { }
}
```

`correlationId` permite seguir o mesmo fluxo entre módulos no tracing distribuído.

## 3. Payloads (campo `data`) **[Proposta]**

### CotacaoSolicitada
```json
{ "cotacaoId": "uuid", "clienteId": "uuid",
  "origem": { "cidade": "Recife", "uf": "PE" }, "destino": { "cidade": "São Paulo", "uf": "SP" },
  "pesoKg": 850.5, "volumeM3": 3.2, "valorDeclarado": 15000.00 }
```

### PedidoCriado
```json
{ "pedidoId": "uuid", "numero": 1001, "clienteId": "uuid", "cotacaoId": "uuid",
  "origem": { "cidade": "Recife", "uf": "PE" }, "destino": { "cidade": "São Paulo", "uf": "SP" },
  "descricaoCarga": "Peças industriais", "pesoKg": 850.5, "volumeM3": 3.2, "valorDeclarado": 15000.00 }
```

### ChamadoAberto
```json
{ "ticketId": "uuid", "clienteId": "uuid", "pedidoId": "uuid", "categoria": "DUVIDA", "prioridade": "MEDIA", "slaLimite": "2026-11-29T10:30:00Z" }
```

### SinistroRegistrado
```json
{ "sinistroId": "uuid", "pedidoId": "uuid", "clienteId": "uuid", "tipo": "AVARIA", "valorEstimadoPrejuizo": 2500.00 }
```

### EntregaAvaliada
```json
{ "avaliacaoId": "uuid", "pedidoId": "uuid", "clienteId": "uuid", "nota": 5 }
```

### ClienteNotificado
```json
{ "clienteId": "uuid", "canal": "EMAIL", "assunto": "Pedido criado", "referencia": { "tipo": "PEDIDO", "id": "uuid" } }
```

## 4. Mensageria **[Proposta]**

- Broker: RabbitMQ (ou Kafka, conforme definição da plataforma).
- Exchange do módulo: `siglog.customer` (tipo `topic`).
- Routing keys: `customer.cotacao.solicitada`, `customer.pedido.criado`, `customer.chamado.aberto`, `customer.sinistro.registrado`, `customer.entrega.avaliada`, `customer.cliente.notificado`.
- Cada consumidor cria a sua própria fila ligada à routing key de interesse.
- Mensagens devem ser idempotentes (o consumidor ignora `eventId` já processado) e ter fila de mensagens mortas (*dead-letter*) para falhas.

## 5. Pendências

- Confirmar nomes, versões e campos com o **Event Catalog corporativo**.
- Confirmar com WMS e Financeiro o que esperam receber em `PedidoCriado` e `SinistroRegistrado`.
