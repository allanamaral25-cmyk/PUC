# Instalador de Setup — Verificação do Ambiente

Script de verificação e instalação automática dos pré-requisitos para executar o ambiente Docker v6.

---

## ⚠️ IMPORTANTE — Abrir via Ubuntu (WSL)

Este projeto **deve ser aberto e executado dentro do Ubuntu (WSL)**, não diretamente no Windows.

### Como abrir o projeto no VS Code via Ubuntu:

```bash
# 1. Abra o terminal Ubuntu
# 2. Navegue até a pasta do projeto
cd /mnt/c/opt/dev/ambiente/v6

# 3. Abra o VS Code conectado ao WSL
code .
```

> O VS Code abrirá com a indicação **WSL: Ubuntu** no canto inferior esquerdo. Isso garante que o terminal integrado execute comandos no Linux e que o Docker funcione corretamente.

**Não abra** a pasta diretamente pelo Windows (`File → Open Folder`), pois o terminal integrado usará PowerShell/CMD e os comandos Docker/Linux não funcionarão.

---

## Script de Verificação

Copie e execute o script abaixo no terminal **Ubuntu (WSL)** para verificar se o ambiente está pronto:

```bash
# Verificar o ambiente (apenas relatório)
bash .github/scripts/check-setup.sh

# Verificar e corrigir automaticamente o que for possível
bash .github/scripts/check-setup.sh --fix
```

---

## O que o script verifica

| # | Verificação | Ação se ausente |
|---|------------|-----------------|
| 1 | Sistema é Linux (WSL) | Alerta para abrir via Ubuntu |
| 2 | Docker Engine instalado | Exibe comandos de instalação |
| 3 | Docker daemon rodando | Executa `sudo service docker start` |
| 4 | Permissão Docker (sem sudo) | Adiciona usuário ao grupo docker |
| 5 | Docker Compose disponível | Exibe comandos de instalação |
| 6 | Java instalado (8 e/ou 17) | Sugere instalação via SDKMAN |
| 7 | Maven instalado | Sugere instalação via SDKMAN |
| 8 | Git instalado | Instala via apt |
| 9 | Rede `net-integracao` existe | Cria a rede automaticamente |
| 10 | Imagem `wildfly-custom-jasper` existe | Sugere build via Dockerfile |
| 11 | Diretório `/opt/` existe | Cria o diretório |
| 12 | Arquivo `financial-services.conf` existe | Alerta para copiar |
| 13 | Fontes do sistema (Arial) | Sugere instalação de fontes MS |
| 14 | Memória disponível | Alerta se menor que 12 GB |

---

## Execução Manual (passo a passo)

Se preferir verificar manualmente, execute cada comando abaixo no terminal Ubuntu:

### 1. Verificar se está no WSL

```bash
uname -r
# Deve conter "microsoft" ou "WSL" no output
```

### 2. Docker

```bash
docker --version && echo "✅ Docker instalado" || echo "❌ Docker NÃO instalado"
docker ps > /dev/null 2>&1 && echo "✅ Docker daemon rodando" || echo "❌ Docker daemon parado — execute: sudo service docker start"
docker compose version && echo "✅ Docker Compose disponível" || echo "❌ Docker Compose NÃO instalado"
```

### 3. Java e Maven

```bash
java -version 2>&1 && echo "✅ Java instalado" || echo "❌ Java NÃO instalado"
mvn -version 2>&1 | head -1 && echo "✅ Maven instalado" || echo "❌ Maven NÃO instalado"
```

### 4. Rede Docker

```bash
docker network inspect net-integracao > /dev/null 2>&1 && echo "✅ Rede net-integracao existe" || echo "❌ Criando rede..." && docker network create net-integracao
```

### 5. Imagem WildFly

```bash
docker images wildfly-custom-jasper --format "{{.Repository}}:{{.Tag}}" | head -1 && echo "✅ Imagem wildfly-custom-jasper existe" || echo "❌ Execute: docker build -t wildfly-custom-jasper ."
```

### 6. Diretório e arquivo de configuração

```bash
[ -d "/opt/" ] && echo "✅ /opt/ existe" || echo "❌ Execute: sudo mkdir -p /opt/ && sudo chmod 777 /opt/"
[ -f "/opt/financial-services.conf" ] && echo "✅ financial-services.conf presente" || echo "❌ Copie o arquivo .conf para /opt/"
```

### 7. Fontes

```bash
fc-list | grep -iq arial && echo "✅ Fonte Arial instalada" || echo "⚠️  Fonte Arial ausente — execute: sudo apt install -y ttf-mscorefonts-installer && sudo fc-cache -f"
```
