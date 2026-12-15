
# Edite isso para o local onde fica montado seu drive de backup. 
# (ele precisa ser montado externamente, seja pelo terminal, seja pela sua interface)

restic := require("restic")

backup_storage := "/run/media/renan/BACKUP_FULL"

default:
    @echo "Você tem o restic em {{restic}}."
    @echo "Seu backup estará em {{backup_storage}}."
    
safety_checks:
    # Verificações de segurança para testar se o diretório existe.
    
    @echo "Verificando se {{backup_storage}} está montado..."
    @{{ assert(path_exists(backup_storage) == "true", "O diretório não existe!") }}
    @mountpoint -q "{{backup_storage}}" || { echo "O diretório existe, mas o drive não está montado." >&2; exit 1; }
    
[confirm('Inicializar um dispositivo novo? (Y/N)')]
init: safety_checks
    @echo 'Este comando irá inicializar um novo dispositivo para backup.'
