# SIG-Log Customer — CRM, SAC & Portal do Cliente

> **Squad 06** · Plataforma **SIG-Log** (Sistema de Informações Gerenciais de Logística Multimodal)
> Disciplina de Análise de Sistemas II

**Como ler este repositório:** itens marcados como **[Oficial]** vêm do material do projeto (Project Kit). Itens marcados como **[Proposta]** são sugestões da equipe, ainda sujeitas a validação.

---

## Sumário

1. [Descrição](#1-descrição)
2. [Objetivo](#2-objetivo)
3. [Problema que o sistema resolve](#3-problema-que-o-sistema-resolve)
4. [Funcionalidades](#4-funcionalidades)
5. [Tecnologias](#5-tecnologias)
6. [Arquitetura](#6-arquitetura)
7. [Estrutura de diretórios](#7-estrutura-de-diretórios)
8. [Como instalar](#8-como-instalar)
9. [Como executar](#9-como-executar)
10. [Configuração do Supabase](#10-configuração-do-supabase)
11. [Documentação técnica](#11-documentação-técnica)
12. [Equipe responsável](#12-equipe-responsável)
13. [Status do desenvolvimento](#13-status-do-desenvolvimento)

---

## 1. Descrição

O **SIG-Log Customer** é o módulo 06 do SIG-Log, um ecossistema corporativo de logística multimodal composto por seis módulos:

| # | Módulo |
|---|---|
| 1 | WMS e Estoque/CD |
| 2 | Frota/Modais e Roteirização |
| 3 | Rastreamento de Cargas e Telemetria IoT |
| 4 | Financeiro e Faturamento |
| 5 | RH/Jornada e Escalonamento |
| 6 | **CRM/SAC e Portal do Cliente** (este repositório) |

Este módulo **não é um sistema isolado**: ele é a **porta de entrada da plataforma**. Um *Pedido* criado no Portal do Cliente dispara o fluxo que passa pelos demais módulos. **[Oficial]**

## 2. Objetivo

Oferecer um ambiente digital em que o cliente possa interagir com a empresa: solicitar cotações, criar e consultar pedidos, acompanhar entregas, abrir chamados, registrar sinistros e avaliar o serviço. **[Oficial]**

## 3. Problema que o sistema resolve

O módulo cobre autoatendimento, cotação, suporte, sinistros/avarias e satisfação de entrega, criando uma **interface única de relacionamento** entre o cliente e o SIG-Log. **[Oficial]**

```
Cliente
  ↓
Portal
 ├── Cotação
 ├── Pedido
 ├── Rastreamento
 ├── SAC
 ├── Sinistro
 └── Avaliação
```

## 4. Funcionalidades

Casos de uso previstos no material do projeto **[Oficial]**:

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

> Estas são as funcionalidades **previstas**. O andamento real de cada uma está na seção [Status do desenvolvimento](#13-status-do-desenvolvimento).

## 5. Tecnologias

| Categoria | Tecnologia | Origem |
|---|---|---|
| Banco de dados | PostgreSQL | **[Oficial]** |
| Hospedagem do banco | Supabase | Decisão da equipe |
| Execução de SQL | Editor de SQL do próprio Supabase | Decisão da equipe |
| Editor | VS Code | Decisão da equipe |
| Contrato de API | OpenAPI 3.0.3 | **[Oficial]** |
| Mensageria | RabbitMQ ou Kafka | **[Oficial]** |
| Contêineres | Docker e Docker Compose | **[Oficial]** |
| CI/CD | GitHub Actions | **[Oficial]** |
| Frontend | HTML, CSS e JavaScript puros (`frontend/index.html`, `styles.css` e `app.js`) | Proposta (a validar com Joao) |
| Linguagem/framework do backend | A definir | Pendente |

## 6. Arquitetura

Visão geral **[Oficial]**: arquitetura em camadas, com DDD, comunicação REST e por eventos, e persistência isolada (*Database-per-Service*).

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

**Estado atual da implementação:**

| | Situação |
|---|---|
| **Implementado** | Frontend (HTML, CSS e JavaScript) que conversa **direto com o Supabase** (login e cadastro pelo Supabase Auth, leitura e gravação nas tabelas); banco PostgreSQL com 8 tabelas; RLS e políticas de acesso, testadas por simulação no SQL Editor |
| **Documentado, ainda não implementado** | API REST própria (`openapi.yaml`), mensageria RabbitMQ/Kafka e publicação de eventos, integração com WMS, Financeiro e Rastreamento, Docker/Compose, CI/CD, observabilidade e testes de carga |

Hoje **não existe backend próprio**: as regras de negócio são garantidas apenas pelas restrições e políticas do banco. A arquitetura em camadas acima é a **arquitetura alvo**. Os eventos (`PedidoCriado`, `SinistroRegistrado` etc.) estão especificados em [`docs/08_events.md`](docs/08_events.md), mas **nenhum evento é publicado ainda**.

**Integrações [Oficial]:**

- `PedidoCriado` (produzido pelo CRM) é consumido pelo **WMS** e pelo **Financeiro**.
- `SinistroRegistrado` é consumido pelo **Financeiro**.

Detalhes em [`docs/06_architecture.md`](docs/06_architecture.md) e [`docs/integration_contracts.md`](docs/integration_contracts.md).

## 7. Estrutura de diretórios

```
siglog-customer/
├── docs/
│   ├── 01_product_vision.md
│   ├── 02_requirements.md
│   ├── 03_personas.md
│   ├── 04_ddd.md
│   ├── 05_context_map.md
│   ├── 06_architecture.md
│   ├── 07_api_contract.md
│   ├── 08_events.md
│   ├── 09_database.md
│   ├── 10_observability.md
│   ├── 11_security.md
│   ├── 12_atam.md
│   ├── 13_load_test.md
│   ├── event_storming.md
│   └── integration_contracts.md
├── frontend/
├── database/
│   ├── schema.sql
│   └── policies.sql
├── openapi.yaml
├── .env.example
├── .gitignore
└── README.md
```

A estrutura pode ser ajustada conforme a implementação avançar.

## 8. Como instalar

Pré-requisitos:

- [Git](https://git-scm.com/)
- [VS Code](https://code.visualstudio.com/)
- Conta no [Supabase](https://supabase.com/)
- Ferramentas do frontend: **a definir** pelo responsável

```bash
git clone https://github.com/pedroreiis/siglog-customer.git
cd siglog-customer
cp .env.example .env     # depois preencha o .env com os dados do Supabase
```

## 9. Como executar

**Frontend (protótipo):**

```bash
cd frontend
python3 -m http.server 8000
# abra http://localhost:8000 no navegador
```

Sem configuração, abre em **modo demonstração** (dados salvos só no navegador). Para usar o Supabase, preencha `SUPABASE_URL` e `SUPABASE_KEY` (chave **anon**) no início do arquivo `frontend/app.js`. O backend ainda não existe.

Enquanto isso, é possível:

1. Ler a documentação em [`docs/`](docs/).
2. Visualizar o contrato da API abrindo o [`openapi.yaml`](openapi.yaml) no [Swagger Editor](https://editor.swagger.io/).
3. Criar a estrutura do banco conforme a seção abaixo.

## 10. Configuração do Supabase **[Proposta]**

1. Crie um projeto no Supabase (sugestão de nome: `siglog-customer`).
2. Em **Project Settings**, copie os dados de conexão e as chaves que o frontend/API for usar.
3. Preencha o arquivo `.env` (copiado de `.env.example`). **Nunca** envie o `.env` ao GitHub: o repositório é público.
4. No painel do Supabase, abra o **SQL Editor**, cole o conteúdo de [`database/schema.sql`](database/schema.sql) e execute para criar as tabelas.
5. Confira em **Table Editor** se as 8 tabelas foram criadas.
6. Compartilhe o acesso ao projeto e a senha do banco com os colegas por um canal privado, nunca pelo repositório.

> No Supabase, cada projeto já vem com um banco chamado `postgres`. As tabelas ficam nele (schema `public`). O nome `siglog_customer` pode ser usado como nome do projeto.

## 11. Documentação técnica

| Documento | Conteúdo |
|---|---|
| [01_product_vision.md](docs/01_product_vision.md) | Visão do produto, objetivos, escopo e proposta de valor |
| [02_requirements.md](docs/02_requirements.md) | Requisitos funcionais e não funcionais, regras e casos de uso |
| [03_personas.md](docs/03_personas.md) | Personas, Matriz CSD e Mapa de Empatia |
| [04_ddd.md](docs/04_ddd.md) | Domínio, subdomínios, agregados e eventos |
| [05_context_map.md](docs/05_context_map.md) | Bounded Context e relação com os outros módulos |
| [06_architecture.md](docs/06_architecture.md) | Arquitetura, tecnologias, CI/CD e ADRs |
| [07_api_contract.md](docs/07_api_contract.md) | Contratos REST |
| [08_events.md](docs/08_events.md) | Catálogo de eventos e mensageria |
| [09_database.md](docs/09_database.md) | Modelo de dados |
| [10_observability.md](docs/10_observability.md) | Logs, métricas e tracing |
| [11_security.md](docs/11_security.md) | Segurança |
| [12_atam.md](docs/12_atam.md) | Avaliação arquitetural |
| [13_load_test.md](docs/13_load_test.md) | Plano de testes de carga |
| [event_storming.md](docs/event_storming.md) | Event Storming |
| [integration_contracts.md](docs/integration_contracts.md) | Contratos de integração entre módulos |

Outros arquivos: [`openapi.yaml`](openapi.yaml), [`database/schema.sql`](database/schema.sql) e [`database/policies.sql`](database/policies.sql) (políticas de acesso, rascunho).

## 12. Equipe responsável

| Integrante | Frente |
|---|---|
| Pedro Reis | Documentação |
| Lucas Ravioli | Banco de dados |
| Joao Neves | Frontend |

**Disciplina:** Análise de Sistemas II · **Professor:** Anderson

## 13. Status do desenvolvimento

| Parte | Status |
|---|---|
| Documentação (`docs/`) | Rascunho completo, aguardando revisão da equipe |
| Contrato da API (`openapi.yaml`) | Rascunho, aguardando revisão |
| Modelo de dados e políticas (`schema.sql`, `policies.sql`) | Executados no Supabase; políticas testadas por simulação no SQL Editor (cliente, atendente e não logado); ainda não validadas com login real pelo frontend; revisão do Lucas pendente |
| Frontend | Protótipo em HTML/CSS/JS (modo demonstração funcionando; integração com Supabase escrita, ainda não testada); a validar com Joao |
| Backend / API implementada | Não iniciado neste repositório |
| Integração com outros módulos | Planejada; contratos a validar com as outras equipes |
| Observabilidade, CI/CD e testes de carga | Planejados (apenas documentados) |

> Este quadro deve ser atualizado conforme o trabalho avançar. Nenhuma funcionalidade é considerada concluída até existir e ser validada.
