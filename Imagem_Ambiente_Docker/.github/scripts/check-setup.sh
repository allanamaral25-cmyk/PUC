#!/usr/bin/env bash
# =============================================================================
# check-setup.sh — Verificação e preparação do ambiente v6
# =============================================================================
#
# ⚠️  IMPORTANTE: Execute este script DENTRO DO UBUNTU (WSL), não no Windows.
#     Para abrir o projeto no VS Code via Ubuntu:
#       cd /mnt/c/opt/dev/ambiente/v6 && code .
#
# Uso:
#   bash .github/scripts/check-setup.sh
#   bash .github/scripts/check-setup.sh --fix   (corrige automaticamente o que puder)
#
# =============================================================================

set -euo pipefail

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
NC='\033[0m'

AUTO_FIX=false
[[ "${1:-}" == "--fix" ]] && AUTO_FIX=true

PASS=0
FAIL=0
WARN=0

ok()   { echo -e "  ${GREEN}✅ $1${NC}"; ((PASS++)); }
fail() { echo -e "  ${RED}❌ $1${NC}"; ((FAIL++)); }
warn() { echo -e "  ${YELLOW}⚠️  $1${NC}"; ((WARN++)); }
info() { echo -e "  ${BLUE}ℹ️  $1${NC}"; }
header() { echo -e "\n${BOLD}━━━ $1 ━━━${NC}"; }

# =============================================================================
header "VERIFICAÇÃO DO AMBIENTE v6"
echo ""
echo -e "${YELLOW}╔════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${YELLOW}║  ⚠️  Este script deve ser executado DENTRO DO UBUNTU (WSL)    ║${NC}"
echo -e "${YELLOW}║                                                                ║${NC}"
echo -e "${YELLOW}║  Para abrir o projeto no VS Code via Ubuntu:                   ║${NC}"
echo -e "${YELLOW}║    cd /mnt/c/opt/dev/ambiente/v6 && code .                     ║${NC}"
echo -e "${YELLOW}╚════════════════════════════════════════════════════════════════╝${NC}"
echo ""

# =============================================================================
header "1. Sistema Operacional"
# =============================================================================

if grep -qiE "microsoft|wsl" /proc/version 2>/dev/null; then
    ok "Executando dentro do WSL (Ubuntu)"
else
    fail "NÃO está no WSL — abra o terminal Ubuntu e execute novamente"
    info "Dica: Abra o Terminal do Windows → selecione Ubuntu 24.04 LTS"
fi

# =============================================================================
header "2. Docker Engine"
# =============================================================================

if command -v docker &>/dev/null; then
    DOCKER_VERSION=$(docker --version 2>/dev/null | grep -oP '\d+\.\d+\.\d+' | head -1)
    ok "Docker instalado (v${DOCKER_VERSION})"
else
    fail "Docker NÃO instalado"
    info "Instale com:"
    info "  sudo apt-get update"
    info "  sudo apt-get install -y ca-certificates curl gnupg"
    info "  sudo install -m 0755 -d /etc/apt/keyrings"
    info "  curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg"
    info "  sudo chmod a+r /etc/apt/keyrings/docker.gpg"
    info "  echo \"deb [arch=\$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \$(. /etc/os-release && echo \$VERSION_CODENAME) stable\" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null"
    info "  sudo apt-get update"
    info "  sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin"
fi

# =============================================================================
header "3. Docker Daemon"
# =============================================================================

if docker ps &>/dev/null; then
    ok "Docker daemon está rodando"
else
    fail "Docker daemon NÃO está rodando"
    if $AUTO_FIX; then
        info "Tentando iniciar o Docker..."
        sudo service docker start
        sleep 2
        if docker ps &>/dev/null; then
            ok "Docker daemon iniciado com sucesso"
            ((FAIL--))
        else
            fail "Não foi possível iniciar o Docker"
        fi
    else
        info "Execute: sudo service docker start"
    fi
fi

# =============================================================================
header "4. Permissão Docker (sem sudo)"
# =============================================================================

if groups | grep -q docker; then
    ok "Usuário '$(whoami)' está no grupo docker"
else
    fail "Usuário '$(whoami)' NÃO está no grupo docker"
    if $AUTO_FIX; then
        info "Adicionando ao grupo docker..."
        sudo groupadd docker 2>/dev/null || true
        sudo usermod -aG docker "$USER"
        info "Execute 'newgrp docker' ou reinicie o terminal para aplicar"
    else
        info "Execute:"
        info "  sudo groupadd docker"
        info "  sudo usermod -aG docker \$USER"
        info "  newgrp docker"
    fi
