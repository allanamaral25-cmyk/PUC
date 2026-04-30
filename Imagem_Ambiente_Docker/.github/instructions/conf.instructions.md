# Guia de Configuração — financial-services.conf

O arquivo `financial-services.conf` é o principal arquivo de configuração da aplicação. Ele define URLs de serviços, parâmetros de segurança (Keycloak), configurações de e-mail, relatórios, Kafka e integradores.

---

## Localização

```
opt/financial-services.conf    ← arquivo ativo (mapeado no container)
opt/financial-services-*.conf   ← variações por cliente/ambiente
```

O volume no `docker-compose.yaml` mapeia o arquivo para dentro do container:

```yaml
- ./opt/financial-services.conf:/opt/financial-services.conf
```

---

## Estrutura do Arquivo

O arquivo utiliza o formato `chave=valor` (estilo `.properties` Java). Comentários são iniciados com `#`.

### Seções Principais

| Seção | Prefixo / Chaves | Descrição |
|-------|-------------------|-----------|
| Tema e UI | `themes.system`, `menu.system.*` | Tema visual e comportamento do menu |
| Segurança / Keycloak | `security.system.*` | URLs do Keycloak, SSO, logout, tokens |
| Portal Admin | `portaladmin.system.url`, `legacy.system.url` | URLs do Portal Admin |
| Serviços SOAP | `service.<módulo>.<operação>` | Endpoints WSDL dos serviços JEE |
| Serviços REST | `service.rest.<módulo>` | Endpoints REST dos serviços |
| Integradores REST | `service.rest.integrador*` | Endpoints dos microserviços integradores |
| E-mail | `email.smtp.*` | Configurações do servidor SMTP |
| Relatórios | `report.*`, `report.jasper.*` | Caminhos de logos, cores, nomes de relatórios |
| Kafka | `kafka.*` | Endereço do broker, autenticação, SSL |
| Jobs | `job.*`, `kcjob*` | Credenciais e chaves dos jobs agendados |
| Moeda | `coin`, `spaframework.sso_coin` | Símbolo monetário (ex: `R$`) |

---

## Ajustes Mais Comuns

### 1. Alterar URLs do Keycloak

Quando o servidor Keycloak mudar de endereço, atualize todas as URLs que contêm o hostname:

```properties
# Substituir o hostname antigo pelo novo em todas as linhas security.system.*
security.system.auth.url=https://<NOVO_HOST>/auth
security.system.logout.url=https://<NOVO_HOST>/auth/realms/master/protocol/openid-connect/logout?redirect_uri={{end_url}}
security.system.account.url=https://<NOVO_HOST>/auth/realms/master/account
security.system.openidconnect=https://<NOVO_HOST>/auth/realms/master/protocol/openid-connect/token
security.system.userinfo.url=https://<NOVO_HOST>/auth/realms/master/protocol/openid-connect/userinfo
security.system.logout.sessions=https://<NOVO_HOST>/auth/realms/master/keycloakplugin-rest/user/session
```

### 2. Apontar Serviços para o Ambiente Local

Para desenvolvimento local, os serviços que rodam no WildFly do container devem apontar para `localhost:8080`:

```properties
# Serviços locais (dentro do mesmo WildFly)
service.operacao=http://localhost:8080/service/OperacaoService/Operacao?wsdl
```

Para serviços que rodam em outro container Docker, use o **nome do container** como hostname:

```properties
# Serviço SBPPPP (outro container na mesma rede Docker)
service.rest.sb.pppp=http://sbpppp:40016/sbppppservice
```

> **Regra geral:**
> - Mesmo container → `localhost:<porta>`
> - Outro container na rede Docker → `<nome_container>:<porta>`
> - Servidor externo → `https://<hostname_externo>/<path>`

### 3. Configurar Kafka

```properties
# Endereço do broker (nome do container se estiver na rede Docker)
kafka.system.topic=kafka:9092
kafka.system.server=kafka:9092

# Sem autenticação (desenvolvimento)
kafka.system.auth=false
kafka.system.ssl.enabled=false
kafka.system.protocol=PLAINTEXT
kafka.enable=true
kafka.threads=1
```

Para ambientes com autenticação:

```properties
kafka.system.auth=true
kafka.system.username=<USUARIO>
kafka.system.password=<SENHA>
kafka.system.protocol=SASL_SSL
kafka.system.mechanism=SCRAM-SHA-512
kafka.system.ssl.enabled=true
kafka.system.truststore.location=<CAMINHO_TRUSTSTORE>
kafka.system.truststore.password=<SENHA_TRUSTSTORE>
```

### 4. Configurar E-mail (SMTP)

```properties
email.smtp=mail.exemplo.com.br
email.smtp.host=mail.smtp.host
email.socketfactory.port=25
email.smtp.auth_value=true
email.smtp.port_number=25
email.smtp.user=<USUARIO_SMTP>
email.smtp.password=<SENHA_SMTP>
```

### 6. Recarregamento Automático

A propriedade `reload.conf` define o intervalo (em segundos) para recarregar o arquivo de configuração sem reiniciar o servidor:

```properties
reload.conf=3
```

---

## Trocando entre Variações do Arquivo

Existem múltiplas variações do `.conf` para diferentes clientes e ambientes:

| Arquivo | Uso |
|---------|-----|
| `financial-services.conf` | Arquivo ativo (padrão) |

```

E recrie o container:

```bash
docker compose up -d --force-recreate wildfly
```

---

## Dicas

- **Não deixe espaços** ao redor do `=` (ex: `chave=valor`, não `chave = valor`).
- **URLs com caracteres especiais** devem ser codificadas adequadamente.
- **Ao adicionar novos serviços**, siga o padrão de nomenclatura: `service.<módulo>.<operação>=<URL>`.
- **Backup**: antes de alterar, faça uma cópia com nome descritivo (ex: `financial-services-meuambiente.conf`).
