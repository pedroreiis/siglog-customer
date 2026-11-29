# 13 — Plano de Testes de Carga

> **Legenda:** **[Oficial]** = definido no material do projeto · **[Proposta]** = sugestão da equipe, a validar.
> **Status:** apenas o plano. **Nenhum teste foi executado e não há resultados.**

## 1. Requisitos do material **[Oficial]**

- Ferramenta: **K6** ou **Apache JMeter**.
- Cenários: **normal**, **pico** e **extremo** (exemplo: 100, 500 e 1000 req/s).
- Métricas: latência média, p95, p99, throughput e taxa de erros.

## 2. Cenários

| Cenário | Taxa-alvo | Duração sugerida | Objetivo |
|---|---|---|---|
| Normal | 100 req/s | 5 min | Comportamento no uso cotidiano |
| Pico | 500 req/s | 5 min | Comportamento sob forte demanda |
| Extremo | 1000 req/s | 3 min | Encontrar o limite e como o sistema falha |

Duração e distribuição são **[Proposta]**.

## 3. Mix de requisições **[Proposta]**

| Operação | Peso |
|---|---|
| `GET /orders/{id}` | 40% |
| `GET /orders/{id}/tracking` | 25% |
| `POST /orders` | 10% |
| `POST /quotes` | 10% |
| `POST /tickets` | 10% |
| `POST /feedback` | 5% |

## 4. Critérios de aceitação **[Proposta, valores a definir]**

| Métrica | Meta sugerida |
|---|---|
| Taxa de erros | menor que 1% nos cenários normal e pico |
| Latência p95 | abaixo de 500 ms no cenário normal |
| Latência p99 | abaixo de 1 s no cenário normal |

> Estes limites são sugestões para discussão; devem ser ajustados com a equipe e o professor.

## 5. Exemplo de script K6 **[Proposta]**

```javascript
import http from 'k6/http';
import { check } from 'k6';

export const options = {
  scenarios: {
    normal: {
      executor: 'constant-arrival-rate',
      rate: 100, timeUnit: '1s', duration: '5m',
      preAllocatedVUs: 100, maxVUs: 300,
    },
  },
  thresholds: {
    http_req_failed: ['rate<0.01'],
    http_req_duration: ['p(95)<500', 'p(99)<1000'],
  },
};

const BASE_URL = __ENV.BASE_URL || 'http://localhost:8000';
const PEDIDO_ID = __ENV.PEDIDO_ID;
const TOKEN = __ENV.TOKEN;

export default function () {
  const res = http.get(`${BASE_URL}/orders/${PEDIDO_ID}`, {
    headers: { Authorization: `Bearer ${TOKEN}` },
  });
  check(res, { 'status 200': (r) => r.status === 200 });
}
```

Para os cenários de pico e extremo, altere `rate` e `duration`.

## 6. Relatório (a preencher após os testes)

| Cenário | Throughput | Latência média | p95 | p99 | Taxa de erros |
|---|---|---|---|---|---|
| Normal | — | — | — | — | — |
| Pico | — | — | — | — | — |
| Extremo | — | — | — | — | — |