fi

# =============================================================================
header "5. Docker Compose"
# =============================================================================

if docker compose version &>/dev/null; then
    COMPOSE_VERSION=$(docker compose version --short 2>/dev/null || docker compose version 2>/dev/null | grep -oP '\d+\.\d+\.\d+' | head -1)
    ok "Docker Compose disponível (v${COMPOSE_VERSION})"
elif command -v docker-compose &>/dev/null; then
    COMPOSE_VERSION=$(docker-compose --version | grep -oP '\d+\.\d+\.\d+' | head -1)
    ok "Docker Compose (standalone) disponível (v${COMPOSE_VERSION})"
else
    fail "Docker Compose NÃO instalado"
    info "O plugin docker-compose-plugin já deveria ter sido instalado com o Docker."
    info "Alternativa standalone:"
    info "  sudo curl -L \"https://github.com/docker/compose/releases/latest/download/docker-compose-\$(uname -s)-\$(uname -m)\" -o /usr/local/bin/docker-compose"
    info "  sudo chmod +x /usr/local/bin/docker-compose"
fi

# =============================================================================
header "6. Java"
# =============================================================================

JAVA_FOUND=false
if command -v java &>/dev/null; then
    JAVA_VERSION=$(java -version 2>&1 | head -1 | grep -oP '[\d._]+' | head -1)
    ok "Java instalado (${JAVA_VERSION})"
    JAVA_FOUND=true
else
    fail "Java NÃO instalado"
    info "Instale via SDKMAN:"
    info "  curl -s \"https://get.sdkman.io\" | bash"
    info "  source \"\$HOME/.sdkman/bin/sdkman-init.sh\""
    info "  sdk install java 17.0.13-tem"
    info "  sdk install java 8.0.265-open"
fi

if $JAVA_FOUND; then
    if java -version 2>&1 | grep -qE '"1\.8\.|"8\.'; then
        ok "Java 8 ativo"
    elif java -version 2>&1 | grep -qE '"17\.'; then
        ok "Java 17 ativo"
    else
        warn "Java ativo não é 8 nem 17 — alguns projetos podem não compilar"
        info "Troque com: sdk use java 8.0.265-open  ou  sdk use java 17.0.13-tem"
    fi
fi

# =============================================================================
header "7. Maven"
# =============================================================================

if command -v mvn &>/dev/null; then
    MVN_VERSION=$(mvn -version 2>/dev/null | head -1 | grep -oP '\d+\.\d+\.\d+' | head -1)
    ok "Maven instalado (v${MVN_VERSION})"
else
    fail "Maven NÃO instalado"
    info "Instale via SDKMAN: sdk install maven 3.9.6"
fi

if [ -f "$HOME/.m2/settings.xml" ]; then
    ok "Maven settings.xml encontrado (~/.m2/settings.xml)"
else
    warn "Maven settings.xml NÃO encontrado"
    info "Copie o settings.xml fornecido pela equipe para ~/.m2/settings.xml"
fi

# =============================================================================
header "8. Git"
# =============================================================================

if command -v git &>/dev/null; then
    GIT_VERSION=$(git --version | grep -oP '\d+\.\d+\.\d+')
    ok "Git instalado (v${GIT_VERSION})"
else
    fail "Git NÃO instalado"
    if $AUTO_FIX; then
        info "Instalando Git..."
        sudo apt-get install -y git
        ok "Git instalado"
        ((FAIL--))
    else
        info "Execute: sudo apt-get install -y git"
    fi
fi

# =============================================================================
header "9. Rede Docker (net-integracao)"
# =============================================================================

if docker network inspect net-integracao &>/dev/null; then
    ok "Rede 'net-integracao' existe"
else
    warn "Rede 'net-integracao' NÃO existe"
    if $AUTO_FIX; then
        info "Criando rede..."
        docker network create net-integracao
        ok "Rede 'net-integracao' criada"
        ((WARN--))
    else
        info "Execute: docker network create net-integracao"
    fi
fi

# =============================================================================
header "10. Imagem Docker (wildfly-custom-jasper)"
# =============================================================================

if docker images wildfly-custom-jasper --format "{{.Repository}}" 2>/dev/null | grep -q wildfly; then
    ok "Imagem 'wildfly-custom-jasper' existe"
