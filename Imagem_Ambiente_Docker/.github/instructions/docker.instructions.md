# Guia de Execução — Docker Compose

Instruções completas para build, execução e gerenciamento dos containers Docker do ambiente v6.

---

## Pré-requisitos

Antes de iniciar, verifique se os seguintes itens estão instalados e funcionando:

```bash
# Docker Engine e Compose
docker --version          # Docker 20.x+
docker compose version    # Compose v2.x+

# Confirmar que o Docker está rodando
docker info
```

> Se estiver usando WSL 2, certifique-se de que a integração com Docker Desktop está habilitada.

---

## 1. Preparação Inicial (primeira vez)

### 1.1 Criar a rede externa

O `docker-compose.yaml` depende de uma rede externa chamada `net-integracao`. Ela deve ser criada **uma única vez**:

```bash
docker network create net-integracao
```

> Essa rede permite comunicação entre containers de diferentes `docker-compose.yaml` (ex: módulos de integração).

### 1.2 Build da imagem WildFly customizada

A imagem `wildfly-custom-jasper` é baseada em `allanamaral/wildfly` com fontes adicionais para JasperReports:

```bash
docker build -t wildfly-custom-jasper .
```

> Execute novamente apenas se o `Dockerfile` for alterado.

### 1.3 Verificar imagens dos microserviços

Os microserviços (ex: `sbPPPP`) utilizam imagens que devem estar disponíveis localmente. Verifique:

```bash
docker images | grep -E "wildfly-custom-jasper|sbPPPP"
```

Se a imagem `sbPPPP` não existir, faça o build ou pull conforme o repositório do microserviço.

---

## 2. Subindo o Ambiente

### 2.1 Subir todos os serviços ativos

```bash
docker compose up -d
```

O flag `-d` executa em modo **detached** (segundo plano). Os serviços ativos por padrão são:

| Serviço | Container | Imagem |
|---------|-----------|--------|
| WildFly | `wildfly_credito` | `wildfly-custom-jasper` |
| SBPPPP | `sbPPPP` | `sbPPPP` |

### 2.2 Subir um serviço específico

```bash
docker compose up -d wildfly
docker compose up -d sbPPPP
```

### 2.3 Verificar status dos containers

```bash
docker compose ps
```

Saída esperada:

```
NAME              IMAGE                  STATUS          PORTS
wildfly_credito   wildfly-custom-jasper   Up 2 minutes    0.0.0.0:8080->8080, 0.0.0.0:8787->8787, 0.0.0.0:9990->9990
sbPPPP       sbPPPP            Up 2 minutes    0.0.0.0:5005->5005, 0.0.0.0:40016->40016
```

---

## 3. Mapa de Portas

### Serviços ativos por padrão

| Porta Host | Porta Container | Serviço | Uso |
|------------|-----------------|---------|-----|
| `8080` | `8080` | WildFly | Aplicações web (HTTP) |
| `9990` | `9990` | WildFly | Console administrativo |
| `8787` | `8787` | WildFly | Debug remoto (JDWP) |
| `40016` | `40016` | SBPPPP | API do microserviço |
| `5005` | `5005` | SBPPPP | Debug remoto (JDWP) |

### Serviços opcionais (quando habilitados)

| Porta Host | Porta Container | Serviço | Uso |
|------------|-----------------|---------|-----|
| `7080` | `7080` | Keycloak | Console web (HTTP) |
| `7443` | `7443` | Keycloak | Console web (HTTPS) |
| `29092` | `29092` | Kafka | Broker (acesso externo) |
| `8083` | `8083` | Kafka Connect | API REST |
| `8889` | `8080` | Kafka UI | Interface web |
| `2181` | `2181` | Zookeeper | Coordenação Kafka |
| `40014` | `40014` | SBCalculo | API do microserviço |
| `40013` | `40013` | SBEfetivacao | API do microserviço |
| `40021` | `40021` | SBConsignado | API do microserviço |
| `50025` | `50025` | SBIntegrador | API do microserviço |

---

## 4. Redes Docker

O ambiente utiliza duas redes:

| Rede | Tipo | Descrição |
|------|------|-----------|
| `dev-network` | bridge (interna) | Comunicação entre os serviços do compose |
| `net-integracao` | bridge (externa) | Comunicação com containers de outros composes |

