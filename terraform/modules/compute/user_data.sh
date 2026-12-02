#!/bin/bash
# =============================================================================
# user_data.sh — primeiro boot da EC2 do Moodle (Amazon Linux 2023)
#
# Renderizado pelo Terraform com templatefile(): os valores entre $ e chaves vêm do
# módulo compute. Variáveis do próprio bash usam a forma $VAR, sem chaves.
#
# Etapas: swap → Docker + Compose v2 → git clone do fork → .env (chmod 600)
#         → build da imagem → docker compose up → instalação CLI do Moodle no RDS.
#
# Sem "set -x" DE PROPÓSITO: o rastreamento gravaria as senhas no log do cloud-init.
# Log das etapas: /var/log/moodle-bootstrap.log
# TODO: Ler as senhas do AWS Secrets Manager/SSM em vez de recebê-las no user_data
# =============================================================================
set -euo pipefail
# O cloud-init pode rodar o script sem HOME; docker, compose e git usam o diretório do usuário.
export HOME=/root

LOG=/var/log/moodle-bootstrap.log
APP_DIR=/opt/moodle
COMPOSE="docker compose -f docker-compose.aws.yml"

log() { echo "[moodle-bootstrap] $(date -u +%Y-%m-%dT%H:%M:%SZ) $*" >> "$LOG"; }
trap 'log "FALHOU na linha $LINENO (exit $?)"' ERR

log "início"

# -----------------------------------------------------------------------------
# 1. Swap de 2 GiB: a t3.micro tem 1 GiB de RAM, pouco para o build da imagem
# -----------------------------------------------------------------------------
if [ ! -f /swapfile ]; then
  dd if=/dev/zero of=/swapfile bs=1M count=2048 status=none
  chmod 600 /swapfile
  mkswap /swapfile > /dev/null
  swapon /swapfile
  echo '/swapfile none swap sw 0 0' >> /etc/fstab
  log "swap de 2 GiB ativo"
fi

# -----------------------------------------------------------------------------
# 2. Docker Engine (repositório do AL2023), git e plugin Docker Compose v2
# -----------------------------------------------------------------------------
dnf install -y -q docker git
systemctl enable --now docker

PLUGIN_DIR=/usr/local/lib/docker/cli-plugins
COMPOSE_URL="https://github.com/docker/compose/releases/download/v${compose_version}/docker-compose-linux-x86_64"
mkdir -p "$PLUGIN_DIR"
curl -fsSL "$COMPOSE_URL" -o "$PLUGIN_DIR/docker-compose"
curl -fsSL "$COMPOSE_URL.sha256" -o /tmp/docker-compose.sha256
# Confere a integridade do binário baixado contra o checksum publicado no release
echo "$(cut -d' ' -f1 /tmp/docker-compose.sha256)  $PLUGIN_DIR/docker-compose" | sha256sum -c - > /dev/null
chmod +x "$PLUGIN_DIR/docker-compose"
log "docker $(docker --version | cut -d' ' -f3 | tr -d ,) e compose $(docker compose version --short)"

# -----------------------------------------------------------------------------
# 3. Código do projeto (fork público): Dockerfile e docker-compose.aws.yml
# -----------------------------------------------------------------------------
if [ ! -d "$APP_DIR/.git" ]; then
  git clone --quiet --depth 1 --branch "${repo_ref}" "${repo_url}" "$APP_DIR"
fi
cd "$APP_DIR/docker"
log "repositório clonado (ref ${repo_ref})"

# -----------------------------------------------------------------------------
# 4. .env com a conexão do RDS: só root lê (umask 077 + chmod 600)
# -----------------------------------------------------------------------------
umask 077
cat > .env <<'ENVEOF'
MOODLE_DATABASE_HOST=${db_host}
MOODLE_DATABASE_PORT_NUMBER=${db_port}
MOODLE_DATABASE_NAME=${db_name}
MOODLE_DATABASE_USER=${db_username}
MOODLE_DATABASE_PASSWORD=${db_password}
MOODLE_USERNAME=${moodle_admin_user}
MOODLE_PASSWORD=${moodle_admin_password}
MOODLE_EMAIL=${moodle_admin_email}
MOODLE_SITE_NAME=${moodle_site_name}
# O libpq lê do ambiente: exige TLS também do lado do cliente (o RDS tem rds.force_ssl = 1)
PGSSLMODE=require
ENVEOF
chmod 600 .env
umask 022
log ".env gravado (chmod 600)"

# -----------------------------------------------------------------------------
# 5. Imagem do Moodle (mesmo Dockerfile do ambiente local) e contêiner
# -----------------------------------------------------------------------------
docker build --quiet -t moodle-aws:latest . > /dev/null
$COMPOSE up -d --no-build
log "contêiner moodle no ar"

# -----------------------------------------------------------------------------
# 6. Instalação não interativa do Moodle apontando para o RDS
#    A imagem não gera o config.php a partir das variáveis; por isso o install.php.
#    As senhas são lidas do ambiente do contêiner (env_file), não da linha de comando.
# -----------------------------------------------------------------------------
TOKEN=$(curl -fsS -X PUT http://169.254.169.254/latest/api/token \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
PUBLIC_DNS=$(curl -fsS -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/public-hostname)

if $COMPOSE exec -T moodle test -f /var/www/html/config.php; then
  log "config.php já existe: instalação ignorada"
else
  # Aspas simples de propósito: as variáveis expandem dentro do contêiner (env_file).
  # shellcheck disable=SC2016
  $COMPOSE exec -T -u www-data -e WWWROOT="http://$PUBLIC_DNS" moodle sh -c '
    php /var/www/html/admin/cli/install.php --non-interactive --agree-license \
      --lang=en --wwwroot="$WWWROOT" --dataroot=/var/moodledata --chmod=2770 \
      --dbtype=pgsql --dbhost="$MOODLE_DATABASE_HOST" --dbport="$MOODLE_DATABASE_PORT_NUMBER" \
      --dbname="$MOODLE_DATABASE_NAME" --dbuser="$MOODLE_DATABASE_USER" \
      --dbpass="$MOODLE_DATABASE_PASSWORD" --prefix=mdl_ \
      --fullname="$MOODLE_SITE_NAME" --shortname=moodle \
      --adminuser="$MOODLE_USERNAME" --adminpass="$MOODLE_PASSWORD" \
      --adminemail="$MOODLE_EMAIL"' > /dev/null
  log "Moodle instalado (wwwroot http://$PUBLIC_DNS)"
fi

# -----------------------------------------------------------------------------
# 7. Verificação final: a página inicial responde na porta 80
# -----------------------------------------------------------------------------
# Host = DNS público (o wwwroot): sem ele o Moodle redirecionaria, e o teste não provaria a página real.
for i in $(seq 1 30); do
  CODE=$(curl -s -o /dev/null -w '%%{http_code}' -H "Host: $PUBLIC_DNS" "http://localhost/login/index.php" || true)
  if [ "$CODE" = "200" ]; then
    log "Moodle respondendo em http://$PUBLIC_DNS (tentativa $i)"
    exit 0
  fi
  sleep 10
done
log "Moodle não respondeu na porta 80 após 5 minutos"
exit 1
