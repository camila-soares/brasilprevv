# 05 – Contrato de API (OpenAPI)

## Objetivo

Definir endpoints mínimos para suportar:
- gating (assinante x admin)
- billing (checkout + portal)
- webhook Stripe
- administração (lista, bloqueio, exportação)

O contrato inicial está em:

- `docs/10-app-football/openapi.yaml`

## Autenticação

- Rotas protegidas exigem `Authorization: Bearer <access_token>` (Cognito)
- Webhook Stripe é autenticado via assinatura Stripe (não usa bearer)

## Convenções

- Respostas JSON
- Erros padronizados:
  - `401` sem token/ inválido
  - `403` bloqueado ou sem permissão (gating/RBAC)
  - `400` payload inválido

## Gating

Aplicar em todas as rotas do assinante:
- `blocked = false`
- `plan = free` **ou** `status = active`

Rotas admin exigem `role=admin`.

