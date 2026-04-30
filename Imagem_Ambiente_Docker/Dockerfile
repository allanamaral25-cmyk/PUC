FROM allanamaral/wildfly

ENV DEBIAN_FRONTEND=noninteractive

# Instalar bibliotecas e fontes necessárias para JasperReports
RUN apk update && \
  apk add --no-cache \
  fontconfig \
  ttf-dejavu \
  freetype \
  cabextract \
  wget && \
  # Se quiser instalar fontes Microsoft, fazer download manualmente
  mkdir -p /usr/share/fonts/truetype/msttcorefonts && \
  cd /usr/share/fonts/truetype/msttcorefonts && \
  wget -q https://downloads.sourceforge.net/corefonts/andale32.exe && \
  # … outros arquivos .exe necessários, extrair com cabextract … \
  fc-cache -f && \
  rm -rf /var/cache/apk/*