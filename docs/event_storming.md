# Event Storming

> **Legenda:** **[Oficial]** = definido no material do projeto · **[Proposta]** = sugestão da equipe, a validar.
> Os eventos são oficiais. Comandos, atores, agregados, fluxos e políticas são **[Proposta]** e devem ser revisados pela equipe (idealmente em sessão de Event Storming real).

## 1. Atores **[Proposta]**

| Ator | Papel |
|---|---|
| Cliente | Usa o portal |
| Atendente SAC | Responde tickets e analisa sinistros |
| WMS | Sistema que reage a pedidos criados |
| Financeiro | Sistema que calcula frete, cobra e indeniza |
| Rastreamento | Sistema que fornece o status das cargas |

## 2. Eventos de domínio **[Oficial]**

`CotacaoSolicitada` · `PedidoCriado` · `ChamadoAberto` · `SinistroRegistrado` · `EntregaAvaliada` · `ClienteNotificado`

## 3. Fluxos

Formato: **Ator → Comando → Agregado → Evento → Política/Reação**

### 3.1 Cotação
Cliente → `SolicitarCotacao` → Cotacao → **CotacaoSolicitada** → (a definir quem calcula o valor estimado)

### 3.2 Pedido (fluxo central)
Cliente → `CriarPedido` → Pedido → **PedidoCriado** →
- Política: WMS inicia a separação. **[Oficial]**
- Política: Financeiro calcula o frete e gera a cobrança. **[Oficial]**
- Política: notificar o cliente → **ClienteNotificado** **[Proposta]**

### 3.3 Atendimento
Cliente → `AbrirAtendimento` → Ticket → **ChamadoAberto** → Atendente responde (registro em `Atendimento`)

### 3.4 Sinistro
Cliente → `RegistrarSinistro` → Sinistro → **SinistroRegistrado** →
- Política: Financeiro avalia estorno/indenização. **[Oficial]**
- Política: notificar o cliente → **ClienteNotificado** **[Proposta]**

### 3.5 Avaliação
Cliente → `AvaliarEntrega` → Avaliacao → **EntregaAvaliada**
Cliente → `AvaliarAtendimento` → Avaliacao (registro de satisfação)

### 3.6 Consultas (sem evento)
Cliente → `ConsultarPedido`, `ConsultarRastreamento`, `ConsultarSinistro`.

## 4. Linha do tempo resumida

```
Cliente cadastrado → Cotação solicitada → Pedido criado → [WMS/Financeiro reagem]
        → Entrega concluída → Entrega avaliada
        ↘ (a qualquer momento) Chamado aberto / Sinistro registrado
```

## 5. Regras de negócio levantadas

Ver as regras RN01 a RN08 em [02_requirements.md](02_requirements.md).

## 6. Pontos em aberto

- Quem calcula o valor estimado da cotação (Financeiro, Frota ou o próprio CRM)?
- O que dispara `ClienteNotificado` e por quais canais?
- Como o CRM fica sabendo que um pedido foi entregue (consulta ao Rastreamento ou evento)?
