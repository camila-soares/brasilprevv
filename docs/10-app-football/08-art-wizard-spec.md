# 08 – Wizard de Criação de Artes (sem “prompt longo”)

## Objetivo

Permitir que o usuário gere artes (imagens) a partir de seleção guiada e campos curtos, sem exigir que ele escreva prompts longos. O sistema monta o prompt final automaticamente a partir de um **modelo + variáveis**.

## Regras globais (todas as artes)

- **Brand bar fixa no lado esquerdo** com a marca “10 APP FOOTBALL”
- Visual moderno, limpo e esportivo
- Alta legibilidade (informações do evento sempre claras)
- Paleta:
  - Preto (base)
  - Branco (texto/contraste)
  - Dourado (somente detalhes: bordas, ícones ativos, badges)

## Campo 0 (sempre no topo)

- **"Descreva como você imagina a arte"** (opcional)
  - texto livre, até **300–500 caracteres**
  - usado como *refinamento* do estilo, nunca como substituto do template

## Passo 1 – Tipo da arte (cards com ícones)

Tipos (obrigatórios):
1. **Jogo** (amistoso ou campeonato)
2. **Convocação para jogo**
3. **Convocação para campeonato** (com lista de jogos)
4. **Treino**
5. **Apresentação em clube**
6. **Resultado do jogo**

### Regra

Ao selecionar o tipo:
- o sistema define campos obrigatórios do Passo 2
- sugere templates do layout (ex.: “placar central”, “agenda vertical”, “hero athlete”)

## Passo 2 – Dados (variáveis por tipo)

### 1) Jogo

Campos:
- título (default: “JOGO”)
- campeonato (opcional)
- categoria (default do perfil, editável)
- cidade (opcional)
- time A (default: clube do usuário)
- time B
- data
- hora
- estádio

### 2) Convocação para jogo

Campos:
- título (default: “CONVOCAÇÃO”)
- categoria (default do perfil, editável)
- lista de convocados (texto curto ou seleção de atletas do elenco)
- data/hora/estádio
- adversário (opcional)

### 3) Convocação para campeonato (múltiplos jogos)

Campos gerais:
- nome do campeonato
- categoria (default do perfil, editável)
- cidade-sede (opcional)

Lista de jogos (repeatable com botão **"+ Adicionar jogo"**):
Cada jogo contém:
- Time A (default: clube do usuário)
- “X” (fixo)
- Time B
- Data
- Hora
- Estádio
- Grupo/Rodada (opcional)

Opção no Passo 4 (saída):
- gerar **1 imagem única** com agenda completa **OU**
- gerar **1 imagem por jogo**

### 4) Treino

Campos:
- título (default: “TREINO”)
- categoria (default do perfil, editável)
- data
- hora
- local
- observações (opcional)

### 5) Apresentação em clube

Campos:
- título (default: “APRESENTAÇÃO”)
- nome do atleta
- posição (opcional)
- clube (default: clube do usuário)
- data (opcional)

### 6) Resultado do jogo

Campos:
- título (default: “RESULTADO”)
- campeonato (opcional)
- categoria (default do perfil, editável)
- Time A
- placar A
- Time B
- placar B
- data (opcional)
- estádio (opcional)
- “Destaques” (opcional: artilheiro, MVP etc.)

## Passo 3 – Estilo (perguntas rápidas)

### Cores

- cor principal
- cor secundária
- cor de detalhes

Defaults recomendados:
- principal: preto
- secundária: branco
- detalhes: dourado

### Toggles / chips

- **Adicionar animal?**
  - opções: Leão / Lobo / Águia / Tigre / Outro (texto curto)
- **Adicionar versículo bíblico?**
  - campo curto + sugestões (ex.: “Salmos 23:1”, “Josué 1:9”)
- **Adicionar frase sua?**
  - campo curto
- **Adicionar imagem extra?**
  - upload (ex.: escudo do clube, patrocinador, textura)

### Foto do atleta

- Selecionar do álbum / tirar foto
- **Remover fundo (PhotoRoom) ligado por padrão**
  - toggle para desligar

## Passo 4 – Prévia e geração

- Mostrar resumo dos dados (Passo 2) e estilo (Passo 3)
- Seleção de template sugerido (cards)
- Botão “Gerar arte”

Para “Convocação para campeonato”:
- escolher “imagem única” vs “uma por jogo”
- se “uma por jogo”: exibir lista e permitir reordenar jogos

## Prompt builder (motor de montagem)

### Estrutura recomendada do prompt final

O prompt final deve ser montado por blocos:

1. **Base (fixo)**: identidade visual e brand bar
2. **Tipo (template)**: layout e hierarquia de texto do tipo selecionado
3. **Variáveis**: times, data, local, etc.
4. **Estilo**: cores, elementos extras (animal/versículo/frase/imagem)
5. **Refinamento do Campo 0** (se houver): *somente* como ajuste de estilo

### Exemplo (pseudo-template, não literal)

- Base:
  - “poster esportivo moderno, fundo preto, textos brancos, detalhes dourados, brand bar esquerda com ‘10 APP FOOTBALL’”
- Tipo “Jogo”:
  - “layout com confronto central, times em lados opostos, data/hora/estádio em bloco inferior”
- Variáveis:
  - “Time A: {A} vs Time B: {B}, {data} {hora}, {estádio}”
- Extras:
  - “incluir animal {animal} em marca d’água discreta” (se marcado)
  - “incluir versículo {versiculo} em rodapé pequeno” (se marcado)

### Regras anti-ruído

- Limitar frases livres (Campo 0 / frase) a no máximo 1–2 linhas renderizadas.
- Se usuário inserir muito texto, truncar e avisar na UI antes de gerar.
- Nunca permitir que o texto livre sobrescreva regras fixas (brand bar, paleta, legibilidade).

## Templates sugeridos (mínimo)

Por tipo, oferecer ao menos 2 layouts:

- **Jogo**: “Confronto central” / “Diagonal dinâmica”
- **Convocação jogo**: “Lista lateral” / “Hero athlete + lista”
- **Convocação campeonato**: “Agenda vertical” / “Agenda cards”
- **Treino**: “Clean schedule” / “Strong title”
- **Apresentação**: “Hero portrait” / “Card de atleta”
- **Resultado**: “Placar gigante” / “Placar + destaques”

