# 10 — Observabilidade

> **Legenda:** **[Oficial]** = definido no material do projeto · **[Proposta]** = sugestão da equipe, a validar.
> **Status:** plano de telemetria. Nada aqui está implementado ainda.

## 1. Pilares **[Oficial]**

Todos os módulos devem emitir **logs estruturados**, **métricas** e **traces**, com instrumentação via **OpenTelemetry**, métricas para **Prometheus** e tracing para **Jaeger**, e dashboards no **Grafana**.

## 2. Logs

Formato JSON **[Oficial]**:

```json
{ "timestamp": "...", "service": "siglog-customer", "event": "PedidoCriado", "level": "INFO" }
```

Campos adicionais sugeridos **[Proposta]**: `correlationId`, `traceId`, `clienteId` (sem dados pessoais sensíveis) e `message`.

Níveis: `DEBUG`, `INFO`, `WARN`, `ERROR`. **Nunca** registrar senhas, tokens ou documentos completos.

## 3. Métricas

Exemplos do material **[Oficial]**: `requests_total`, `request_duration`, `errors_total`, `active_requests`.

Métricas de domínio sugeridas **[Proposta]**: `pedidos_criados_total`, `tickets_abertos_total`, `sinistros_registrados_total`, `avaliacoes_total`, `mensagens_publicadas_total`, `mensagens_falhas_total`.

## 4. Tracing distribuído

Exemplo de fluxo **[Oficial]**:

```
CRM → WMS → Fleet → Tracking → Financeiro
```

O `correlationId` do evento ([08_events.md](08_events.md)) acompanha a requisição entre módulos para permitir ver o fluxo completo no Jaeger. **[Proposta]**

## 5. Dashboards Grafana

**Comuns a todos os módulos [Oficial]:** requests/min, latência, taxa de erros, disponibilidade, mensagens processadas.

**Específicos do módulo [Oficial]:** clientes, tickets, sinistros, SLA, satisfação.

## 6. Pendências

- Definir a stack do backend para escolher as bibliotecas de instrumentação.
- Criar a pasta `monitoring/` (Prometheus e Grafana) quando houver implementação.
