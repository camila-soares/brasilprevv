# 10 – Runbook de Implantação (produção)

## Objetivo

Checklist operacional para publicar o 10 APP FOOTBALL em produção no domínio oficial, cobrindo AWS + Stripe.

## 1) DNS / Route53

- Garantir Hosted Zone no Route53 para `10appfootball.com.br`
- Anotar o `route53_zone_id`
- Garantir que o domínio esteja apontado para os nameservers do Route53

## 2) Infra (Cognito + API + RDS + domínio da API)

Provisionamento via Terraform:

- pasta: `infra/terraform`
- instruções: `infra/terraform/README.md`

Saídas importantes:
- `api_custom_domain` -> deve resolver para a API (A/ALIAS)
- `cognito_hosted_ui_domain` e `cognito_web_client_id`
- `cognito_issuer` (para validação JWT no backend)

## 3) Stripe (produtos, preços, portal, webhook)

No Stripe:
- criar produtos e preços mensais (Amador/Profissional/Premium)
- ativar Customer Portal (cartão/cancelamento/faturas)
- configurar webhook apontando para:
  - `POST https://api.10appfootball.com.br/stripe/webhook`
- assinar eventos:
  - `checkout.session.completed`
  - `customer.subscription.updated`
  - `customer.subscription.deleted`
  - `invoice.payment_failed`

## 4) Backend (Lambda Node.js)

- Implementar endpoints do contrato em `docs/10-app-football/openapi.yaml`
- Implementar validação JWT Cognito + RBAC + gating (`docs/10-app-football/06-access-gating-rbac.md`)
- Implementar webhook Stripe com verificação de assinatura (`docs/10-app-football/03-billing-stripe.md`)
- Conectar ao Postgres usando o schema (`docs/10-app-football/schema.sql`)

Após deploy do backend:
- configurar env vars do Stripe no Lambda
- validar `/health`
- validar recebimento de webhook (Stripe CLI e/ou modo teste)

## 5) Web (Next.js SSR no Amplify)

No Amplify Hosting:
- criar app Next.js (SSR)
- configurar domínio `10appfootball.com.br`
- configurar env vars do web:
  - Cognito (domain, client id, redirect)
  - API base URL (`https://api.10appfootball.com.br`)
- validar login Google e callback `/auth/callback`

## 6) Mobile (Expo / EAS)

- configurar deep links e OAuth com Cognito (client do mobile)
- build via EAS
- validar login Google e chamadas autenticadas para a API

## 7) Critérios de aceite (validação final)

- Login Google funcionar (web e mobile)
- Assinaturas Stripe ativas (checkout + portal)
- Webhook sincronizando `subscriptions` no Postgres
- Gating aplicado (blocked/plan/status)
- Admin funcional (listar, bloquear, exportar CSV)
- Web publicado no domínio oficial
- App mobile compilando

