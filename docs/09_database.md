# 09 — Modelo de Dados

> **Legenda:** **[Oficial]** = definido no material do projeto · **[Proposta]** = sugestão da equipe, a validar.

## 1. Decisões

| Item | Decisão | Origem |
|---|---|---|
| SGBD | PostgreSQL | **[Oficial]** |
| Padrão | Database-per-Service (banco só deste módulo) | **[Oficial]** |
| Hospedagem | Supabase | Decisão da equipe |
| Acesso/administração | Painel do Supabase (SQL Editor e Table Editor) | Decisão da equipe |
| Script da estrutura | [`database/schema.sql`](../database/schema.sql) | Decisão da equipe |
| Nome planejado | `siglog_customer` | Decisão da equipe |

> No Supabase, cada projeto tem um banco chamado `postgres`; as tabelas ficam no schema `public`. O nome `siglog_customer` pode ser usado como nome do projeto.

## 2. Tabelas **[Oficial: lista]** · campos **[Proposta]**

As oito tabelas vêm das entidades do material: `cliente`, `cotacao`, `pedido`, `ticket`, `atendimento`, `sinistro`, `avaliacao`, `satisfacao`.

### cliente
| Campo | Tipo | Observação |
|---|---|---|
| id | uuid (PK) | |
| tipo_pessoa | text | `PF` ou `PJ` |
| nome | text | nome ou razão social |
| documento | text (único) | CPF ou CNPJ (dado sensível) |
| email | text (único) | |
| telefone | text | |
| cep, logradouro, numero, complemento, bairro, cidade, uf | text | endereço |
| status | text | `ATIVO` ou `INATIVO` |
| auth_user_id | uuid (único, FK → auth.users) | liga o cliente ao usuário de login do Supabase Auth; adicionado em [`database/policies.sql`](../database/policies.sql) **[Proposta]** |
| criado_em, atualizado_em | timestamptz | |

### cotacao
| Campo | Tipo | Observação |
|---|---|---|
| id | uuid (PK) | |
| cliente_id | uuid (FK → cliente) | |
| origem_cidade, origem_uf, origem_cep | text | |
| destino_cidade, destino_uf, destino_cep | text | |
| descricao_carga | text | |
| peso_kg, volume_m3, valor_declarado | numeric | |
| valor_estimado | numeric | preenchido depois |
| prazo_estimado_dias | integer | preenchido depois |
| status | text | `SOLICITADA`, `RESPONDIDA`, `ACEITA`, `RECUSADA`, `EXPIRADA` |
| validade_ate | timestamptz | |
| criado_em | timestamptz | |

### pedido
| Campo | Tipo | Observação |
|---|---|---|
| id | uuid (PK) | |
| numero | bigint (único, gerado) | número legível |
| cliente_id | uuid (FK → cliente) | |
| cotacao_id | uuid (FK → cotacao, opcional) | |
| origem_*, destino_* | text | como na cotação |
| descricao_carga | text | |
| peso_kg, volume_m3, valor_declarado | numeric | |
| status | text | `CRIADO`, `EM_SEPARACAO`, `EM_TRANSITO`, `ENTREGUE`, `CANCELADO` |
| criado_em, atualizado_em | timestamptz | |

### ticket
| Campo | Tipo | Observação |
|---|---|---|
| id | uuid (PK) | |
| cliente_id | uuid (FK → cliente) | |
| pedido_id | uuid (FK → pedido, opcional) | |
| categoria | text | `DUVIDA`, `RECLAMACAO`, `SOLICITACAO`, `OUTRO` |
| prioridade | text | `BAIXA`, `MEDIA`, `ALTA` |
| assunto, descricao | text | |
| status | text | `ABERTO`, `EM_ATENDIMENTO`, `AGUARDANDO_CLIENTE`, `RESOLVIDO`, `FECHADO` |
| sla_limite | timestamptz | |
| criado_em, atualizado_em, fechado_em | timestamptz | |

### atendimento
| Campo | Tipo | Observação |
|---|---|---|
| id | uuid (PK) | |
| ticket_id | uuid (FK → ticket) | |
| autor_tipo | text | `CLIENTE`, `ATENDENTE`, `SISTEMA` |
| autor_ref | text | identificação do autor (a definir) |
| canal | text | `PORTAL`, `EMAIL`, `TELEFONE` |
| mensagem | text | |
| criado_em | timestamptz | |

### sinistro
| Campo | Tipo | Observação |
|---|---|---|
| id | uuid (PK) | |
| pedido_id | uuid (FK → pedido) | |
| cliente_id | uuid (FK → cliente) | |
| tipo | text | `AVARIA`, `EXTRAVIO`, `FALTA`, `OUTRO` |
| descricao | text | |
| valor_estimado_prejuizo | numeric | |
| status | text | `REGISTRADO`, `EM_ANALISE`, `APROVADO`, `NEGADO`, `INDENIZADO` |
| criado_em, atualizado_em | timestamptz | |

### avaliacao
| Campo | Tipo | Observação |
|---|---|---|
| id | uuid (PK) | |
| cliente_id | uuid (FK → cliente) | |
| tipo | text | `ATENDIMENTO` ou `ENTREGA` |
| ticket_id | uuid (FK → ticket, opcional) | obrigatório se `ATENDIMENTO` |
| pedido_id | uuid (FK → pedido, opcional) | obrigatório se `ENTREGA` |
| nota | smallint | de 1 a 5 |
| comentario | text | |
| criado_em | timestamptz | |

### satisfacao
| Campo | Tipo | Observação |
|---|---|---|
| id | uuid (PK) | |
| cliente_id | uuid (FK → cliente) | |
| avaliacao_id | uuid (FK → avaliacao, único, opcional) | |
| indicador | text | `CSAT` ou `NPS` |
| pontuacao | smallint | |
| classificacao | text | `SATISFEITO`, `NEUTRO`, `INSATISFEITO` |
| criado_em | timestamptz | |

> **Ponto a validar:** a diferença entre `avaliacao` (nota individual) e `satisfacao` (indicador consolidado) é uma interpretação da equipe. O material lista as duas entidades sem detalhar.

## 3. Diagrama entidade-relacionamento **[Proposta]**

```mermaid
erDiagram
    CLIENTE ||--o{ COTACAO : solicita
    CLIENTE ||--o{ PEDIDO : faz
    COTACAO ||--o| PEDIDO : origina
    CLIENTE ||--o{ TICKET : abre
    PEDIDO ||--o{ TICKET : referencia
    TICKET ||--o{ ATENDIMENTO : possui
    PEDIDO ||--o{ SINISTRO : tem
    CLIENTE ||--o{ SINISTRO : registra
    CLIENTE ||--o{ AVALIACAO : realiza
    TICKET ||--o{ AVALIACAO : recebe
    PEDIDO ||--o{ AVALIACAO : recebe
    AVALIACAO ||--o| SATISFACAO : gera
    CLIENTE ||--o{ SATISFACAO : possui
```

## 4. Segurança dos dados

- `documento` (CPF/CNPJ) e `email` são dados pessoais: acesso restrito (ver [11_security.md](11_security.md)).
- Senhas e chaves do banco ficam apenas no `.env` local, nunca no GitHub.
