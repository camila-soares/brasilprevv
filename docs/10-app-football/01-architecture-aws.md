# 01 – Arquitetura AWS (Web + Mobile + API)

## Objetivo

Definir a arquitetura alvo do **10 APP FOOTBALL** com serviços AWS obrigatórios e responsabilidades claras, cobrindo Web, Admin, Mobile, API, autenticação e billing.

## Domínios

- **Web (Next.js SSR)**: `https://10appfootball.com.br`
- **Admin (Next.js SSR)**: `https://10appfootball.com.br/admin`
- **API (HTTP API)**: `https://api.10appfootball.com.br`
- **Webhook Stripe**: `https://api.10appfootball.com.br/stripe/webhook`

## Componentes AWS (obrigatórios)

### Frontend Web/Admin
- **AWS Amplify Hosting** para Next.js (SSR).
- Um único app (monorepo ou repo separado) pode servir:
  - rotas públicas: `/`, `/pricing`, `/login`, `/auth/callback`
  - rotas protegidas do assinante: `/app/*`, `/billing`
  - rotas de admin: `/admin/*`

### Autenticação
- **Amazon Cognito User Pool**:
  - login por email/senha
  - login social **Google**
  - OAuth 2.0 com **Authorization Code Grant**

### API
- **Amazon API Gateway (HTTP API)**
- **AWS Lambda (Node.js)** como handlers

### Banco de dados
- **Amazon RDS PostgreSQL**
- A API (Lambdas) acessa o RDS:
  - preferencialmente via **VPC** + security groups
  - uso de **RDS Proxy** recomendado para pooling/conexões (serverless)

### Billing / Assinaturas
- **Stripe Billing** + **Stripe Checkout** + **Stripe Customer Portal**
- Webhooks do Stripe chegam na API (API Gateway -> Lambda):
  - `POST /stripe/webhook`

## Fluxos principais (alto nível)

### 1) Login (Web)
1. Usuário clica em “Entrar com Google” ou email/senha
2. Cognito autentica e redireciona para `/auth/callback`
3. Web obtém tokens e passa a chamar a API com `Authorization: Bearer <access_token>`
4. API valida token (JWKS do Cognito) e resolve o `sub` (cognito user id)
5. API garante existência do registro do usuário no Postgres (upsert por email/`sub`)

### 2) Compra de assinatura (Checkout)
1. Web/Mobile chama API: `POST /billing/checkout-session` informando `plan`
2. API cria/recupera Stripe Customer, cria Checkout Session, retorna `url`
3. Cliente abre a URL do Checkout
4. Stripe dispara `checkout.session.completed` no webhook
5. Webhook atualiza `subscriptions` no Postgres e libera acesso

### 3) Gestão de assinatura (Customer Portal)
1. Web/Mobile chama API: `POST /billing/portal-session`
2. API cria Portal Session e retorna `url`
3. Cliente gerencia cartão/cancelamento/faturas no portal
4. Stripe dispara eventos de atualização/cancelamento no webhook
5. Webhook mantém `subscriptions` sincronizada

## DNS e TLS (recomendado)

- Route 53 para zona `10appfootball.com.br`
- Certificados (ACM) para:
  - `10appfootball.com.br`
  - `api.10appfootball.com.br`
- O Amplify gerencia TLS para o domínio principal (conforme configuração do serviço)
- A API em API Gateway deve ter domínio customizado `api.10appfootball.com.br` + certificado ACM

## Observabilidade (mínimo)

- CloudWatch Logs para Lambdas
- Métricas de erro/latência no API Gateway
- Alertas (CloudWatch Alarms) para:
  - taxa de erro 5xx
  - throttling
  - falha de webhook (erros no handler)

## Segurança (mínimo obrigatório)

- Validar JWT do Cognito em todas as rotas protegidas
- Proteger endpoints admin por `role=admin` no banco
- Proteger acesso por **gating** (ver doc 06)
- Secrets (Stripe, DB) via **SSM Parameter Store** ou **Secrets Manager**
- Nunca logar tokens/segredos/PII sensível em texto puro

