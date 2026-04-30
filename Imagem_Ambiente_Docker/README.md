# Ambiente de Desenvolvimento — v6

Ambiente containerizado para desenvolvimento dos módulos **Financial Services v6**, utilizando **WildFly**, **Keycloak**, serviços Spring Boot e ferramentas auxiliares como Kafka e scripts Python.

---

## 🚀 Quick Start

Para quem já tem o ambiente configurado (WSL 2, Ubuntu, Docker, Java, Maven), siga estes passos:

```bash
# 1. Abra o terminal Ubuntu e navegue até o projeto
cd /mnt/c/opt/dev/ambiente/v6

# 2. Inicie o Docker (se ainda não estiver rodando)
sudo service docker start

# 3. Crie a rede externa (apenas na primeira vez)
docker network create net-integracao

# 4. Build da imagem WildFly customizada (apenas na primeira vez)
docker build -t wildfly-custom-jasper .

# 5. Suba o ambiente
docker compose up -d

# 6. Verifique se os containers estão rodando
docker compose ps

# 7. Acompanhe os logs do WildFly
docker compose logs -f wildfly
```

> **Aplicação disponível em:** http://localhost:8080
>
> ⚠️ **Não utilizar Docker Desktop.** O Docker é instalado diretamente dentro do Ubuntu (WSL).
> Edite arquivos pelo Windows normalmente, mas execute o Docker sempre pelo terminal Ubuntu.
>
> Primeira vez? Siga o guia completo a partir da [seção de pré-requisitos](#pré-requisitos).

---

## Pré-requisitos

| Requisito | Versão mínima | Observação |
|-----------|---------------|------------|
| **Windows 10/11** | 1903+ (build 18362) | Necessário para WSL 2 |
| **WSL 2** | — | Subsistema Windows para Linux |
| **Ubuntu (WSL)** | 24.04 LTS (recomendado) | Distribuição Linux dentro do WSL |
| **Docker Engine** | 20.x+ | Instalado **dentro do Ubuntu (WSL)** — não usar Docker Desktop |
| **Docker Compose** | v2.x+ | Plugin do Docker |
| **Java** | 8 e 17 | Via SDKMAN |
| **Maven** | 3.9.6+ | Via SDKMAN |
| **Git** | 2.x | Controle de versão |
| **VS Code** | Última versão | Com extensão Remote Development |

---

## 1. Instalando o WSL 2

### 1.1 Habilitar recursos do Windows

Antes de iniciar, ative os recursos necessários:

1. Abra **"Ativar ou desativar recursos do Windows"** na barra de pesquisa do Windows.
2. Marque as opções:
   - ✅ **Subsistema do Windows para Linux**
   - ✅ **Plataforma de Máquina Virtual**
   - ✅ **Plataforma do Hipervisor**
3. Clique em **OK** e **reinicie a máquina**.

### 1.2 Habilitar via PowerShell (Administrador)

Abra o **PowerShell como Administrador** e execute:

```powershell
# Habilitar o Subsistema do Windows para Linux
dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart

# Habilitar o recurso de Máquina Virtual
dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
```

> **Reinicie a máquina** após executar os comandos.

### 1.3 Atualizar o Kernel Linux

Baixe e instale o pacote de atualização do kernel Linux:

🔗 [Download do pacote de atualização do kernel (Etapa 4)](https://learn.microsoft.com/pt-br/windows/wsl/install-manual#step-4---download-the-linux-kernel-update-package)

Após baixar, execute o instalador com as opções padrão.

### 1.4 Definir WSL 2 como versão padrão

```powershell
wsl --set-default-version 2
```

### 1.5 Atualizar o WSL

```powershell
wsl --update
```

### 1.6 Verificar a instalação

```powershell
wsl --list --verbose
```

Certifique-se de que a coluna **VERSION** mostra **2**. Caso contrário:

```powershell
wsl --set-version Ubuntu 2
```

---

## 2. Instalando o Ubuntu

### 2.1 Instalar via Microsoft Store

1. Abra a **Microsoft Store**.
2. Pesquise **Ubuntu 24.04 LTS** e instale.
3. Pesquise **Terminal** e instale (se ainda não tiver).

### 2.2 Configurar usuário

Abra o **Terminal** e selecione a versão do **Ubuntu 24.04 LTS** instalada.

O sistema pedirá um **username** e **password**. A equipe sugere usar seu primeiro nome para ambos (para facilitar), mas fique à vontade para escolher outras credenciais.

### 2.3 Atualizar pacotes

```bash
sudo apt-get update
sudo apt-get upgrade -y
```

---

## 3. Instalando Java e Maven (SDKMAN)

### 3.1 Instalar dependências

```bash
sudo apt install -y zip unzip curl
```

### 3.2 Instalar o SDKMAN

```bash
curl -s "https://get.sdkman.io" | bash
source "$HOME/.sdkman/bin/sdkman-init.sh"
sdk version
```

### 3.3 Instalar Java e Maven

```bash
# Java 8 (para projetos legados e WildFly)
sdk install java 8.0.265-open

# Java 17 (para microserviços Spring Boot)
sdk install java 17.0.13-tem

# Maven
sdk install maven 3.9.6
```

Para alternar entre versões do Java:

```bash
sdk use java 8.0.265-open      # Trocar para Java 8
sdk use java 17.0.13-tem       # Trocar para Java 17
sdk default java 17.0.13-tem   # Definir padrão
```

### 3.4 Configurar Maven (`settings.xml`)

Acesse a pasta `.m2` e adicione o arquivo de configuração com as credenciais do repositório Maven corporativo:

```bash
mkdir -p ~/.m2
# Copie o settings.xml fornecido pela equipe para ~/.m2/settings.xml
```

> No Windows, a pasta equivalente fica em `C:\Users\seuUsuario\.m2`.

---

## 4. Instalando o VS Code

### 4.1 Download e instalação

🔗 [Download VS Code](https://code.visualstudio.com/download) — Baixe a versão **User Installer** para Windows.

### 4.2 Extensões obrigatórias

Instale as seguintes extensões no VS Code:

| Extensão | Descrição |
|----------|-----------|
| **Extension Pack for Java** | Suporte completo a Java |
| **Remote Development** | Permite usar o VS Code com o WSL |

> Com a extensão **Remote Development**, você pode abrir projetos diretamente dentro do WSL (`code .` no terminal Ubuntu).

---

## 5. Terminal ZSH (opcional, recomendado)

### 5.1 Instalar o ZSH e Oh My Zsh

```bash
# Instalar ZSH
sudo apt install -y zsh

# Verificar versão
zsh --version

# Instalar Oh My Zsh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
```

### 5.2 Configurar plugins e atalhos

Edite o arquivo de configuração:

```bash
code ~/.zshrc
```

Adicione os **plugins**:

```bash
plugins=(git z zsh-autosuggestions)
```

Adicione os **atalhos (alias)** úteis para o ambiente:

```bash
# Docker
alias iniciar="sudo service docker start"
alias dps="docker ps"
alias subir="docker-compose up -d"
alias parar="docker-compose down"
alias log="docker logs -f"

# Maven
alias construir="mvn clean install -U"

# Navegação
alias v6="cd / && cd mnt/c/opt/dev/ambiente/v6"
alias v6local="cd / && cd mnt/c/opt/dev/ambiente/v6-local"

# Utilitários
alias cls="clear"
alias update="sudo apt update"
alias upgrade="sudo apt upgrade"
alias atualizar="source ~/.zshrc"
alias configurar="code ~/.zshrc"
```

### 5.3 Instalar Zinit (gerenciador de plugins)

Adicione ao final do `~/.zshrc`:

```bash
### Zinit installer
if [[ ! -f $HOME/.local/share/zinit/zinit.git/zinit.zsh ]]; then
    command mkdir -p "$HOME/.local/share/zinit" && command chmod g-rwX "$HOME/.local/share/zinit"
    command git clone https://github.com/zdharma-continuum/zinit "$HOME/.local/share/zinit/zinit.git"
fi

source "$HOME/.local/share/zinit/zinit.git/zinit.zsh"
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit

zinit light zdharma/fast-syntax-highlighting
zinit light zsh-users/zsh-autosuggestions
zinit light zsh-users/zsh-completions
```

### 5.4 Variáveis de ambiente

Adicione ao final do `~/.zshrc`:

```bash
export PATH=$PATH:/usr/local/bin
export XSD_PATH=./data/TTB/AAAA

# SDKMAN (deve ser a última linha)
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"
```

Salvar e aplicar:

```bash
source ~/.zshrc
```

---

## 6. Instalando o Docker (dentro do Ubuntu/WSL)

### 6.1 Instalar dependências

```bash
# Atualizar pacotes
sudo apt-get update

# Instalar pacotes necessários
sudo apt-get install -y ca-certificates curl gnupg

# Importar chave GPG do Docker
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

# Adicionar repositório Docker
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Atualizar repositórios
sudo apt-get update
```

### 6.2 Instalar Docker Engine

```bash
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

### 6.3 Configurar permissões

```bash
sudo service docker start
sudo groupadd docker
sudo usermod -aG docker $USER
newgrp docker
```

### 6.4 Testar funcionamento

```bash
docker ps
docker compose version
```

### 6.5 Instalar Docker Compose (standalone — opcional)

Se preferir o comando `docker-compose` (com hífen) além de `docker compose`:

```bash
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose
docker-compose --version
```

Adicione ao `~/.zshrc`:

```bash
export PATH=$PATH:/usr/local/bin
source ~/.zshrc
```

---

## 7. Solução de Problemas com VPN

### Windows 10 — VPN BIG-IP (antiga)

```powershell
# 1. Com a VPN DESLIGADA, execute no Terminal do Windows:
netsh interface set interface "vEthernet (WSL)" disable

# 2. LIGUE a VPN

# 3. Execute no Terminal do Windows:
netsh interface set interface "vEthernet (WSL)" enable
```

### Windows 11 — VPN BIG-IP (antiga)

```powershell
# 1. Com a VPN DESLIGADA, execute no Terminal do Windows:
Disable-NetAdapter -Name "vEthernet (WSL (Hyper-V firewall))" -Confirm:$false -IncludeHidden

# 2. LIGUE a VPN

# 3. Execute no Terminal do Windows:
Enable-NetAdapter -Name "vEthernet (WSL (Hyper-V firewall))" -Confirm:$false -IncludeHidden
```

### VPN Cisco AnyConnect (nova)

Com a VPN **ligada**, execute no Terminal do Windows (PowerShell como Administrador):

```powershell
Get-NetAdapter | Where-Object {$_.InterfaceDescription -Match "CCC AnyConnect"} | Set-NetIPInterface -InterfaceMetric 4000

Get-NetIPInterface -InterfaceAlias "vEthernet (WSL (Hyper-V firewall))" | Set-NetIPInterface -InterfaceMetric 1
```

> Esses comandos ajustam a métrica de rede para que o WSL tenha prioridade de roteamento sobre a VPN.

---

## 8. Clonando o Repositório

No terminal Ubuntu, navegue até o diretório de trabalho e clone o projeto:

```bash
# Criar estrutura de diretórios (ajuste conforme necessário)
sudo mkdir -p /opt/dev/ambiente
cd /opt/dev/ambiente

# Clonar o repositório
git clone <URL_DO_REPOSITORIO> v6
cd v6
```

---

## 9. Estrutura do Projeto

```
v6/
├── Dockerfile                  # Imagem customizada WildFly + fontes JasperReports
├── docker-compose.yaml         # Orquestração dos serviços
├── artefatos/                  # WARs e EARs pré-compilados (quando não tiver o projeto local)
├── endpoint/                   # WSDLs dos serviços SOAP
├── keycloak/                   # Configuração de realm do Keycloak
├── logs/                       # Logs do WildFly (volume mapeado)
├── opt/                        # Arquivos .conf — configurar conforme ambiente (DSV, HML, ATD)
├── standalones/                # XMLs do WildFly — cada um aponta para um banco/ambiente
├── python/                     # Scripts auxiliares (liquidação, etc.)
└── .github/                    # Instruções, referências e scripts do Copilot
```

> 📖 Para detalhes completos de cada pasta, consulte `.github/instructions/estrutura-pastas.instructions.md`

---

## 10. Próximos Passos

Após subir o ambiente com o Quick Start, consulte os guias detalhados em `.github/instructions/`:

| Guia | Arquivo | Quando usar |
|------|---------|-------------|
| **Docker** | `docker.instructions.md` | Gerenciar containers, habilitar serviços opcionais, portas |
| **Standalone (WildFly)** | `standalone.instructions.md` | Trocar banco/ambiente, ajustar datasource, pool, logging |
| **Conf** | `conf.instructions.md` | Configurar URLs de serviços, Keycloak, Kafka, relatórios |
| **Microserviços SB** | `servicos-sb.instructions.md` | Compilar e executar qualquer SpringBoot |
| **SBPPPP** | `sbPPPP.instructions.md` | Instalação de fontes para JasperReports |
| **Setup do Ambiente** | `instalador-setup.instructions.md` | Verificar se tudo está instalado (`check-setup.sh`) |
| **Refinamento** | `refinamento.instructions.md` | Montar quadros de refinamento técnico |
| **Referências** | `referencias.instructions.md` | Links do Google Drive (especificações, configs, docs) |
| **Estrutura de Pastas** | `estrutura-pastas.instructions.md` | Mapa completo do projeto |

---

## 11. Contato e Suporte

Em caso de dúvidas, entre em contato com a equipe de desenvolvimento.
