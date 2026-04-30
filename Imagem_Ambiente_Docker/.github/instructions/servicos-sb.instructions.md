# Guia de Execução — Microserviços SB (Spring Boot)

Instruções genéricas para compilar, configurar e executar qualquer microserviço **SB** (Spring Boot) do ecossistema v6. Todos seguem o mesmo padrão baseado no **framework-GGGG**.

---

> As portas e context paths podem variar — consulte o `application.properties` de cada projeto.

---

## Estrutura Padrão de um Microserviço SB

```
TBjSB<NomeServiço>/
├── Dockerfile                          # Build multi-stage + imagem de execução
├── docker-compose.yml                  # Compose local (Kafka, dependências)
├── pom.xml                             # Maven — herda de framework-GGGG
├── src/
│   └── main/
│       ├── java/com/...                # Código-fonte
│       └── resources/
│           ├── application.properties  # Configurações do serviço
│           └── layout/ (opcional)      # Templates JasperReports
└── target/                             # JAR compilado (após mvn package)
```

---

## Pré-requisitos

| Requisito | Detalhes |
|-----------|----------|
| **Java** | JDK 17 (a maioria dos SBs) ou JDK 8 (verificar `pom.xml` → `java.version`) |
| **Maven** | 3.9+ |
| **Repositório Maven** | Acesso ao Nexus/Artifactory corporativo (framework-GGGG, encryptor, etc.) |
| **Oracle** | Conectividade com banco Oracle do ambiente de desenvolvimento |
| **Arquivo .conf** | `financial-services.conf` em `/opt/` |

### Verificar a versão Java do projeto

No `pom.xml`, procure:

```xml
<properties>
    <java.version>17</java.version>   <!-- Pode ser 1.8, 11, 17 -->
</properties>
```

---

## 1. Preparação do Ambiente Linux / WSL

### 1.1 Criar diretório de configuração

```bash
sudo mkdir -p /opt/
sudo chmod -R 777 /opt/
```

### 1.2 Copiar arquivo de configuração

```bash
# A partir do ambiente v6
cp /opt/dev/ambiente/v6/opt/financial-services.conf /opt/financial-services.conf

```

### 1.3 Instalar fontes (se o serviço usa JasperReports)

```bash
sudo apt update && sudo apt install -y ttf-mscorefonts-installer
sudo fc-cache -f -v
```

---

## 2. Compilação com Maven

### 2.1 Build padrão

```bash
cd TBjSB<NomeServiço>
mvn clean package -DskipTests
```

### 2.2 Build com testes

```bash
mvn clean package
```

### 2.3 Apenas compilar (sem gerar JAR)

```bash
mvn clean compile
```

### 2.4 Problemas comuns de build

| Erro | Causa | Solução |
|------|-------|---------|
| `Could not resolve dependencies` | Sem acesso ao repositório Maven corporativo | Configurar `settings.xml` com credenciais do Nexus |
| `Source option X is no longer supported` | JDK incompatível com o projeto | Verificar `java.version` no `pom.xml` e usar JDK correto |
| `Could not find artifact framework-gotham` | Parent POM não encontrado | Verificar configuração do repositório Maven no `settings.xml` |

---

## 3. Execução Local (sem Docker)

### 3.1 Via Maven (modo desenvolvimento)

```bash
mvn spring-boot:run
```

### 3.2 Via JAR compilado

```bash
java -jar target/sb-<nome>-service-*.jar
```

### 3.3 Com debug remoto habilitado

```bash
java -agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=*:5005 \
     -jar target/sb-<nome>-service-*.jar
```

### 3.4 Com perfil Spring específico

```bash
java -jar target/sb-<nome>-service-*.jar --spring.profiles.active=dev
```

### 3.5 Sobrescrevendo propriedades via linha de comando

```bash
# Trocar porta
java -jar target/sb-<nome>-service-*.jar --server.port=40099

# Trocar banco
java -jar target/sb-<nome>-service-*.jar \
  --spring.datasource.url=jdbc:oracle:thin:@//NOVO_HOST:1521/orcl \
  --spring.datasource.username=NOVO_USUARIO \
  --spring.datasource.password=NOVA_SENHA

# Trocar Kafka
java -jar target/sb-<nome>-service-*.jar --kafka.system.server=localhost:29092
```

### 3.6 Verificar se o serviço subiu

