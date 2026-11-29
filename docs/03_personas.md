# 03 — Personas, Matriz CSD e Mapa de Empatia

> **Todo o conteúdo deste documento é [Proposta]** da equipe. As personas são fictícias e devem ser validadas (idealmente com entrevistas ou pesquisa com usuários reais).

## 1. Personas

### Persona 1 — Marcos, comprador de logística (cliente corporativo)

| Item | Descrição |
|---|---|
| Perfil | 38 anos, analista de suprimentos em uma indústria média |
| Objetivos | Cotar fretes rápido, criar pedidos e saber onde está cada carga |
| Dores | Precisa ligar ou mandar e-mail para saber o status; cotações demoram; difícil comprovar avarias |
| Necessidades | Portal com cotação, pedido e rastreamento; histórico de pedidos |
| Comportamento | Usa computador no trabalho, espera respostas objetivas |

### Persona 2 — Juliana, atendente do SAC

| Item | Descrição |
|---|---|
| Perfil | 27 anos, atendente de suporte |
| Objetivos | Resolver chamados dentro do SLA com todas as informações do pedido |
| Dores | Precisa abrir vários sistemas para entender o caso; chamados sem contexto |
| Necessidades | Ver ticket, pedido e histórico de atendimento juntos |
| Comportamento | Rotina de muitos chamados por dia, valoriza telas simples |

### Persona 3 — Roberto, pequeno comerciante (cliente pessoa física/MEI)

| Item | Descrição |
|---|---|
| Perfil | 45 anos, vende produtos online e envia pedidos ocasionais |
| Objetivos | Enviar mercadorias com preço claro e saber se chegaram |
| Dores | Não entende prazos; tem receio de avaria e de não ser ressarcido |
| Necessidades | Interface simples, registro de sinistro fácil e acompanhável |
| Comportamento | Acessa pelo celular |

## 2. Matriz CSD (Certezas, Suposições e Dúvidas)

| Certezas | Suposições | Dúvidas |
|---|---|---|
| O módulo é a porta de entrada do SIG-Log | Clientes preferem autoatendimento a ligar para o SAC | Quais campos exatos a cotação precisa? |
| Existem 10 casos de uso definidos | Rastreamento em tempo real aumenta a satisfação | Como o Rastreamento expõe a posição (API ou evento)? |
| `PedidoCriado` vai para WMS e Financeiro | Notas de 1 a 5 bastam para medir satisfação | Qual o prazo de SLA dos tickets? |
| Banco PostgreSQL no Supabase | O cliente consegue anexar evidências no sinistro | Haverá upload de arquivos (fotos de avaria)? |

## 3. Mapa de Empatia (Persona 1 — Marcos)

| Dimensão | Descrição |
|---|---|
| **Pensa e sente** | "Preciso saber se a carga chega no prazo." Ansiedade com atrasos e avarias. |
| **Vê** | Concorrentes com rastreamento online; reclamações de clientes internos. |
| **Ouve** | Chefia cobrando prazos; colegas contando experiências ruins com transportadoras. |
| **Fala e faz** | Liga para o SAC; envia e-mails pedindo posição da carga. |
| **Dores** | Falta de informação, demora nas respostas, burocracia para sinistros. |
| **Ganhos** | Ver o status sem pedir; resolver chamados em um só lugar; ser ressarcido rápido. |
