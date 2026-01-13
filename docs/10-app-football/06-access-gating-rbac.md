# 06 – Regra de Acesso (Gating) e RBAC

## Objetivo

Definir a regra única de autorização para acesso ao sistema (assinante) e acesso administrativo.

## Gating (assinante)

Usuário pode acessar o sistema se:

- `users.blocked = false` **e**
- (`subscriptions.plan = 'free'` **ou** `subscriptions.status = 'active'`)

### Observações práticas

- `plan='free'` deve liberar acesso mesmo sem Stripe.
- Para planos pagos:
  - `status='active'` libera acesso
  - `status in ('canceled','past_due','incomplete')` bloqueia acesso

## RBAC (admin)

- `users.role = 'admin'`:
  - acesso a todas as rotas `/admin/*`
  - acesso a funcionalidades de bloqueio, exportação e visualização de assinantes
- `users.role = 'user'`:
  - sem acesso a rotas `/admin/*`

## Ordem de checagem recomendada na API

Para rotas protegidas:

1. Validar JWT Cognito (assinatura + exp + issuer/audience)
2. Resolver usuário no Postgres (criar se não existir)
3. Se rota admin:
   - validar `role=admin`
4. Se rota de assinante:
   - validar gating

## Motivos de negação (padronização)

- `401 Unauthorized`: token ausente/inválido
- `403 Forbidden`: uma destas condições:
  - usuário bloqueado (`blocked=true`)
  - assinatura sem permissão (`plan != free` e `status != active`)
  - rota admin sem `role=admin`