```bash
# Health check (ajuste porta e context path)
curl http://localhost:<PORTA>/<CONTEXT_PATH>/health

# Verificar porta
ss -tlnp | grep <PORTA>
```

---

## 4. Execução via Docker

### 4.1 Build da imagem

```bash
cd TBjSB<NomeServiço>
docker build -t sb<nome> .
```

O `Dockerfile` padrão utiliza **multi-stage build**:
1. **Estágio `build`**: `maven:3.9.7-eclipse-temurin-17-alpine` — compila o projeto
2. **Estágio final**: `eclipse-temurin:17-jre-alpine` — imagem leve de execução

### 4.2 Executar container standalone

```bash
docker run -d \
  --name sb<nome> \
  -p <PORTA>:<PORTA> \
  -p 5005:5005 \
  -v /opt/financial-services.conf:/opt/financial-services.conf \
  -e JAVA_TOOL_OPTIONS="-agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=*:5005" \
  sb<nome>
```

### 4.3 Executar via compose do ambiente v6

O `docker-compose.yaml` do ambiente v6 já possui definições (comentadas ou ativas) dos microserviços:

```bash
cd /opt/dev/ambiente/v6

# Descomente o serviço desejado no docker-compose.yaml e execute:
docker compose up -d sb<nome>
```

### 4.4 Executar com compose local do serviço (Kafka incluso)

Alguns serviços possuem seu próprio `docker-compose.yml` com dependências locais (Zookeeper, Kafka, Kafka Connect, Kafka UI):

```bash
cd TBjSB<NomeServiço>
docker compose up -d
```

> **Atenção:** Esse compose local pode conflitar portas com o compose do ambiente v6 (ex: porta 8080 do Kafka UI vs WildFly). Não execute ambos simultaneamente sem ajustar as portas.

---

## 5. Configuração (`application.properties`)

Todos os microserviços SB seguem a mesma estrutura de propriedades:

### 5.1 Servidor

```properties
server.port=<PORTA>
server.servlet.context-path=/<CONTEXT_PATH>
management.endpoints.web.base-path=/
```

### 5.2 Arquivo Conf

```properties
conf.path=/opt/financial-services.conf
conf.reload=1440    # Intervalo de reload em minutos
```

### 5.3 Keycloak

```properties
security.system.resource=sb-<nome>-service
security.system.realm=master
security.system.auth.url=http://<HOST_KEYCLOAK>/auth
security.system.ssl.required=none
security.system.public.client=true
```

### 5.4 Datasource (Oracle)

```properties
spring.datasource.driver-class-name=oracle.jdbc.OracleDriver
spring.datasource.url=jdbc:oracle:thin:@//<HOST_ORACLE>:<PORTA>/orcl
spring.datasource.username=<USUARIO>
spring.datasource.password=<SENHA_CRIPTOGRAFADA>
```

> As senhas são criptografadas pela biblioteca `encryptor` do framework. Não use senhas em texto plano.

### 5.5 Hikari (Pool de Conexões)

```properties
spring.datasource.hikari.maximum-pool-size=50
spring.datasource.hikari.minimum-idle=10
spring.datasource.hikari.connection-timeout=50000
spring.datasource.hikari.idle-timeout=300000
spring.datasource.hikari.max-lifetime=900000
spring.datasource.hikari.pool-name=sb<Nome>Pool
spring.datasource.hikari.connection-test-query=select 1 from <TABELA_TESTE>
```

### 5.6 Kafka

```properties
# Broker
kafka.system.server=kafka:9092          # Rede Docker
# kafka.system.server=localhost:29092   # Execução local

# Autenticação (desabilitada em dev)
kafka.system.auth=false
kafka.system.ssl.enabled=false

# Consumer
kafka.consumer.groupid=sb-<nome>-service
kafka.consumer.auto-offset-reset=earliest
kafka.consumer.enable-auto-commit=true

# Producer
kafka.producer.client-id-config=sb-<nome>-service
kafka.producer.acks-config=all
```

### 5.7 Multi-Tenant (desabilitado por padrão)

```properties
app.multitenant.enable=false
app.default.tenant=DDDD
```

### 5.8 Auditoria

```properties
app.auditing.log.request=false
app.auditing.persist.database=false
```

---

## 6. Debug Remoto

### Portas de debug por serviço

