# 03 – Billing (Stripe)

## Objetivo

Implementar assinatura recorrente mensal via **Stripe Billing**, com:
- **Stripe Checkout** para compra
- **Stripe Customer Portal** para autoatendimento
- **Webhooks** para sincronizar status no Postgres

## Produtos e preços (mensal)

Criar no Stripe (BRL):

- **10 APP FOOTBALL – Amador** – R$ 29,90
- **10 APP FOOTBALL – Profissional** – R$ 49,00
- **10 APP FOOTBALL – Premium** – R$ 59,00

O plano **Free** existe apenas no sistema (sem produto Stripe).

## Customer Portal (obrigatório)

Ativar Stripe Customer Portal com:
- atualização de cartão
- cancelamento
- faturas (invoices)

## Webhook

**Endpoint**: `POST https://api.10appfootball.com.br/stripe/webhook`

**Eventos** (obrigatórios):
- `checkout.session.completed`
- `customer.subscription.updated`
- `customer.subscription.deleted`
- `invoice.payment_failed`

### Verificação de assinatura do webhook

O handler deve:
- ler corpo bruto (`raw body`)
- validar assinatura com `STRIPE_WEBHOOK_SECRET`
- rejeitar requests inválidos com `400`

## Mapeamento Stripe -> DB

### Campos esperados

Em `subscriptions`:
- `stripe_customer_id`
- `stripe_subscription_id`
- `plan` (`amador` | `pro` | `premium` | `free`)
- `status` (`active` | `canceled` | `past_due` | `incomplete`)
- `current_period_end` (timestamp)

### Definição de status

Mapear `subscription.status` do Stripe para o status do sistema:
- `active` -> `active`
- `trialing` -> `active` (se usado)
- `canceled` -> `canceled`
- `unpaid`/`past_due` -> `past_due`
- `incomplete`/`incomplete_expired` -> `incomplete`

## Fluxo: criar Checkout Session

Endpoint sugerido: `POST /billing/checkout-session`

Entrada:
- `plan`: `amador` | `pro` | `premium`

Regras:
- validar gating e bloqueio (ex.: bloqueado não pode comprar)
- buscar usuário pelo token (Cognito)
- garantir `stripe_customer_id` (criar se não existir)
- criar checkout session em modo `subscription`
- usar `success_url` e `cancel_url` do Web/Mobile
- incluir metadados:
  - `user_id` (uuid do sistema)
  - `plan`

Saída:
- `url` da sessão

## Fluxo: criar Portal Session

Endpoint sugerido: `POST /billing/portal-session`

Regras:
- exige usuário autenticado
- requer `stripe_customer_id` existente
- retorna URL do portal

## Responsabilidade do webhook (fonte de verdade de status)

### checkout.session.completed

Ao receber:
- obter `customer` e `subscription` da sessão
- buscar subscription no Stripe
- identificar `user_id` via metadata (preferencial) ou lookup pelo customer id
- atualizar `subscriptions`:
  - `stripe_customer_id`
  - `stripe_subscription_id`
  - `plan` (do price/product id mapeado ou metadata)
  - `status`
  - `current_period_end`

### customer.subscription.updated

- atualizar status e `current_period_end`
- se trocar de plano (upgrade/downgrade): refletir em `plan`

### customer.subscription.deleted

- marcar `status=canceled`
- manter `plan` para histórico (opcional) ou setar `plan=free` (decisão do produto)
  - **recomendado**: manter `plan` anterior e usar status para gating

### invoice.payment_failed

- marcar status `past_due` (ou `incomplete`, dependendo do subscription status)

## Idempotência

Webhooks são reentregues. O handler deve ser idempotente:
- registrar `event.id` processado (tabela `stripe_events`) **ou**
- fazer upsert consistente com `stripe_subscription_id`

Se não houver `stripe_events`, a estratégia mínima é:
- sempre buscar o estado atual da subscription no Stripe
- persistir no DB (overwrite seguro)

## Variáveis de ambiente (mínimo)

- `STRIPE_SECRET_KEY`
- `STRIPE_WEBHOOK_SECRET`
- `STRIPE_PRICE_AMADOR_ID`
- `STRIPE_PRICE_PRO_ID`
- `STRIPE_PRICE_PREMIUM_ID`
- `APP_WEB_URL` (ex.: `https://10appfootball.com.br`)