O WildFly está conectado em **ambas** as redes. Os demais serviços estão apenas na `dev-network`.

---

## 5. Volumes e Mapeamentos

### 5.1 Artefatos (WARs / EARs)

Os artefatos podem vir de duas origens:

#### a) Pasta `artefatos/` (pré-compilados)

```yaml
- ./artefatos/portal-web.war:/opt/jboss/wildfly/standalone/deployments/portal-web.war
```

#### b) Build local Maven (`target/`)

```yaml
- ./../../v6-oficial/TBjCCCC/target/cccc.war:/opt/jboss/wildfly/standalone/deployments/cccc.war
```

> **Para habilitar/desabilitar** um artefato, comente (`#`) ou descomente a linha correspondente no `docker-compose.yaml`.

### 5.2 Configuração

```yaml
# Arquivo de configuração da aplicação
- ./opt/financial-services.conf:/opt/financial-services.conf

# Standalone do WildFly (datasources, logging, etc.)
- ./standalones/standalone_ora_dsv.xml:/opt/jboss/wildfly/standalone/configuration/standalone.xml

# Logs do servidor
- ./logs:/opt/jboss/wildfly/standalone/log
```

### 5.3 Estrutura de volumes esperada

```
v6/
├── artefatos/                ← WARs/EARs pré-compilados
├── opt/                      ← financial-services.conf
├── standalones/              ← standalone*.xml
├── logs/                     ← Logs do WildFly (criado automaticamente)
└── ../../v6-oficial/         ← Projetos Maven com build local (opcional)
```

---

## 6. Habilitando Serviços Opcionais

Os serviços comentados no `docker-compose.yaml` podem ser habilitados removendo os `#`.

### 6.1 Keycloak

1. Descomente o bloco `keycloak:` (linhas 69–99).
2. Execute:

```bash
docker compose up -d keycloak
```

3. Acesse: http://localhost:7080 (usuário: `tb` / senha: `tb`)

### 6.2 Kafka (Zookeeper + Broker + Connect + UI)

1. Descomente os blocos `zookeeper:`, `kafka:`, `kafka-connect:` e `kafka-ui:`.
2. Coloque os JARs de drivers JDBC na pasta `kafka/`:
   - `ojdbc8-19.7.0.0.jar`
   - `mssql-jdbc-8.4.1.jre8.jar`
   - `kafka-connect-jdbc-10.7.4.jar`
3. Execute:

```bash
docker compose up -d zookeeper kafka kafka-connect kafka-ui
```

4. Kafka UI: http://localhost:8889

### 6.3 Microserviços Spring Boot

Descomente o bloco desejado e execute:

```bash
# Exemplo: habilitar SBCalculoo
docker compose up -d sbcalculo

# Exemplo: habilitar SBEfetivacao
docker compose up -d sbefetivacao
```

> **Atenção com conflitos de porta de debug:** Cada microserviço usa uma porta debug diferente. Se habilitar vários ao mesmo tempo, confira se não há portas duplicadas.

---

## 7. Extra Hosts (DNS interno)

O compose define mapeamentos DNS internos via `x-common` → `extra_hosts`:

```yaml
extra_hosts:
  - "oradsv.cb.internal:IP"    # Oracle Desenvolvimento
```

Esses hostnames são usados nas `<connection-url>` dos standalones. Se os IPs dos servidores de banco mudarem, atualize aqui.

---

## 8. JVM e Memória

### WildFly

O WildFly está configurado com **10 GB de heap** (`-Xms10g -Xmx10g`). Ajuste no `docker-compose.yaml` se necessário:

```yaml
environment:
  - "JAVA_OPTS=... -Xms4g -Xmx4g ..."
```

Outras flags relevantes:

| Flag | Descrição |
|------|-----------|
| `-Xms10g -Xmx10g` | Heap mínimo e máximo |
| `-XX:+UseG1GC` | Garbage Collector G1 |
| `-XX:+UseStringDeduplication` | Otimização de memória para Strings |
| `-XX:+HeapDumpOnOutOfMemoryError` | Gera dump de memória em caso de OOM |
| `-agentlib:jdwp=...address=8787` | Habilita debug remoto na porta 8787 |

### SBPagamento

```yaml
environment:
  - JAVA_TOOL_OPTIONS=-agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=*:5005
```