else
    warn "Imagem 'wildfly-custom-jasper' NÃO encontrada"
    info "Execute na raiz do projeto: docker build -t wildfly-custom-jasper ."
fi

# =============================================================================
header "11. Diretório de Configuração"
# =============================================================================

if [ -d "/opt" ]; then
    ok "Diretório /opt/ existe"
else
    fail "Diretório /opt/ NÃO existe"
    if $AUTO_FIX; then
        info "Criando diretório..."
        sudo mkdir -p /opt/
        sudo chmod -R 777 /opt/
        ok "Diretório criado com permissões"
        ((FAIL--))
    else
        info "Execute: sudo mkdir -p /opt/ && sudo chmod -R 777 /opt/"
    fi
fi

if [ -f "/opt/financial-services.conf" ]; then
    ok "Arquivo financial-services.conf presente"
else
    fail "Arquivo financial-services.conf NÃO encontrado"
    info "Copie a partir do projeto:"
    info "  cp opt/financial-services.conf /opt/"
fi

# =============================================================================
header "12. Fontes do Sistema"
# =============================================================================

if fc-list 2>/dev/null | grep -iq arial; then
    ok "Fonte Arial instalada"
else
    warn "Fonte Arial NÃO encontrada (necessária para JasperReports)"
    if $AUTO_FIX; then
        info "Instalando fontes Microsoft..."
        echo "ttf-mscorefonts-installer msttcorefonts/accepted-mscorefonts-eula select true" | sudo debconf-set-selections
        sudo apt-get install -y ttf-mscorefonts-installer
        sudo fc-cache -f -v
        ok "Fontes instaladas"
        ((WARN--))
    else
        info "Execute: sudo apt install -y ttf-mscorefonts-installer && sudo fc-cache -f"
    fi
fi

# =============================================================================
header "13. Memória Disponível"
# =============================================================================

if command -v free &>/dev/null; then
    TOTAL_MEM_GB=$(free -g | awk '/^Mem:/{print $2}')
    AVAIL_MEM_GB=$(free -g | awk '/^Mem:/{print $7}')
    if [ "${TOTAL_MEM_GB}" -ge 12 ]; then
        ok "Memória total: ${TOTAL_MEM_GB} GB (disponível: ${AVAIL_MEM_GB} GB)"
    else
        warn "Memória total: ${TOTAL_MEM_GB} GB — recomendado mínimo 12 GB"
        info "Ajuste no Windows em %USERPROFILE%\\.wslconfig:"
        info "  [wsl2]"
        info "  memory=16GB"
        info "Depois: wsl --shutdown"
    fi
fi

# =============================================================================
header "14. Espaço em Disco"
# =============================================================================

if command -v df &>/dev/null; then
    DISK_AVAIL=$(df -h / | awk 'NR==2{print $4}')
    DISK_AVAIL_GB=$(df -BG / | awk 'NR==2{print $4}' | tr -d 'G')
    if [ "${DISK_AVAIL_GB}" -ge 20 ]; then
        ok "Espaço disponível: ${DISK_AVAIL}"
    else
        warn "Espaço disponível: ${DISK_AVAIL} — recomendado mínimo 20 GB"
    fi
fi

# =============================================================================
header "RESULTADO"
# =============================================================================

echo ""
echo -e "  ${GREEN}✅ Passou: ${PASS}${NC}"
echo -e "  ${YELLOW}⚠️  Avisos: ${WARN}${NC}"
echo -e "  ${RED}❌ Falhas: ${FAIL}${NC}"
echo ""

if [ "$FAIL" -eq 0 ] && [ "$WARN" -eq 0 ]; then
    echo -e "${GREEN}${BOLD}🎉 Ambiente pronto! Execute: docker compose up -d${NC}"
elif [ "$FAIL" -eq 0 ]; then
    echo -e "${YELLOW}${BOLD}⚡ Ambiente funcional, mas com avisos. Revise os itens acima.${NC}"
else
    echo -e "${RED}${BOLD}🚫 Ambiente NÃO está pronto. Corrija os itens marcados com ❌${NC}"
    if ! $AUTO_FIX; then
        echo -e "${BLUE}   Dica: execute com --fix para corrigir automaticamente o que for possível:${NC}"
        echo -e "${BLUE}   bash .github/scripts/check-setup.sh --fix${NC}"
    fi
fi

echo ""
