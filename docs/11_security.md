# 11 — Segurança

> **Legenda:** **[Oficial]** = definido no material do projeto · **[Proposta]** = sugestão da equipe, a validar.
> **Status:** plano de segurança. Nada aqui está implementado ainda.

## 1. Perguntas que o plano deve responder **[Oficial]**

Quais dados são sensíveis, quem pode acessar, como autenticar, como autorizar e como proteger as APIs. O pipeline deve executar **SonarQube** e **Trivy**.

## 2. Dados sensíveis **[Proposta]**

| Dado | Tabela | Tratamento |
|---|---|---|
| CPF/CNPJ | `cliente.documento` | Acesso restrito; não logar completo; mascarar em telas e respostas quando possível |
| E-mail e telefone | `cliente` | Acesso restrito ao próprio cliente e à equipe de atendimento |
| Endereço | `cliente`, `cotacao`, `pedido` | Acesso restrito |
| Conteúdo de chamados | `ticket`, `atendimento` | Pode conter dados pessoais; acesso restrito |
| Valores de cotação/sinistro | `cotacao`, `sinistro` | Acesso restrito ao cliente dono e ao Financeiro |

## 3. Autenticação **[Proposta]**

- Login com e-mail e senha (ou provedor de identidade da plataforma, se existir) e emissão de **token JWT** de curta duração.
- Senhas nunca armazenadas em texto puro (hash forte, como bcrypt ou argon2).
- A API recebe `Authorization: Bearer <token>`.

## 4. Autorização **[Proposta]**

| Perfil | Permissões |
|---|---|
| `CLIENTE` | Acessar apenas os próprios dados (cotações, pedidos, tickets, sinistros, avaliações) |
| `ATENDENTE` | Ver e responder tickets e sinistros de qualquer cliente |
| `ADMIN` | Administração do módulo |
| `SERVICO` | Contas de outros módulos que consomem a API (acesso mínimo necessário) |

Regra principal: **todo acesso a pedido, ticket ou sinistro verifica se o recurso pertence ao cliente autenticado** (evita acesso indevido a dados de terceiros).

## 5. Proteção das APIs **[Proposta]**

- HTTPS obrigatório.
- Validação de todos os dados de entrada (tipos, tamanhos, formatos).
- Consultas ao banco parametrizadas (contra injeção de SQL).
- Limite de requisições por cliente (*rate limiting*).
- Mensagens de erro sem detalhes internos.
- CORS restrito ao domínio do frontend.

## 6. Banco de dados e segredos

- Banco no Supabase: usar senha forte e **não** compartilhá-la pelo repositório.
- A **API de dados do Supabase está ativada**, então as tabelas do schema `public` ficam acessíveis pela internet com a chave pública (`anon key`). Quem protege os dados é o **Row Level Security (RLS)**. **[Proposta]**
- O [`database/schema.sql`](../database/schema.sql) já liga o RLS nas 8 tabelas **sem políticas**: por padrão, a chave pública não lê nem grava nada. O SQL Editor e a chave `service_role` continuam com acesso.
- **Pendente:** definir as políticas (quem lê e grava o quê) conforme a forma de autenticação escolhida. Será preciso ligar o cliente ao usuário autenticado (por exemplo, uma coluna `auth_user_id` em `cliente`). Até lá, o frontend não consegue acessar as tabelas pela API.
- **Políticas propostas** em [`database/policies.sql`](../database/policies.sql) (rascunho, ainda não testado em conjunto com o frontend), com estas premissas a validar com a equipe:
  - o login usa o **Supabase Auth**, e cada cliente se liga a um usuário pela coluna `cliente.auth_user_id`;
  - o **cliente** vê e cria apenas os próprios dados (cotações, pedidos, tickets, sinistros, avaliações);
  - o **atendente/admin** (usuário com `app_metadata.role` igual a `ATENDENTE` ou `ADMIN`, definido pelo painel do Supabase) vê todos os dados e atualiza tickets e sinistros;
  - status de pedido, valores de cotação e satisfação são gravados pelo backend com a `service_role`;
  - quem não está logado não acessa nada.
  - além das políticas, o script concede (`GRANT`) ao papel `authenticated` apenas as operações necessárias em cada tabela; sem isso o Supabase responde "permission denied" (erro encontrado no primeiro teste). O papel `anon` não recebe nenhuma permissão.
- A chave `anon` pode ser usada no frontend; a chave **`service_role` é secreta**: nunca no GitHub nem no código do frontend.
- O repositório é **público**: nada de senha, token ou chave privada. Use `.env` (ignorado pelo Git) e `.env.example` só com placeholders. Decisão da equipe.
- Se algum segredo for enviado por engano ao GitHub, **troque-o imediatamente**; apagar o commit não basta.

## 7. Pipeline DevSecOps **[Oficial]**

- **SonarQube:** análise estática de qualidade e segurança do código.
- **Trivy:** varredura de vulnerabilidades em dependências e imagens Docker.

## 8. LGPD **[Proposta]**

Coletar apenas o necessário, permitir correção/exclusão de dados a pedido do titular e registrar quem acessa dados pessoais.
