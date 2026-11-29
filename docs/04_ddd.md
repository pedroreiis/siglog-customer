# 04 — Domain-Driven Design (DDD)

> **Legenda:** **[Oficial]** = definido no material do projeto · **[Proposta]** = sugestão da equipe, a validar.

## 1. Domínio

O domínio é o **relacionamento entre o cliente e a empresa de logística**: cotar, contratar, acompanhar, pedir suporte, reportar problemas e avaliar. **[Oficial]**

## 2. Subdomínios **[Proposta]**

| Tipo | Subdomínio | Conteúdo |
|---|---|---|
| Principal (core) | Pedidos e Cotações | Cotação, criação e consulta de pedidos; origem do fluxo do SIG-Log |
| Apoio | SAC | Tickets e atendimentos |
| Apoio | Sinistros | Registro e acompanhamento de avarias |
| Apoio | Satisfação | Avaliações de atendimento e entrega |
| Genérico | Cadastro de clientes e Notificações | Dados do cliente e envio de avisos |

## 3. Linguagem ubíqua **[Proposta]**

| Termo | Significado |
|---|---|
| Cliente | Pessoa física ou jurídica que contrata o transporte |
| Cotação | Estimativa de preço e prazo para uma carga |
| Pedido | Contratação efetiva do transporte |
| Ticket | Chamado aberto pelo cliente no SAC |
| Atendimento | Interação registrada dentro de um ticket |
| Sinistro | Avaria, extravio ou falta de carga |
| Avaliação | Nota e comentário do cliente sobre atendimento ou entrega |
| Satisfação | Indicador consolidado a partir das avaliações |

## 4. Entidades **[Oficial]**

`Cliente`, `Pedido`, `Cotacao`, `Ticket`, `Atendimento`, `Sinistro`, `Avaliacao`, `Satisfacao`.

> Os atributos e relacionamentos detalhados são **[Proposta]** e estão em [09_database.md](09_database.md).

## 5. Agregados **[Proposta]**

| Agregado (raiz) | Contém | Invariantes principais |
|---|---|---|
| **Cliente** | dados cadastrais | Documento e e-mail únicos |
| **Cotacao** | dados da carga, rota, valor estimado | Só vira pedido se estiver válida |
| **Pedido** | dados do pedido, status | Pertence a um cliente; muda de status em ordem permitida |
| **Ticket** | `Atendimento` (lista de interações) | Só recebe interação enquanto não estiver fechado |
| **Sinistro** | dados do sinistro, status | Referencia pedido do mesmo cliente |
| **Avaliacao** | nota, comentário, `Satisfacao` derivada | Nota de 1 a 5; referencia ticket ou pedido |

## 6. Serviços de aplicação (casos de uso) **[Oficial: nomes dos UCs]**

`CadastrarCliente`, `SolicitarCotacao`, `CriarPedido`, `ConsultarPedido`, `ConsultarRastreamento`, `AbrirAtendimento`, `RegistrarSinistro`, `ConsultarSinistro`, `AvaliarAtendimento`, `AvaliarEntrega`.

## 7. Eventos de domínio **[Oficial]**

| Evento | Disparado por |
|---|---|
| `CotacaoSolicitada` | SolicitarCotacao |
| `PedidoCriado` | CriarPedido |
| `ChamadoAberto` | AbrirAtendimento |
| `SinistroRegistrado` | RegistrarSinistro |
| `EntregaAvaliada` | AvaliarEntrega |
| `ClienteNotificado` | Envio de notificação ao cliente |

A associação entre caso de uso e evento é inferida dos nomes e fica como **[Proposta]** até validação. Payloads em [08_events.md](08_events.md).

## 8. Camadas **[Oficial]**

API → Application → Domain → Infrastructure, com Observabilidade transversal (ver [06_architecture.md](06_architecture.md)).
