# 04 – Banco de Dados (Postgres)

## Objetivo

Definir o modelo mínimo em PostgreSQL para suportar:
- usuários (admin/user + bloqueio)
- assinaturas (plano + status + datas + ids Stripe)
- gating de acesso

## Tabelas (mínimo do briefing)

### `users`

- `id` (uuid, PK)
- `email` (texto, único)
- `role` (`admin` | `user`)
- `blocked` (boolean)
- `created_at` (timestamp)

### `subscriptions`

- `user_id` (uuid, FK -> users.id)
- `plan` (`free` | `amador` | `pro` | `premium`)
- `status` (`active` | `canceled` | `past_due` | `incomplete`)
- `current_period_end` (timestamp)
- `stripe_customer_id` (texto)
- `stripe_subscription_id` (texto)

## Índices e constraints (recomendado)

- `users.email` UNIQUE
- `subscriptions.user_id` UNIQUE (uma assinatura “corrente” por usuário)
- `subscriptions.stripe_customer_id` UNIQUE (quando não-null)
- `subscriptions.stripe_subscription_id` UNIQUE (quando não-null)

## Estado inicial ao criar usuário

Ao criar um usuário no sistema (após login Cognito):
- `users.role = 'user'`
- `users.blocked = false`
- `subscriptions.plan = 'free'`
- `subscriptions.status = 'active'`

> Nota: o plano Free não passa por Stripe. O sistema controla internamente.

## Script SQL (referência)

O arquivo `schema.sql` abaixo é a referência de criação:

- `docs/10-app-football/schema.sql`