---

## 9. Comandos de Operação do Dia a Dia

### Iniciar / Parar

```bash
# Subir todos os serviços
docker compose up -d

# Parar todos os serviços (mantém dados)
docker compose stop

# Parar e remover containers (mantém volumes e imagens)
docker compose down

# Parar e remover containers + volumes
docker compose down -v
```

### Reiniciar e Recriar

```bash
# Reiniciar um serviço
docker compose restart wildfly

# Recriar container (aplica mudanças no compose)
docker compose up -d --force-recreate wildfly

# Reconstruir imagem e recriar
docker compose up -d --build wildfly
```

### Logs

```bash
# Seguir logs em tempo real
docker compose logs -f wildfly

# Últimas 200 linhas
docker compose logs --tail=200 wildfly

# Logs de todos os serviços
docker compose logs -f

# Logs salvos também estão em ./logs/ (volume mapeado)
ls -la logs/
```

### Acesso ao Shell

```bash
# Entrar no container do WildFly
docker exec -it wildfly_credito /bin/sh

# Entrar no container do SBPPPP
docker exec -it sbPPPP /bin/sh
```

### Inspecionar

```bash
# Ver consumo de CPU e memória
docker stats

# Ver detalhes de um container
docker inspect wildfly_credito

# Ver redes do container
docker inspect wildfly_credito --format='{{json .NetworkSettings.Networks}}' | python3 -m json.tool

# Listar redes
docker network ls

# Listar containers na rede de integração
docker network inspect net-integracao
```

---

## 10. Fluxo de Deploy Rápido (Hot Deploy)

O WildFly suporta **hot deploy** — basta atualizar o arquivo no volume mapeado:

1. Compile o projeto com Maven:

```bash
cd /opt/dev/v6-oficial/TBjCCCC
mvn clean package -DskipTests
```

2. O volume já aponta para o `target/`:

```yaml
- ./../../v6-oficial/TBjCCCC/target/cccc.war:/opt/jboss/wildfly/standalone/deployments/cccc.war
```

3. O WildFly detecta a mudança e faz redeploy automaticamente. Acompanhe:

```bash
docker compose logs -f wildfly | grep -i deploy
```

> Se o hot deploy não funcionar, force a recriação: `docker compose up -d --force-recreate wildfly`

---

## 11. Solução de Problemas

| Problema | Comando de Diagnóstico | Solução |
|----------|------------------------|---------|
| Container não sobe | `docker compose logs wildfly` | Verifique erros no log (datasource, artefato corrompido, etc.) |
| Porta já em uso | `sudo lsof -i :8080` ou `netstat -tlnp \| grep 8080` | Pare o processo conflitante ou altere a porta no compose |
| Rede `net-integracao` não existe | `docker network ls` | Execute `docker network create net-integracao` |
| Imagem não encontrada | `docker images` | Faça o build: `docker build -t wildfly-custom-jasper .` |
| Artefato não encontrado | `docker compose logs wildfly \| grep -i "not found"` | Verifique se o caminho do volume está correto e o arquivo existe |
| Sem memória (OOM Kill) | `docker inspect wildfly_credito \| grep OOMKilled` | Reduza o heap (`-Xms`/`-Xmx`) ou aumente a memória do WSL |
| Container reinicia em loop | `docker compose logs --tail=50 wildfly` | Geralmente é erro de configuração no standalone ou artefato inválido |
| Sem conectividade com banco | `docker exec -it wildfly_credito ping oradsv.cb.internal` | Verifique os `extra_hosts` e a conectividade de rede |
| Deploy travado | `docker compose logs -f wildfly \| grep -i deploy` | Verifique timeout em `jboss.as.management.blocking.timeout` no standalone |

### Verificar saúde geral do ambiente

```bash
# Status resumido
docker compose ps

# Uso de recursos
docker stats --no-stream

# Verificar logs de erro
docker compose logs --tail=100 2>&1 | grep -iE "error|exception|failed"

# Verificar espaço em disco do Docker
docker system df
```

### Limpar recursos Docker

```bash
# Remover containers parados
docker container prune -f

# Remover imagens não utilizadas
docker image prune -f

# Limpeza completa (cuidado: remove tudo que não está em uso)
docker system prune -f
```
