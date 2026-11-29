# 05 — Context Map

> **Legenda:** **[Oficial]** = definido no material do projeto · **[Proposta]** = sugestão da equipe, a validar com os outros Squads.

## 1. Bounded Contexts **[Oficial]**

Cada módulo do SIG-Log é dono do seu domínio:

| Contexto | Squad/Módulo |
|---|---|
| WMS | WMS e Estoque/CD |
| Fleet | Frota/Modais e Roteirização |
| Tracking | Rastreamento de Cargas e Telemetria IoT |
| Finance | Financeiro e Faturamento |
| HR | RH/Jornada e Escalonamento |
| **CRM (Customer)** | **CRM/SAC e Portal do Cliente — este projeto** |

## 2. Papel do CRM **[Oficial]**

O CRM é a **porta de entrada da plataforma**: a partir de um Pedido criado no Portal, o fluxo se propaga para WMS, Fleet, Tracking e Financeiro.

## 3. Mapa de relacionamentos

```
                    ┌───────────────┐
                    │  CRM Customer │  (este módulo)
                    └──────┬────────┘
        PedidoCriado       │        SinistroRegistrado
      ┌────────────┬───────┴─────┬──────────────┐
      ▼            ▼             ▼              │
   ┌─────┐   ┌──────────┐   ┌─────────┐         │
   │ WMS │   │ Finance  │◄──┴─────────┴─────────┘
   └──┬──┘   └──────────┘
      ▼
   ┌───────┐        ┌──────────┐
   │ Fleet │ ─────► │ Tracking │ ──► (status de rastreamento consultado pelo CRM)
   └───────┘        └──────────┘
```

| Relação | Direção | Padrão (proposta) | Origem |
|---|---|---|---|
| CRM → WMS | `PedidoCriado` | Publisher/Subscriber; CRM é fornecedor (*upstream*) | **[Oficial]** (evento e consumidor) |
| CRM → Finance | `PedidoCriado`, `SinistroRegistrado` | Publisher/Subscriber | **[Oficial]** (evento e consumidor) |
| WMS → Fleet → Tracking | fluxo logístico do pedido | Definido pelos outros Squads | **[Oficial]** (fluxo geral) |
| Tracking → CRM | consulta de rastreamento (UC05) | CRM consome API do Tracking, com camada anticorrupção | **[Proposta]** |
| CRM ↔ HR | sem integração identificada | — | **[Proposta]** |

## 4. Padrões de integração sugeridos **[Proposta]**

- **Published Language:** eventos e contratos OpenAPI publicados como linguagem comum.
- **Customer–Supplier:** o CRM é fornecedor para WMS e Finance; é cliente do Tracking.
- **Anti-Corruption Layer (ACL):** o CRM traduz o modelo do Tracking para o seu próprio, evitando acoplamento.

## 5. Pendências

- Validar com os outros Squads o formato real dos eventos e das APIs.
- Consultar o Event Catalog corporativo e o Context Map geral antes de implementar qualquer integração. **[Oficial]**
