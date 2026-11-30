# SIG-Log Customer

**Squad 06 | Sistema de Gestão de Relacionamento com o Cliente**

O SIG-Log Customer é um projeto acadêmico voltado ao desenvolvimento de um módulo de CRM/SAC e Portal do Cliente, com o objetivo de melhorar a comunicação entre clientes e a organização, permitindo o acompanhamento de solicitações, cotações e chamados.

---

## 1. Sobre o projeto

O SIG-Log Customer tem como finalidade centralizar o relacionamento com os clientes em uma plataforma digital, facilitando o registro, o acompanhamento e a consulta de solicitações.

A aplicação busca oferecer uma experiência mais organizada, permitindo que os clientes acompanhem suas demandas e que a equipe responsável tenha acesso às informações necessárias para o atendimento.

### 1.1 Objetivo

Desenvolver uma solução que facilite o relacionamento entre a empresa e seus clientes, proporcionando maior organização, transparência e controle das solicitações.

### 1.2 Problema identificado

A falta de centralização das informações pode dificultar o acompanhamento de solicitações, gerar falhas de comunicação e tornar o atendimento menos eficiente.

O SIG-Log Customer propõe uma plataforma para organizar essas informações e facilitar o contato entre as partes.

---

## 2. Funcionalidades e casos de uso

O projeto contempla os seguintes casos de uso:

| Código | Caso de uso | Descrição |
|---|---|---|
| UC01 | Cadastro de cliente | Permite que o cliente realize seu cadastro na plataforma. |
| UC02 | Login | Permite que o usuário acesse sua conta. |
| UC03 | Visualização do portal | Permite acessar as funcionalidades disponíveis. |
| UC04 | Registro de solicitação | Permite registrar novas solicitações. |
| UC05 | Acompanhamento de solicitação | Permite consultar o andamento das solicitações. |
| UC06 | Solicitação de cotação | Permite registrar pedidos de cotação. |
| UC07 | Acompanhamento de cotação | Permite consultar informações sobre cotações. |
| UC08 | Abertura de chamado | Permite registrar chamados de atendimento. |
| UC09 | Acompanhamento de chamado | Permite consultar o andamento dos chamados. |
| UC10 | Gerenciamento das informações | Permite organizar os registros relacionados ao atendimento. |

---

## 3. Tecnologias utilizadas

As tecnologias consideradas no desenvolvimento do projeto estão organizadas abaixo.

### 3.1 Tecnologias utilizadas na implementação

- **HTML5:** estrutura das páginas.
- **CSS3:** estilização e organização visual.
- **JavaScript:** funcionalidades e interações do frontend.
- **PostgreSQL:** sistema gerenciador de banco de dados.
- **Supabase:** plataforma utilizada para hospedagem do banco de dados e autenticação.
- **Git e GitHub:** controle de versão e hospedagem do código-fonte.
- **Visual Studio Code:** ambiente de desenvolvimento.

### 3.2 Tecnologias previstas ou propostas

As tecnologias abaixo fazem parte do planejamento arquitetural e poderão ser utilizadas em etapas futuras:

- **OpenAPI 3.0.3:** documentação de contratos de API.
- **RabbitMQ ou Kafka:** comunicação por eventos.
- **Docker e Docker Compose:** conteinerização e gerenciamento dos serviços.
- **GitHub Actions:** automação de integração e entrega contínua.
- **Backend próprio:** camada de serviços e regras de negócio, ainda não implementada.

---

## 4. Arquitetura do sistema

O projeto possui uma arquitetura-alvo organizada em camadas, com separação entre apresentação, regras de negócio e persistência de dados.

A proposta considera:

- Frontend responsável pela interface e interação com o usuário.
- Backend responsável pelas regras de negócio e comunicação com os serviços.
- Banco de dados responsável pelo armazenamento das informações.
- APIs REST para comunicação entre os componentes.
- Eventos para integração entre serviços, quando aplicável.

### 4.1 Estado atual da arquitetura

Na implementação atual, o frontend desenvolvido em HTML, CSS e JavaScript realiza comunicação diretamente com o Supabase.

