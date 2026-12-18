just-backup: uma pequena automação com justfile para simplificar _backups_ com o Restic 

### Requisitos
* `just` e `restic` instalados (por exemplo, a partir do repositório da sua distro)
* Um dispositivo (HD/SSD externo, pen-drive, etc...) já inicializado com o `restic init`.

### Preparações 
No arquivo `justfile` edite as linhas:

* `backup_storage`: o ponto de montagem onde está seu dispositivo de _backup_ (normalmente, nos Linux atuais, ele fica em `/run/media/[seu username]/[nome de volume]`).
* `backup_home`: o diretório que você quer fazer _backup_(normalmente a sua `home`)
* `exclusions`: qual diretório **não** fazer _backup_ (por enquanto só suporta um). Se houver um arquivo `.backup-exclusions.txt` no diretório que `backup_home`, será utilizado esse arquivo. Caso não haja um diretório para não fazer _backup_, apenas deixe essa variável em branco.

### Comandos
Use `just [comando]`, onde `comando` pode ser:

* `do-backup`: roda um backup. Se especificado `--dry-run`, apenas simula (dry run).
* `list-backups`: Lista os _backup_ existentes no dispositivo.
* `contents`: lista o _backup_ com o ID informado. Se não for informado ID, será presumido `latest`.
* `mount`: monta o backup num diretório especificado (ele já deve existir), para que seja possível inspecionar ele ou restaurar arquivos individualmente.
* `restore`: restaura o _backup_ com o ID informado para o diretório `backup_home`. Se não for informado um ID, será presumido `latest`. Novamente, se especificar `--dry-run`, apenas é simulado.

### TODO
* Permitir várias exclusões de diretórios (o `restic` tem uma opção para isso)
* Permitir o uso de outros _back-end_ (ex. SFTP, Amazon S3) para backups na nuvem.
