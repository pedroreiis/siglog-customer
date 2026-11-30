# 06 — Arquitetura

> **Legenda:** **[Oficial]** = definido no material do projeto · **[Proposta]** = sugestão da equipe, a validar.

## 0. Estado atual da implementação

> Esta seção descreve o que **existe hoje**. O restante do documento descreve a **arquitetura alvo** prevista no material do projeto.

```
Frontend (HTML/CSS/JS) ──► Supabase (Auth + API de dados) ──► PostgreSQL (8 tabelas + RLS)
```

| Situação | Itens |
|---|---|
| **Implementado** | Frontend; login e cadastro via Supabase Auth; banco PostgreSQL no Supabase; RLS, permissões (`GRANT`) e políticas de acesso (testadas por simulação no SQL Editor, ainda não validadas em uso real) |
| **Documentado, ainda não implementado** | API REST própria e `openapi.yaml` como contrato (ainda sem serviço que o implemente); mensageria e publicação de eventos; integração com WMS, Financeiro e Rastreamento; Docker e Docker Compose; pipeline CI/CD; observabilidade; testes de carga |

**Consequências desta etapa:**

- Não há camada de aplicação/domínio própria: validações e regras de negócio ficam nas restrições (`CHECK`, chaves, `UNIQUE`) e nas políticas do banco.
- O rastreamento (UC05) é **simulado** no frontend, a partir do status do pedido.
- Status de pedido, valor de cotação e dados de satisfação deveriam ser gravados por um backend (`service_role`), que ainda não existe; por isso, no protótipo, o cliente pode preencher campos que seriam do sistema (limitação já registrada em `database/policies.sql`).

## 1. Visão geral **[Oficial]**

Microsserviço com arquitetura em camadas, DDD, API REST documentada em OpenAPI, comunicação assíncrona por mensageria e persistência isolada em PostgreSQL.

```
┌──────────────────────────────────┐
│ API LAYER                        │
│ REST / OpenAPI / Controllers     │
├──────────────────────────────────┤
│ APPLICATION LAYER                │
│ Use Cases / Services / DTOs      │
├──────────────────────────────────┤
│ DOMAIN                           │
│ Entities / Rules / Events        │
├──────────────────────────────────┤
│ INFRASTRUCTURE                   │
│ DB / RabbitMQ / External APIs    │
├──────────────────────────────────┤
│ OBSERVABILITY                    │
│ Logs / Metrics / Tracing         │
└──────────────────────────────────┘
```

## 2. Tecnologias

| Item | Tecnologia | Origem |
|---|---|---|
| Banco de dados | PostgreSQL (Database-per-Service) | **[Oficial]** |
| Hospedagem do banco | Supabase | Decisão da equipe |
| Contrato de API | OpenAPI 3.0.3 | **[Oficial]** |
| Mensageria | RabbitMQ ou Kafka | **[Oficial]** |
| Contêineres | Docker e Docker Compose | **[Oficial]** |
| CI/CD | GitHub Actions | **[Oficial]** |
| Observabilidade | OpenTelemetry, Prometheus, Grafana, Jaeger | **[Oficial]** |
| Segurança no pipeline | SonarQube e Trivy | **[Oficial]** |
| Testes de carga | K6 ou Apache JMeter | **[Oficial]** |
| Frontend | A definir pelo responsável | Pendente |
| Linguagem/framework do backend | A definir | Pendente |

## 3. Comunicação

- **Síncrona (REST):** portal/frontend → API do CRM; CRM → API do Tracking (consulta de rastreamento, **[Proposta]**).
- **Assíncrona (eventos):** CRM publica `PedidoCriado`, `SinistroRegistrado` e demais eventos; WMS e Financeiro consomem. **[Oficial]**

## 4. Persistência

PostgreSQL hospedado no Supabase (decisão da equipe), administrado pelo painel do Supabase (SQL Editor e Table Editor). O script [`database/schema.sql`](../database/schema.sql) é a fonte da estrutura. Modelo em [09_database.md](09_database.md).

## 5. Contêineres **[Oficial: entrega mínima]**

Composição mínima prevista: container do módulo + banco + RabbitMQ.

```
┌─────────────────────┐
│  SIG-LOG MODULE     │
└──────────┬──────────┘
       ┌───┴────┐
       ▼        ▼
   Database  RabbitMQ
```

> Como o banco será hospedado no Supabase, o `docker-compose` do módulo pode omitir o PostgreSQL local e usar a conexão remota. **[Proposta]**

## 6. Pipeline CI/CD **[Oficial]**

```
git push → GitHub Actions → Lint → Unit Tests → Build → Security Scan → Docker Build → Registry
```

## 7. Decisões arquiteturais (ADRs) **[Proposta]**

O material exige no mínimo cinco ADRs. Abaixo, os rascunhos (estrutura: Contexto, Problema, Alternativas, Decisão, Justificativa, Consequências).

### ADR-001 — Arquitetura de serviço
- **Contexto:** módulo do SIG-Log que precisa integrar-se a outros cinco.
- **Problema:** como estruturar o serviço.
- **Alternativas:** monólito simples; microsserviço em camadas.
- **Decisão:** microsserviço em camadas (API, Application, Domain, Infrastructure).
- **Justificativa:** alinhado ao material e ao DDD.
- **Consequências:** mais organização; exige disciplina nas fronteiras entre camadas.

### ADR-002 — Banco de dados
- **Contexto:** o padrão Database-per-Service usa PostgreSQL; a equipe trabalha de locais diferentes.
- **Problema:** onde hospedar o banco compartilhado.
- **Alternativas:** PostgreSQL local em cada máquina; PostgreSQL na nuvem (Supabase).
- **Decisão:** PostgreSQL no Supabase.
- **Justificativa:** todos acessam o mesmo banco.
- **Consequências:** depende de internet e de conta compartilhada; segredos não podem ir ao GitHub.

### ADR-003 — REST vs mensageria
- **Contexto:** há consultas do cliente e propagação de pedidos para outros módulos.
- **Problema:** qual forma de comunicação usar em cada caso.
- **Alternativas:** apenas REST; apenas mensageria; combinação.
- **Decisão:** REST para consultas e comandos do cliente; eventos para propagar fatos do domínio entre módulos.
- **Justificativa:** desacopla o CRM dos consumidores de `PedidoCriado`.
- **Consequências:** consistência eventual; exige catálogo de eventos e testes de contrato.

### ADR-004 — Observabilidade
- **Decisão:** logs estruturados em JSON, métricas Prometheus, tracing OpenTelemetry/Jaeger e dashboards Grafana (detalhes em [10_observability.md](10_observability.md)).
- **Consequências:** instrumentação em todos os fluxos, com custo de configuração.

### ADR-005 — Segurança
- **Decisão:** autenticação por token (JWT), autorização por perfil e segredos fora do repositório (detalhes em [11_security.md](11_security.md)).
- **Consequências:** é preciso gerenciar emissão e validação de tokens.

> Os ADRs devem ser revisados e aprovados pela equipe antes de serem tratados como decisões.
