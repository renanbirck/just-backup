#!/usr/bin/env -S just --justfile 

# just-backup: uma pequena automação com justfile para simplificar
#              backups com o Restic.

#
# (c) 2026-2027 Renan Birck Pinheiro <renan.birck.pinheiro@gmail.com>

# Edite isso para o local onde fica montado seu drive de backup. 
# (ele precisa ser montado externamente, seja pelo terminal, seja pela sua interface)

restic := require("restic")
backup_storage := "/run/media/renan/BACKUP_FULL"
backup_home := "/home/renan"
exclusion_path := "/home/renan/.local/share/Steam"
exclusion_file := backup_home + "/" + ".backup-exclusions.txt"
restic_command := restic + " -r " + backup_storage 
does_exclusion_path_exists := path_exists(exclusion_path)
does_exclusion_file_exists := path_exists(exclusion_file)

default:  
    # O padrão caso `just` seja rodado sem argumentos. 
    # Não faz nenhuma ação, apenas mostra as variáveis.

    @echo "Você tem o restic em {{restic}}."
    @echo "Seu backup estará em {{backup_storage}}."
    @echo "Isso equivale ao comando {{restic_command}}"
    @echo "O arquivo de exclusões ficaria em {{exclusion_file}}. Ele existe?"
    @echo {{ if does_exclusion_file_exists == "true" { "sim" } else {" não"} }}
    

    
safety-checks:
    # Verificações de segurança para testar se o diretório existe.

    @echo "Verificando se {{backup_storage}} está montado..."
    @{{ assert(path_exists(backup_storage) == "true", "O diretório não existe!") }}
    @mountpoint -q "{{backup_storage}}" || { echo "O diretório existe, mas o drive não está montado." >&2; exit 1; }
    
[confirm('Inicializar um dispositivo novo? (Y/N)')]
init: safety-checks
    # Inicializar um dispositivo novo. Altere o Justfile para não dar erro.
    @echo 'Este comando irá inicializar um novo dispositivo para backup.'
    @echo 'Como essa não é uma operação comum, ela está desativada no justfile.'
    @{{ error("Me tire desse arquivo!") }}

    @echo 'Será solicitada uma senha. NÃO ESQUEÇA DELA.'
    @{{restic_command}} init --repo ${{backup_storage}}

[arg('dry_run', long='dry-run', value='true')]
do-backup dry_run='false': safety-checks
    # Rodar um backup, se for especificado `--dry-run`, apenas simula o 
    # que ocorreria.

    @{{restic_command}} backup {{backup_home}} \
        {{ if does_exclusion_path_exists == "true" { "--exclude=" + quote(exclusion_path) } else { "" } }} \
        {{ if does_exclusion_file_exists == "true" { "--exclude-file=" + quote(exclusion_file) } else { "" } }} \
        {{ if dry_run == "true" { "--dry-run --verbose" } else { "" } }} 

list-backups: safety-checks
    # Lista todo os backups.
    @{{restic_command}} snapshots

contents backup_id='latest': safety-checks
    # Lista o conteúdo do backup especificado.
    @{{restic_command}} ls {{backup_id}}

mount where='temp': safety-checks
    # Monta o backup no diretório informado.
    @{{ assert(path_exists(where) == "true", "O diretório onde montar o backup não existe! Crie-o antes.") }}
    @echo 'Vou montar o backup no diretório {{where}}. Quando você terminar, aperte CTRL-C para desmontar.'
    @{{restic_command}} mount {{where}}

[arg('dry_run', long='dry-run', value='true')]
restore backup_id='latest' dry_run='false': safety-checks 
    # Restaura o backup com o ID informado, para o diretório `backup_home`.
    @{{restic_command}} restore {{backup_id}} --target {{backup_home}}  \
        {{ if dry_run == "true" { "--dry-run --verbose" } else { "" } }}