O Supabase é responsável pela autenticação e pelas operações de leitura e gravação de dados.

**Importante:** a arquitetura em camadas e a existência de um backend próprio fazem parte da arquitetura planejada. Não devem ser consideradas funcionalidades já implementadas.

---

## 5. Estrutura do repositório

A estrutura principal do projeto está organizada da seguinte maneira:

```text
siglog-customer/
│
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
│
├── frontend/
│   ├── index.html
│   ├── styles.css
│   └── app.js
│
├── database/
│   ├── schema.sql
│   └── policies.sql
│
├── openapi.yaml
├── .gitignore
└── README.md

## 6. Como instalar

### 6.1 Pré-requisitos

Para executar o projeto, é necessário possuir:

- Git instalado.
- Python 3 instalado.
- Navegador atualizado.
- Editor de código, preferencialmente Visual Studio Code.
- Projeto configurado no Supabase.

Não é necessário instalar o PostgreSQL localmente para executar a aplicação, pois o banco de dados utilizado está hospedado no Supabase.

### 6.2 Clonando o repositório

Utilize o terminal para clonar o projeto:

```bash
git clone https://github.com/pedroreiis/siglog-customer.git
```

Entre no diretório:

```bash
cd siglog-customer
```

---

## 7. Como executar o frontend

O frontend pode ser executado utilizando o servidor HTTP simples disponibilizado pelo Python.

### 7.1 Acessando a pasta

```bash
cd frontend
```

### 7.2 Iniciando o servidor

```bash
python3 -m http.server 8000
```

### 7.3 Acessando a aplicação

Abra o navegador e acesse:

```text
http://localhost:8000
```

A aplicação será disponibilizada localmente.

### 7.4 Encerrando o servidor

Para interromper a execução, utilize:

```text
CTRL + C
```

---

## 8. Configuração do Supabase

O projeto utiliza o Supabase para disponibilizar o banco de dados PostgreSQL e os recursos de autenticação.

Para configurar a aplicação em outro ambiente, siga as etapas abaixo.

### 8.1 Criando o projeto

1. Acesse o site oficial do Supabase: https://supabase.com/
2. Entre na sua conta.
3. Crie um novo projeto.
4. Defina as configurações solicitadas pela plataforma.
5. Aguarde a inicialização do banco de dados.

### 8.2 Configurando o banco de dados

No painel do Supabase:

1. Acesse o SQL Editor.
2. Localize o arquivo `database/schema.sql` no repositório.
3. Confira o conteúdo do arquivo.
4. Execute o script SQL conforme a configuração do projeto.

O arquivo contém a estrutura proposta para as tabelas do sistema.

### 8.3 Configurando as políticas de acesso

O projeto possui o arquivo:

```text
database/policies.sql
```

Esse arquivo reúne instruções relacionadas às políticas de segurança e acesso aos dados.

Antes de executar, é necessário verificar se o conteúdo corresponde à estrutura atual do banco e se as políticas estão adequadas aos usuários e às operações permitidas.

A configuração de segurança deve ser validada no ambiente do Supabase.

### 8.4 Configurando a conexão no frontend

O arquivo responsável pela aplicação é:

```text
frontend/app.js
```

A configuração de conexão com o Supabase deve utilizar os dados do projeto:

- URL do projeto Supabase.
- Chave pública apropriada para uso no frontend.

Esses dados podem ser encontrados no painel do Supabase, na área de configurações da API.

**Atenção:** nunca coloque a chave `service_role` no frontend ou em arquivos públicos do repositório. Utilize somente a chave pública apropriada e configure corretamente as políticas de acesso.

### 8.5 Autenticação

O projeto utiliza o recurso Supabase Auth para operações de autenticação, incluindo cadastro e login de usuários.

A autenticação é integrada ao frontend por meio da configuração do Supabase.

### 8.6 Segurança

A segurança dos dados depende da configuração adequada das políticas de Row Level Security (RLS).

É necessário garantir que cada usuário tenha acesso somente às informações permitidas pelas regras de negócio.

A validação deve considerar:

- Usuários autenticados.
- Permissões de leitura.
- Permissões de inserção.
- Permissões de atualização.
- Restrições de acesso aos dados de outros usuários.

### 8.7 Observação sobre a configuração

As credenciais e configurações devem corresponder ao projeto Supabase utilizado pela equipe.

A execução da aplicação depende da configuração correta da conexão e da existência das estruturas necessárias no banco de dados.

---

## 9. Banco de dados

O banco de dados do SIG-Log Customer utiliza PostgreSQL, hospedado por meio do Supabase.

O projeto possui scripts SQL responsáveis pela definição da estrutura e das políticas de acesso.

### 9.1 Estrutura

O arquivo principal de estruturação é:

```text
database/schema.sql
```

Ele contém as definições das tabelas e dos elementos necessários para o armazenamento das informações.

### 9.2 Políticas de segurança

O arquivo:

```text
database/policies.sql
```

Contém instruções relacionadas às políticas de acesso e segurança.

As políticas precisam ser revisadas e validadas de acordo com a estrutura efetivamente utilizada no banco.

### 9.3 Gerenciamento

O gerenciamento do banco pode ser realizado pelo painel do Supabase, incluindo o SQL Editor e as ferramentas de administração disponibilizadas pela plataforma.

---

## 10. Documentação técnica

O repositório possui documentos destinados a registrar os requisitos, as decisões arquiteturais, os processos e as especificações técnicas do sistema.

Entre os materiais documentados estão:

- Requisitos funcionais e não funcionais.
- Casos de uso.
- Mapeamento de contexto.
- Event Storming.
- Contratos de integração.
- Documentação do banco de dados.
- Especificação OpenAPI.

Os documentos podem ser encontrados no diretório:

```text
docs/
```

A especificação da API está disponível em:

```text
openapi.yaml
```

**Observação:** a documentação de APIs e integrações representa a especificação planejada. Sua existência não significa que todos os serviços e integrações estejam implementados.

---

## 11. Status do desenvolvimento

O desenvolvimento está dividido em documentação, frontend e banco de dados.

A tabela apresenta o estado geral das atividades conforme a implementação atual e as informações documentadas pela equipe.

| Componente | Situação |
|---|---|
| Estrutura inicial do projeto | Implementada |
| Documentação do projeto | Em revisão |
| README | Em atualização |
| Frontend | Implementado |
| Interface HTML e CSS | Implementada |
| Funcionalidades JavaScript | Implementadas |
| Integração com Supabase | Implementada |
| Cadastro e login | Implementados |
| Banco de dados PostgreSQL | Estruturado |
| Scripts SQL | Disponíveis |
| Políticas RLS | Necessitam validação final |
| Backend próprio | Não implementado |
| API REST própria | Não implementada |
| OpenAPI | Documentada |
| RabbitMQ ou Kafka | Pendente |
| Docker | Pendente |
| Testes automatizados | Pendente |
| CI/CD | Pendente |
| Observabilidade | Pendente |
| Testes de carga com K6 | Pendente |

O funcionamento das operações deve ser validado por meio de testes no ambiente configurado da aplicação.

---

## 12. Equipe

O projeto é desenvolvido pelo Squad 06.

| Integrante | Responsabilidade |
|---|---|
| Pedro Reis | Documentação e README |
| Lucas Ravioli | Banco de dados |
| João Neves | Frontend |

As atividades são desenvolvidas de forma colaborativa, com divisão de responsabilidades entre documentação, interface e banco de dados.

---

## 13. Considerações finais

O SIG-Log Customer é um projeto acadêmico que busca desenvolver uma solução para melhorar a organização e o gerenciamento do relacionamento com clientes.

A implementação atual contempla uma interface web integrada ao Supabase, com recursos de autenticação e persistência de dados.

As próximas etapas envolvem a revisão da documentação, a validação das políticas de segurança, a evolução da arquitetura e a implementação das funcionalidades planejadas.

O projeto permanece em desenvolvimento, com possibilidade de expansão de acordo com os requisitos definidos pela equipe.

---

**Repositório oficial:**
https://github.com/pedroreiis/siglog-customer

**Projeto:** SIG-Log Customer
**Equipe:** Squad 06
