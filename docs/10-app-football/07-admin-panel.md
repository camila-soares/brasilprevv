# 07 – Painel Administrativo (Web)

## Objetivo

Especificar as telas e ações obrigatórias do Admin.

## Acesso

- URL: `https://10appfootball.com.br/admin`
- Requer:
  - usuário autenticado (Cognito)
  - `users.role = 'admin'`

## Telas obrigatórias

### 1) Lista de usuários

Exibir tabela com:
- email
- role (admin/user)
- blocked (sim/não)
- created_at

Ações:
- bloquear/desbloquear (botão por linha)

Endpoint sugerido:
- `GET /admin/users`
- `POST /admin/users/{id}/block`
- `POST /admin/users/{id}/unblock`

### 2) Lista de assinantes

Exibir tabela com:
- email
- plan (free/amador/pro/premium)
- status (active/canceled/past_due/incomplete)
- current_period_end

Endpoint sugerido:
- `GET /admin/subscribers`

### 3) Exportar CSV

Botão para baixar CSV com usuários (e opcionalmente assinatura).

Endpoint sugerido:
- `GET /admin/export/users.csv`

## Regras de UX (mínimo)

- Confirmação antes de bloquear
- Feedback visual de status (badge)
- Paginação (se necessário), busca por email (recomendado)

