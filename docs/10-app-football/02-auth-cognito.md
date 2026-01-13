# 02 – Autenticação (Amazon Cognito)

## Requisitos obrigatórios

- **Amazon Cognito User Pool** com OAuth 2.0
- Login por **email/senha** e **Google**
- **Authorization Code Grant** (com PKCE no web/mobile quando aplicável)

## Configuração do User Pool

### App clients

Criar pelo menos dois App Clients (recomendado):

- **Web client (Next.js)**: para autenticação no domínio principal
- **Mobile client (Expo)**: para app nativo (deep link / redirect)

Ambos com:
- Authorization Code Grant habilitado
- (Recomendado) PKCE habilitado
- Scopes: `openid`, `email`, `profile`

### Provider Google

- Habilitar “Google” como Identity Provider no User Pool
- Configurar `Client ID` e `Client Secret` (Google Cloud Console)
- Mapear atributos:
  - email -> email
  - name -> name (opcional)

## URLs de callback / logout (Web)

**Callback URLs**:
- `https://10appfootball.com.br/auth/callback`
- `http://localhost:3000/auth/callback`

**Logout URLs**:
- `https://10appfootball.com.br/`
- `http://localhost:3000/`

## Fluxo web (Next.js)

1. Usuário inicia login (Hosted UI do Cognito ou SDK)
2. Redireciona para Cognito
3. Cognito retorna `code` para `/auth/callback`
4. Next.js troca `code` por tokens (token endpoint do Cognito)
5. Armazenar tokens de forma segura (preferencial: cookies httpOnly via rota BFF)
6. Chamadas para a API com `Authorization: Bearer <access_token>`

### Observação importante (SSR)

Como Next.js SSR precisa autenticação também no server-side, a abordagem mais estável é:
- Trocar `code` por tokens no backend do Next.js (API route)
- Persistir sessão em cookies httpOnly
- Repassar access token para a API conforme necessário

## Fluxo mobile (Expo / React Native)

Opções recomendadas:

- **OAuth no navegador do sistema** (AuthSession / WebBrowser)
- Redirect URI via deep link (ex.: `tenappfootball://auth/callback`)

O Mobile deve:
- obter `code`
- trocar por tokens
- armazenar tokens em storage seguro (SecureStore)
- chamar API com bearer token

## Integração com banco (Postgres)

O Cognito é **fonte de verdade de autenticação**, mas o sistema precisa de dados de autorização e gating no Postgres.

### Criação do usuário no Postgres

Ao primeiro request autenticado, a API deve:
- extrair do JWT:
  - `sub` (id do usuário no Cognito)
  - `email`
- fazer **upsert** em `users` por email (ou por `sub`, se houver coluna futura)
  - `role` default: `user`
  - `blocked` default: `false`
  - criar registro em `subscriptions` default: `plan=free`, `status=active` (ou status neutro)

> Nota: o modelo mínimo do briefing não inclui `cognito_sub` em `users`. Para robustez, recomenda-se adicionar `cognito_sub` único.

## Autorização (RBAC)

- `role=admin` permite rotas `/admin/*` na API
- `role=user` somente rotas de assinante

RBAC é aplicado na API (não no Cognito), usando a tabela `users`.

