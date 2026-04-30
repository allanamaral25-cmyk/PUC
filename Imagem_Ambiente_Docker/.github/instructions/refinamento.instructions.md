# Instruções — Quadro de Refinamento Técnico

Template padronizado para criação de quadros de refinamento técnico das tarefas de desenvolvimento v6.

---

## ⚠️ IMPORTANTE

O template de referência completo (com exemplos e diretrizes) está em:

📄 **`.github/references/prompt-refinamento-template.md`**

Utilize esse arquivo como base para montar refinamentos. Ele contém:
- Template com todas as seções (Problema, Objetivo, Regras de Negócio, Critérios de Aceite, Impactos Técnicos)
- Exemplos reais preenchidos
- Diretrizes detalhadas de como preencher cada seção
- Template vazio pronto para copiar

---

## Quando Usar

Utilize o quadro de refinamento para:

- Documentar bugs e correções antes de iniciar o desenvolvimento
- Refinamento técnico de novas funcionalidades ou melhorias
- Alinhar expectativas entre equipe de desenvolvimento e produto
- Registrar impactos técnicos e critérios de aceite testáveis

---

## Como Pedir ao Copilot para Gerar um Refinamento

Forneça ao Copilot as seguintes informações e peça para montar o quadro usando o template de referência:

```
Monte um quadro de refinamento técnico para o seguinte cenário:

- Sistema/Módulo: [ex: Sistema de Pedidos]
- Erro ou comportamento atual: [descrever o que acontece]
- Comportamento esperado: [descrever o que deveria acontecer]
- Componentes envolvidos: [serviços, classes, tabelas]
- Responsável: [nome]

Use o template em .github/references/prompt-refinamento-template.md
```

---

## Estrutura do Quadro

| Seção | O que preencher | Dica |
|-------|-----------------|------|
| **Problema(s)** | Onde e quando o erro ocorre, mensagem de erro, impacto | Seja específico — inclua mensagens de erro completas |
| **Objetivo(s)** | Resultado esperado (não a solução técnica) | Foque no "o quê", não no "como" |
| **Regra(s) de Negócio** | Regras que governam o comportamento (RN01, RN02...) | Cada regra deve ser verificável |
| **Critério(s) de Aceite** | Condições testáveis para aceitar a entrega (CA01, CA02...) | Pode incluir validações de banco, logs, etc. |
| **Impactos Técnicos** | Artefatos a serem alterados (IT01, IT02...) | Liste classes, tabelas, configs, dependências |

---
