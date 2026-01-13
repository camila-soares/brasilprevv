# 10 APP FOOTBALL – Especificação Técnica (Fonte de Verdade)

Este repositório contém a **especificação técnica completa** do sistema **10 APP FOOTBALL** (Web + Mobile + Admin + API + Billing), organizada para permitir implementação sem lacunas.

> **Domínio**: `https://10appfootball.com.br`  
> **Admin**: `https://10appfootball.com.br/admin`  
> **API**: `https://api.10appfootball.com.br`  
> **Webhook Stripe**: `https://api.10appfootball.com.br/stripe/webhook`

## Documentação

- **Visão geral e arquitetura AWS**: `docs/10-app-football/01-architecture-aws.md`
- **Autenticação (Amazon Cognito)**: `docs/10-app-football/02-auth-cognito.md`
- **Billing (Stripe Subscriptions + Portal + Webhooks)**: `docs/10-app-football/03-billing-stripe.md`
- **Modelo de dados (Postgres) + SQL**: `docs/10-app-football/04-database-postgres.md`
- **Contrato de API (OpenAPI)**: `docs/10-app-football/05-api-openapi.md` e `docs/10-app-football/openapi.yaml`
- **Regra de acesso (gating) e RBAC**: `docs/10-app-football/06-access-gating-rbac.md`
- **Admin (Web)**: `docs/10-app-football/07-admin-panel.md`
- **Wizard de criação de artes (sem prompt longo)**: `docs/10-app-football/08-art-wizard-spec.md`
- **Identidade visual / UI**: `docs/10-app-football/09-ui-style-guide.md`
- **Runbook de implantação (produção)**: `docs/10-app-football/10-deployment-runbook.md`

## Stack obrigatória (baseline)

- **Web**: Next.js (SSR) + deploy no AWS Amplify Hosting
- **Mobile**: React Native + Expo / Expo EAS
- **Auth**: Amazon Cognito User Pool + Google (Authorization Code Grant)
- **API**: API Gateway (HTTP API) + AWS Lambda (Node.js)
- **DB**: Amazon RDS PostgreSQL
- **Pagamentos**: Stripe Billing + Checkout + Customer Portal

## Planos (SaaS)

- **Free** (gratuito, limitado)
- **Amador**: R$ 29,90 / mês
- **Profissional**: R$ 49,00 / mês
- **Premium**: R$ 59,00 / mês

## Regra de acesso (resumo)

Usuário pode acessar o sistema se:

- `blocked = false` **e**
- (`plan = free` **ou** `status = active`)

---

Se você precisa iniciar a implementação, comece por:

1. `docs/10-app-football/01-architecture-aws.md` (infra + DNS + recursos)
2. `docs/10-app-football/02-auth-cognito.md` (fluxos web/mobile)
3. `docs/10-app-football/03-billing-stripe.md` (produtos, portal, webhooks)
4. `docs/10-app-football/05-api-openapi.md` + `openapi.yaml` (endpoints)

