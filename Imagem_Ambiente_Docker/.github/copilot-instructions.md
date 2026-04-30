# Copilot Instructions — Ambiente v6

Este é o ambiente de desenvolvimento containerizado do **Financial Services v6**, composto por um servidor WildFly (JEE), microserviços Spring Boot (SB), Keycloak e Kafka.

## Contexto do Projeto

- **Stack principal:** Java 8 (WildFly) e Java 17 (microserviços Spring Boot)
- **Framework:** framework-GGGG (parent POM dos microserviços SB)
- **Servidor de aplicação:** WildFly 11 (imagem customizada `wildfly-custom-jasper`)
- **Banco de dados:** Oracle e SQL Server (configurados via `standalone*.xml`)
- **Orquestração:** Docker Compose
- **Ambiente de execução:** WSL 2 com Ubuntu

## Estrutura Importante

- `docker-compose.yaml` — orquestra WildFly, SBPagamento, Keycloak, Kafka e microserviços
- `standalones/` — arquivos de configuração WildFly por ambiente
- `opt/financial-services.conf` — configuração central da aplicação (URLs de serviços, Keycloak, Kafka, e-mail, relatórios)
- `artefatos/` — WARs e EARs pré-compilados para deploy
- `.github/scripts/check-setup.sh` — script de verificação do ambiente

## Instruções Específicas

Consulte os arquivos na pasta `.github/instructions/` para guias detalhados:

- `docker.instructions.md` — como executar, parar e gerenciar os containers Docker
- `conf.instructions.md` — como configurar o arquivo `financial-services.conf`
- `standalone.instructions.md` — como ajustar o `standalone.xml` do WildFly (datasources, logging, etc.)
- `servicos-sb.instructions.md` — guia genérico para compilar e executar qualquer microserviço Spring Boot (SB)
- `instalador-setup.instructions.md` — script de verificação e preparação do ambiente
- `faq.instructions.md` — perguntas frequentes, esclarecimentos sobre Docker Desktop, artefatos, `.conf` e standalone
- `refinamento.instructions.md` — montar quadros de refinamento técnico
- `referencias.instructions.md` — links do Google Drive com documentação, especificações e configurações
- `estrutura-pastas.instructions.md` — mapa completo do projeto

## Regras ao Sugerir Código ou Configurações

- **Não utilizar Docker Desktop.** O Docker é instalado diretamente dentro do Ubuntu (WSL) via `apt`.
- Arquivos são editados pelo **Windows** (VS Code, IntelliJ), mas comandos Docker/Maven/Java são executados pelo **Ubuntu (WSL)**.
- O ambiente roda dentro do **WSL 2 (Ubuntu)**. Comandos devem ser Linux, não PowerShell/CMD.
- `docker compose` e `docker-compose` são equivalentes — ambos podem ser usados.
- Microserviços SB seguem o padrão `framework-GGGG`: herdam do parent POM, usam `financial-services.conf`, expõem porta própria e debug via `JAVA_TOOL_OPTIONS`.
- Senhas de banco são **criptografadas** pela biblioteca `encryptor`. Não sugerir senhas em texto plano.
- A rede externa `net-integracao` deve existir antes de subir o compose (`docker network create net-integracao`).
- Relatórios JasperReports dependem da fonte **Arial**. No Linux, instalar com `sudo apt install ttf-mscorefonts-installer`.
- O `.conf` e o `standalone` devem ser compatíveis — ambos devem apontar para o mesmo ambiente (DSV, HML ou ATD).
- Use `artefatos/` (pré-compilados) quando não precisar ou não quiser clonar o projeto do módulo. Use build local (`target/`) quando estiver desenvolvendo.