| Serviço | Porta Debug | Configurado via |
|---------|-------------|-----------------|
| SBPagamento | `5005` | `JAVA_TOOL_OPTIONS` |
| SBConsignado | `5019` | `JAVA_TOOL_OPTIONS` |
| SBCalculoCredito | `5008` | `JAVA_TOOL_OPTIONS` |
| SBEfetivacaoCredito | `5009` | `JAVA_TOOL_OPTIONS` |
| SBIntegradorCreditos | `5008` | `JAVA_TOOL_OPTIONS` |

### Configurar IDE

No **IntelliJ IDEA**:
1. `Run → Edit Configurations → + → Remote JVM Debug`
2. **Host:** `localhost`
3. **Port:** porta do serviço desejado
4. **Use module classpath:** selecione o módulo do serviço

No **VS Code** (`.vscode/launch.json`):

```json
{
  "type": "java",
  "name": "Debug SB<Nome>",
  "request": "attach",
  "hostName": "localhost",
  "port": 5005
}
```

---

## 7. Comunicação entre Serviços

### Dentro da rede Docker (compose do ambiente v6)

Os serviços se comunicam pelo **nome do container**:

```
WildFly       → http://wildfly_credito:8080
Kafka         → kafka:9092
```

### Execução local (fora do Docker)

Use `localhost` com a porta mapeada:

```
WildFly       → http://localhost:8080
Kafka         → localhost:29092   (porta externa)
```
---

## 8. Criando um Novo Microserviço SB

Ao criar um novo microserviço, siga o padrão:

1. **Herdar do `framework-GGGG`** no `pom.xml`:

```xml
<parent>
    <groupId>br.com.framework</groupId>
    <artifactId>framework-GGGG</artifactId>
    <version>RELEASE</version>
    <relativePath/>
</parent>
```

2. **Definir porta única** no `application.properties` (sem conflitar com os existentes).

3. **Criar `Dockerfile`** seguindo o padrão multi-stage:

```dockerfile
# Build
FROM maven:3.9.7-eclipse-temurin-17-alpine AS build
WORKDIR /app
COPY pom.xml ./
COPY src ./src
RUN mvn package

# Runtime
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
RUN mkdir -p /opt/ && chmod -R 777 /opt/
ARG JAR_FILE=target/*.jar
COPY --from=build /app/${JAR_FILE} app.jar
EXPOSE <PORTA>
ENTRYPOINT ["sh", "-c", "java -version && java $JAVA_OPTS -jar /app/app.jar"]
```

4. **Adicionar ao `docker-compose.yaml`** do ambiente v6:

```yaml
sb<novo>:
  image: sb<novo>
  <<: *common-settings
  container_name: sb<novo>
  restart: always
  ports:
    - "<PORTA>:<PORTA>"
    - "<PORTA_DEBUG>:<PORTA_DEBUG>"
  environment:
    - JAVA_TOOL_OPTIONS=-agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=*:<PORTA_DEBUG>
  volumes:
    - ./opt/financial-services.conf:/opt/financial-services.conf
  networks:
    - dev-network
```

5. **Registrar endpoints** no `financial-services.conf`:

```properties
service.rest.sb.<novo>=http://sb<novo>:<PORTA>/<CONTEXT_PATH>
```

---

## 9. Solução de Problemas

| Problema | Causa | Solução |
|----------|-------|---------|
| `Connection refused` ao banco | IP/hostname inacessível | Verificar `extra_hosts` no compose ou DNS |
| `Could not find financial-services.conf` | Arquivo não existe no caminho esperado | Criar `/opt/` e copiar o `.conf` |
| `Port already in use` | Outro serviço usando a mesma porta | Parar serviço conflitante ou mudar `server.port` |
| `Kafka broker not available` | Kafka não está rodando | Subir Kafka: `docker compose up -d kafka` |
| `AccessDeniedException: /opt/` | Sem permissão no diretório | `sudo chmod -R 777 /opt/` |
| Build falha no Maven | Dependências corporativas não encontradas | Configurar `settings.xml` com repositórios Nexus |
| `ClassNotFoundException` em runtime | JDK/JRE incompatível | Usar a versão Java correta (ver `pom.xml`) |
| Container sobe mas API não responde | Erro no bootstrap (datasource, Kafka, Keycloak) | `docker logs sb<nome>` para ver stack trace |
| `Encryption error` na senha do banco | Chave de criptografia incorreta | Verificar biblioteca `encryptor` e chaves no ambiente |
