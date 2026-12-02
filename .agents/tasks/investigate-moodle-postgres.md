# Investigação: Moodle não conecta ao PostgreSQL automaticamente

## Causa raiz

O `Dockerfile` não possui `ENTRYPOINT`, `CMD` customizado, nem nenhum script que leia as variáveis `MOODLE_DATABASE_*` e gere o `config.php`. A imagem base `php:8.1-apache` inicia apenas o Apache; sem um script de inicialização que chame `php admin/cli/install.php` ou escreva `/var/www/html/config.php`, o Moodle não sabe da existência do banco e abre o instalador web para que o usuário preencha as configurações manualmente.

## Evidências

| Arquivo | Linha | Observação |
|---|---|---|
| `docker/Dockerfile` | inteiro | Nenhuma instrução `ENTRYPOINT` ou `CMD`. A última instrução executável é `EXPOSE 80` (linha 143). Nenhuma referência a `config.php`, `admin/cli/install.php` ou script de entrypoint. |
| `docker/docker-compose.yml` | 60-77 | O serviço `moodle` passa corretamente `MOODLE_DATABASE_HOST`, `MOODLE_DATABASE_USER`, `MOODLE_DATABASE_PASSWORD`, etc. via `environment`, mas não há `command` nem `entrypoint` que consuma essas variáveis. |
| `docker/docker-compose.yml` | 78-80 | O volume `moodle_code:/var/www/html` sobrescreve o código copiado no build — ao subir pela primeira vez com volume vazio, **o `config.php` nunca é criado** e o código do Moodle pode não existir no volume. |
| `docker/.env` | 20 | `MOODLE_DATABASE_HOST=db` — valor correto; o problema não é a variável em si, mas a ausência de quem a usa. |
| `docker/Dockerfile` | 63-82 | As extensões PHP `pdo_pgsql` e `pgsql` **estão instaladas** (`libpq-dev` como dependência de sistema + `docker-php-ext-install pdo_pgsql pgsql`). O driver PHP não é o problema. |

## Problema secundário: volume `moodle_code` apaga o código da imagem

O `docker-compose.yml` monta `moodle_code:/var/www/html` (linha 79). Na primeira execução o volume está vazio, o que faz o Docker sobrescrever o `/var/www/html` que o Dockerfile populou com o Moodle baixado. O Apache passa a servir um diretório vazio, e mesmo que houvesse um script de configuração, o `config.php` seria criado em um volume separado do código.

## Conclusões

1. **Causa principal:** sem `ENTRYPOINT`/script de boot que execute `php /var/www/html/admin/cli/install.php` com os parâmetros vindos das variáveis de ambiente, as variáveis são injetadas no contêiner mas nunca lidas. O Moodle em PHP não tem mecanismo nativo de auto-configuração por variáveis de ambiente — isso precisa ser feito por um script externo.

2. **Causa agravante:** o volume nomeado `moodle_code` esvazia `/var/www/html` na primeira subida, tornando o código copiado no `Dockerfile` inútil.

## Correção recomendada (ambiente local — sem alterar código de produção)

Criar um script `docker/entrypoint.sh` e referenciá-lo no `Dockerfile`:

```bash
#!/bin/bash
# docker/entrypoint.sh
set -e

CONFIG=/var/www/html/config.php

if [ ! -f "$CONFIG" ]; then
  php /var/www/html/admin/cli/install.php \
    --non-interactive \
    --lang=pt_br \
    --wwwroot=http://localhost:8080 \
    --dataroot=/var/moodledata \
    --dbtype=pgsql \
    --dbhost="${MOODLE_DATABASE_HOST}" \
    --dbport="${MOODLE_DATABASE_PORT_NUMBER:-5432}" \
    --dbname="${MOODLE_DATABASE_NAME}" \
    --dbuser="${MOODLE_DATABASE_USER}" \
    --dbpass="${MOODLE_DATABASE_PASSWORD}" \
    --adminuser="${MOODLE_USERNAME}" \
    --adminpass="${MOODLE_PASSWORD}" \
    --fullname="${MOODLE_SITE_NAME:-Moodle}" \
    --shortname=moodle \
    --agree-license
fi

exec apache2-foreground
```

No `Dockerfile`, adicionar antes do `EXPOSE 80`:

```dockerfile
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
```

Adicionalmente, **remover o volume `moodle_code`** do `docker-compose.yml` (ou não montá-lo em `/var/www/html`) para que o código copiado no `Dockerfile` não seja sobrescrito na primeira inicialização. O volume `moodle_data` para `/var/moodledata` deve ser mantido.
