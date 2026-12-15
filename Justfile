#!/usr/bin/env -S just --justfile 

# just-backup: uma pequena automação com justfile para simplificar
#              backups com o Restic.


# Edite isso para o local onde fica montado seu drive de backup. 
# (ele precisa ser montado externamente, seja pelo terminal, seja pela sua interface)

restic := require("restic")
backup_storage := "/run/media/renan/BACKUP_FULL"
backup_home := "/home/renan"
exclusions := "/home/renan/.local/share/Steam"
restic_command := restic + " -r " + backup_storage 

default:
    @echo "Você tem o restic em {{restic}}."
    @echo "Seu backup estará em {{backup_storage}}."
    @echo "Isso equivale ao comando {{restic_command}}"
    
safety-checks:
    # Verificações de segurança para testar se o diretório existe.

    @echo "Verificando se {{backup_storage}} está montado..."
    @{{ assert(path_exists(backup_storage) == "true", "O diretório não existe!") }}
    @mountpoint -q "{{backup_storage}}" || { echo "O diretório existe, mas o drive não está montado." >&2; exit 1; }
    
[confirm('Inicializar um dispositivo novo? (Y/N)')]
init: safety-checks
    @echo 'Este comando irá inicializar um novo dispositivo para backup.'
    @echo 'Como essa não é uma operação comum, ela está desativada no justfile.'
    @{{ error("Me tire desse arquivo!") }}

[arg('dry_run', long='dry-run', value='true')]
do-backup dry_run='false': safety-checks
    @{{restic_command}} backup {{backup_home}} --exclude="{{exclusions}}"  \
        {{ if dry_run == "true" { "--dry-run --verbose" } else { "" } }}

list-backups: safety-checks
    @{{restic_command}} snapshots

contents backup_id='latest': safety-checks
    @{{restic_command}} ls {{backup_id}}

mount where='temp': safety-checks
    @{{ assert(path_exists(where) == "true", "O diretório onde montar o backup não existe! Crie-o antes.") }}

    @echo 'Vou montar o backup no diretório {{where}}. Quando você terminar, aperte CTRL-C para desmontar.'

    @{{restic_command}} mount {{where}}