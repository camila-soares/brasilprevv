# Implantação (AWS) – 10 APP FOOTBALL (Terraform)

Este diretório provisiona a base AWS do 10 APP FOOTBALL via Terraform:

- **Cognito User Pool** (email/senha + Google + Authorization Code Grant)
- **API Gateway HTTP API** + **Lambda (Node.js)** (inclui `/health` e `/stripe/webhook`)
- **RDS PostgreSQL** (baseline)
- **Domínio customizado da API**: `api.10appfootball.com.br` (ACM + Route53)

> Observação: o **Frontend Next.js (Amplify)** e o **App Mobile (Expo/EAS)** dependem de repositórios/build pipelines próprios; aqui fica a base de auth + API + banco + domínio da API.

## Pré-requisitos

- Terraform >= 1.6
- Credenciais AWS no ambiente (ex.: `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` ou SSO)
- Zona no Route53 do domínio `10appfootball.com.br` (precisa do `route53_zone_id`)

## Como rodar (passo-a-passo)

1) Entrar na pasta:

```bash
cd infra/terraform
```

2) Criar um arquivo `terraform.tfvars` (exemplo abaixo) e preencher:

```hcl
aws_region       = "sa-east-1"
environment      = "prod"
project_name     = "10appfootball"

route53_zone_id  = "ZXXXXXXXXXXXXXX"
domain_root      = "10appfootball.com.br"
api_subdomain    = "api"

cognito_domain_prefix = "10appfootball-prod"
google_client_id      = "REPLACE_ME"
google_client_secret  = "REPLACE_ME"

callback_urls = [
  "https://10appfootball.com.br/auth/callback",
  "http://localhost:3000/auth/callback",
]
logout_urls = [
  "https://10appfootball.com.br/",
  "http://localhost:3000/",
]

# RDS (recomendado: subnets privadas)
vpc_id              = "vpc-xxxxxxxx"
db_subnet_ids       = ["subnet-aaaa", "subnet-bbbb"]
db_instance_class   = "db.t4g.micro"
db_allocated_storage = 20
db_username         = "postgres"
db_password         = "REPLACE_ME"

# Para Lambda acessar RDS: habilite VPC + subnets com NAT para saída (Stripe)
lambda_vpc_enabled = true
lambda_subnet_ids  = ["subnet-aaaa", "subnet-bbbb"]
```

3) Inicializar e validar:

```bash
terraform init
terraform validate
terraform plan
```

4) Aplicar:

```bash
terraform apply
```

## Pós-apply (obrigatório)

- **Stripe secrets**: configurar no Lambda as env vars:
  - `STRIPE_SECRET_KEY`
  - `STRIPE_WEBHOOK_SECRET`
  - `STRIPE_PRICE_AMADOR_ID`
  - `STRIPE_PRICE_PRO_ID`
  - `STRIPE_PRICE_PREMIUM_ID`
  - `APP_WEB_URL` (ex.: `https://10appfootball.com.br`)

O Lambda criado aqui é um *skeleton* para receber webhook/health; a API completa deve ser implementada no backend Node.js conforme `docs/10-app-football/openapi.yaml`.

