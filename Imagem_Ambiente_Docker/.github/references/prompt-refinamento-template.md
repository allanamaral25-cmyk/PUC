# Prompt para Montagem de Quadro de Refinamento

Use este prompt para criar quadros de refinamento técnico de forma estruturada e completa.

---

## Como Usar:

Forneça as seguintes informações:

1. **Contexto do Sistema**: Qual sistema/módulo está envolvido?
2. **Erro ou Comportamento Atual**: O que está acontecendo? Qual mensagem de erro?
3. **Comportamento Esperado**: O que deveria acontecer?
4. **Componentes Envolvidos**: Quais serviços, classes, tabelas estão envolvidos?
5. **Causa Raiz (se conhecida)**: Qual é a origem do problema?
6. **Responsável**: Nome do responsável pela tarefa

---

## Template do Quadro de Refinamento:

```markdown
| Seção | Responsável | Descrição |
|-------|-------------|-----------|
| **Problema(s)** | [Nome] | [Descrever o problema de forma clara: contexto, sintoma, mensagem de erro e impacto] |
| **Objetivo(s)** | [Nome] | [Descrever o que se pretende alcançar com a solução] |
| **Regra(s) de Negócio** | [Nome] | **RN01:** [Primeira regra de negócio]<br>**RN02:** [Segunda regra de negócio]<br>**RN03:** [Terceira regra de negócio] |
| **Critério(s) de Aceite** | [Nome] | **CA01:** [Primeiro critério de aceite - deve ser testável]<br>**CA02:** [Segundo critério de aceite]<br>**CA03:** [Terceiro critério de aceite] |
| **Impactos Técnicos** | [Nome] | **IT01:** [Primeiro impacto técnico - arquivo/componente a ser alterado]<br>**IT02:** [Segundo impacto técnico]<br>**IT03:** [Terceiro impacto técnico] |
```

## Exemplo 3 — Impactos Técnicos (Consignado SRCC — Validações):

| Seção | Responsável | Descrição |
|-------|-------------|-----------|
| **Impactos Técnicos** | [Seu Nome] | **IT01:** Ajustes na classe SrccAbstract.java para reforço das validações e tratamento de erros.<br>**IT02:** Atualização dos métodos de inclusão e construção de linha para garantir validações e mensagens adequadas.<br>**IT03:** Melhoria no registro de logs de erro via LogService.java |

---

## Diretrizes para Preenchimento:

### 📌 Problema(s):
- Descreva ONDE e QUANDO o erro ocorre
- Inclua mensagens de erro completas
- Explique o impacto para o usuário
- Pode incluir a causa raiz se conhecida

### 🎯 Objetivo(s):
- Foque no RESULTADO esperado
- Seja claro e direto
- Evite detalhar a solução técnica aqui

### 📋 Regra(s) de Negócio:
- Use numeração sequencial: RN01, RN02, RN03...
- Cada regra deve ser verificável
- Foque em regras de negócio, não em implementação
- Separe múltiplas regras com `<br>`

### ✅ Critério(s) de Aceite:
- Use numeração sequencial: CA01, CA02, CA03...
- Cada critério deve ser TESTÁVEL
- Descreva o comportamento esperado
- Pode incluir validações técnicas (banco de dados, logs, etc)
- Separe múltiplos critérios com `<br>`

### 🔧 Impactos Técnicos:
- Use numeração sequencial: IT01, IT02, IT03...
- Liste TODOS os artefatos que serão modificados
- Inclua: arquivos, classes, tabelas, configurações, dependências
- Seja específico sobre o tipo de alteração
- Separe múltiplos impactos com `<br>`

---

## Template Vazio para Copiar:

```markdown
| Seção | Responsável | Descrição |
|-------|-------------|-----------|
| **Problema(s)** | | |
| **Objetivo(s)** | | |
| **Regra(s) de Negócio** | | **RN01:** <br>**RN02:** <br>**RN03:** |
| **Critério(s) de Aceite** | | **CA01:** <br>**CA02:** <br>**CA03:** |
| **Impactos Técnicos** | | **IT01:** <br>**IT02:** <br>**IT03:** |
```
