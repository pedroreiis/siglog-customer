# 07 — Contrato da API REST

> **Legenda:** **[Oficial]** = definido no material do projeto · **[Proposta]** = sugestão da equipe, a validar.
> A especificação formal está em [`openapi.yaml`](../openapi.yaml) (OpenAPI 3.0.3). Este documento é o resumo legível.

## 1. Convenções **[Proposta]**

- Formato: JSON (`application/json`), codificação UTF-8.
- Identificadores: UUID.
- Datas: ISO 8601 em UTC (ex.: `2026-11-28T10:30:00Z`).
- Autenticação: `Authorization: Bearer <token>` (ver [11_security.md](11_security.md)).
- Erros em formato único:

```json
{ "codigo": "VALIDACAO", "mensagem": "Descrição do erro", "detalhes": [] }
```

- Status HTTP: `200` ok, `201` criado, `400` validação, `401` não autenticado, `403` sem permissão, `404` não encontrado, `409` conflito, `500` erro interno.

## 2. Endpoints

| Método | Rota | Caso de uso | Resposta de sucesso | Origem |
|---|---|---|---|---|
| POST | `/customers` | UC01 | `201` cliente criado | **[Oficial]** |
| POST | `/quotes` | UC02 | `201` cotação criada | **[Oficial]** |
| POST | `/orders` | UC03 | `201` pedido criado | **[Oficial]** |
| GET | `/orders/{id}` | UC04 | `200` pedido | **[Oficial]** |
| GET | `/orders/{id}/tracking` | UC05 | `200` rastreamento | **[Oficial]** |
| POST | `/tickets` | UC06 | `201` ticket criado | **[Oficial]** |
| POST | `/claims` | UC07 | `201` sinistro criado | **[Oficial]** |
| GET | `/claims/{id}` | UC08 | `200` sinistro | **[Proposta]** |
| POST | `/feedback` | UC09 e UC10 | `201` avaliação criada | **[Oficial]** |

> Os corpos de requisição e resposta abaixo são **[Proposta]** e devem acompanhar o [modelo de dados](09_database.md).

## 3. Exemplos

### POST /customers
```json
{
  "tipoPessoa": "PJ",
  "nome": "Indústria Exemplo Ltda",
  "documento": "12345678000199",
  "email": "compras@exemplo.com.br",
  "telefone": "81999990000"
}
```
Resposta `201`:
```json
{ "id": "3f1c...", "nome": "Indústria Exemplo Ltda", "email": "compras@exemplo.com.br", "status": "ATIVO" }
```
Erros: `400` dados inválidos; `409` documento ou e-mail já cadastrado.

### POST /quotes
```json
{
  "clienteId": "3f1c...",
  "origem": { "cidade": "Recife", "uf": "PE", "cep": "50000000" },
  "destino": { "cidade": "São Paulo", "uf": "SP", "cep": "01000000" },
  "descricaoCarga": "Peças industriais",
  "pesoKg": 850.5,
  "volumeM3": 3.2,
  "valorDeclarado": 15000.00
}
```
Resposta `201`: cotação com `id`, `status: "SOLICITADA"`, `valorEstimado` e `prazoEstimadoDias` (podem vir vazios até a resposta do Financeiro/Frota, a definir).

### POST /orders
```json
{ "clienteId": "3f1c...", "cotacaoId": "a91b...", "descricaoCarga": "Peças industriais", "pesoKg": 850.5, "valorDeclarado": 15000.00 }
```
Resposta `201`: `{ "id": "...", "numero": 1001, "status": "CRIADO" }`. Evento publicado: `PedidoCriado`.

### GET /orders/{id}
Resposta `200`: dados do pedido e `status`. Erros: `404` não encontrado; `403` pedido de outro cliente.

### GET /orders/{id}/tracking
Resposta `200`:
```json
{ "pedidoId": "...", "statusRastreamento": "EM_TRANSITO", "ultimaAtualizacao": "2026-11-28T10:30:00Z", "ultimaLocalizacao": "Recife - PE" }
```
Erro `503`: módulo de Rastreamento indisponível (o portal deve exibir mensagem amigável).

### POST /tickets
```json
{ "clienteId": "3f1c...", "pedidoId": "...", "categoria": "DUVIDA", "assunto": "Prazo de entrega", "descricao": "Gostaria de confirmar o prazo." }
```
Resposta `201`: `{ "id": "...", "status": "ABERTO", "slaLimite": "..." }`. Evento: `ChamadoAberto`.

### POST /claims
```json
{ "pedidoId": "...", "tipo": "AVARIA", "descricao": "Caixas amassadas na entrega", "valorEstimadoPrejuizo": 2500.00 }
```
Resposta `201`: `{ "id": "...", "status": "REGISTRADO" }`. Evento: `SinistroRegistrado`.

### GET /claims/{id} **[Proposta]**
Resposta `200`: dados e `status` do sinistro.

### POST /feedback
```json
{ "tipo": "ENTREGA", "pedidoId": "...", "nota": 5, "comentario": "Entrega no prazo." }
```
Para `tipo: "ATENDIMENTO"`, envia-se `ticketId` no lugar de `pedidoId`. Resposta `201`: avaliação criada. Para `ENTREGA`, publica `EntregaAvaliada`.

## 4. Regra da plataforma **[Oficial]**

Nenhum Squad pode consumir uma API sem respeitar o contrato publicado pelo Squad fornecedor. Os contratos dos outros módulos que o CRM usa estão em [integration_contracts.md](integration_contracts.md).
