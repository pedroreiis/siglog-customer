# 02 — Requisitos

> **Legenda:** **[Oficial]** = definido no material do projeto · **[Proposta]** = sugestão da equipe, a validar.

## 1. Requisitos funcionais

Os casos de uso abaixo são **[Oficial]**. O detalhamento de cada requisito é **[Proposta]**.

| ID | Caso de uso | Requisito (proposta de detalhamento) | Endpoint relacionado |
|---|---|---|---|
| RF01 | UC01 — Cadastrar cliente | O sistema deve permitir cadastrar cliente com identificação (CPF/CNPJ), nome, e-mail e telefone, sem duplicar documento ou e-mail. | `POST /customers` |
| RF02 | UC02 — Solicitar cotação | O sistema deve receber dados da carga, origem e destino e registrar a cotação, publicando `CotacaoSolicitada`. | `POST /quotes` |
| RF03 | UC03 — Criar pedido | O sistema deve criar um pedido (opcionalmente a partir de uma cotação) e publicar `PedidoCriado`. | `POST /orders` |
| RF04 | UC04 — Consultar pedido | O cliente deve consultar os dados e o status de um pedido seu. | `GET /orders/{id}` |
| RF05 | UC05 — Consultar rastreamento | O cliente deve consultar a posição/status de rastreamento do pedido, obtidos do módulo de Rastreamento. | `GET /orders/{id}/tracking` |
| RF06 | UC06 — Abrir atendimento | O cliente deve abrir um chamado (ticket), gerando `ChamadoAberto`. | `POST /tickets` |
| RF07 | UC07 — Registrar sinistro | O cliente deve registrar sinistro/avaria de um pedido, gerando `SinistroRegistrado`. | `POST /claims` |
| RF08 | UC08 — Consultar sinistro | O cliente deve consultar o andamento de um sinistro. | `GET /claims/{id}` **[Proposta]** |
| RF09 | UC09 — Avaliar atendimento | O cliente deve avaliar um atendimento encerrado. | `POST /feedback` |
| RF10 | UC10 — Avaliar entrega | O cliente deve avaliar uma entrega concluída, gerando `EntregaAvaliada`. | `POST /feedback` |

> O endpoint `GET /claims/{id}` não consta na lista de exemplo do material, mas é necessário para o UC08. Fica registrado como proposta.

## 2. Requisitos não funcionais

| ID | Categoria | Requisito | Origem |
|---|---|---|---|
| RNF01 | Persistência | PostgreSQL, padrão *Database-per-Service* | **[Oficial]** |
| RNF02 | Contrato de API | Disponibilizar `openapi.yaml` (OpenAPI 3.0.3) com endpoints, parâmetros, respostas, erros e exemplos | **[Oficial]** |
| RNF03 | Integração | Comunicação assíncrona por RabbitMQ/Kafka e REST/gRPC; respeitar contratos publicados pelos outros Squads | **[Oficial]** |
| RNF04 | Contêineres | Entregar Dockerfile e docker-compose | **[Oficial]** |
| RNF05 | CI/CD | Pipeline com lint, testes unitários, build, security scan, docker build e registry | **[Oficial]** |
| RNF06 | Observabilidade | Logs estruturados, métricas (Prometheus), tracing (OpenTelemetry/Jaeger) e dashboards Grafana | **[Oficial]** |
| RNF07 | Segurança | Definir dados sensíveis, autenticação, autorização e proteção das APIs; SonarQube e Trivy no pipeline | **[Oficial]** |
| RNF08 | Testes | Testes unitários, de integração e de contrato | **[Oficial]** |
| RNF09 | Desempenho | Teste de carga com cenários de 100, 500 e 1000 req/s, medindo latência média, p95, p99, throughput e taxa de erros | **[Oficial]** |
| RNF10 | Disponibilidade | Falha em dependência externa (ex.: Rastreamento) não deve derrubar o restante do portal | **[Proposta]** |
| RNF11 | Privacidade | Tratar dados pessoais conforme a LGPD (minimização e acesso restrito) | **[Proposta]** |
| RNF12 | Segredos | Nenhuma senha, token ou chave privada no repositório | Decisão da equipe |

## 3. Regras de negócio **[Proposta]**

- **RN01:** CPF/CNPJ e e-mail do cliente devem ser únicos.
- **RN02:** Um pedido só pode ser consultado pelo cliente dono dele.
- **RN03:** Um pedido criado a partir de cotação exige cotação existente e não expirada.
- **RN04:** Só pode haver sinistro para pedido existente do próprio cliente.
- **RN05:** Avaliação de entrega só é aceita para pedido com status entregue.
- **RN06:** Avaliação de atendimento só é aceita para ticket resolvido ou fechado.
- **RN07:** A nota de avaliação vai de 1 a 5.
- **RN08:** Cada ticket tem prazo de SLA definido na abertura (valor a validar).

## 4. Integrações **[Oficial]**

| Evento | Produtor | Consumidores |
|---|---|---|
| `PedidoCriado` | CRM (este módulo) | WMS (inicia separação) e Financeiro (calcula frete e gera cobrança) |
| `SinistroRegistrado` | CRM (este módulo) | Financeiro (estornos/indenizações) |

Mais detalhes em [08_events.md](08_events.md) e [integration_contracts.md](integration_contracts.md).

## 5. Rastreabilidade

Cada requisito funcional se liga a um caso de uso, a um endpoint no [`openapi.yaml`](../openapi.yaml) e a uma ou mais tabelas em [09_database.md](09_database.md).
