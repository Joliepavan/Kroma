# Banco de dados Kroma pelo terminal

Este guia explica como criar o banco, executar os scripts SQL e conferir os dados usando o PowerShell e o PostgreSQL 17 no Windows.

## Pré-requisitos

- PostgreSQL instalado e em execução.
- A senha da role PostgreSQL usada para conectar. Os exemplos usam `postgres`; substitua pelo seu usuário, se for diferente.
- Os arquivos `01_ddl.sql`, `02_seed.sql` e `03_testes.sql` nesta pasta.

Abra o PowerShell nesta pasta (`kroma-projeto-logico\sql`). Se o PostgreSQL estiver em outra versão, ajuste o caminho `17` nos comandos abaixo. Se `psql` já estiver no `PATH`, você pode usar `psql` no lugar do caminho completo.

## 1. Criar o banco (uma vez)

```powershell
& "C:\Program Files\PostgreSQL\17\bin\createdb.exe" -U postgres kroma
```

Digite a senha de `postgres` quando for solicitada. Se o banco `kroma` já existir, pule este passo; `createdb` informará que ele já existe.

## 2. Executar os scripts

```powershell
& "C:\Program Files\PostgreSQL\17\bin\psql.exe" -U postgres -d kroma -v ON_ERROR_STOP=1 -P pager=off -f "01_ddl.sql" -f "02_seed.sql" -f "03_testes.sql"
```

Informe a mesma senha quando solicitada. `ON_ERROR_STOP=1` interrompe a execução se ocorrer um erro. `pager=off` evita a pausa `Mais` ao exibir resultados longos.

> **Atenção:** `01_ddl.sql` apaga as dez tabelas do Kroma (com `CASCADE`) e as recria. `02_seed.sql` insere novamente os dados de demonstração. Execute a sequência em uma base dedicada ao projeto; repetir a sequência apaga os dados atuais dessas tabelas.

## 3. Conferir o resultado

O terceiro arquivo executa três consultas. Com os dados de exemplo, a Consulta 1 deve exibir duas discrepâncias no lote `5001`, e a Consulta 3 deve exibir 12 leituras do biorreator `1` na janela configurada.

Para abrir uma sessão interativa:

```powershell
& "C:\Program Files\PostgreSQL\17\bin\psql.exe" -U postgres -d kroma
```

No prompt `kroma=#`, os comandos mais úteis são:

```sql
\dt
SELECT * FROM parametro ORDER BY parametro_usado;
SELECT * FROM biorreator ORDER BY id_biorreator;
SELECT * FROM sensor ORDER BY id_sensor;
SELECT * FROM lote ORDER BY id_lote;
SELECT * FROM leitura ORDER BY data_hora, id_leitura;
```

Digite `\q` para sair. Para consultar uma tabela diretamente, por exemplo, `SELECT * FROM leitura;`.

## Caracteres acentuados no terminal

Se os acentos aparecerem incorretos no PowerShell, configure a sessão para UTF-8 antes de executar `psql`:

```powershell
chcp 65001
$env:PGCLIENTENCODING = "UTF8"
```

Depois, execute novamente o comando da etapa 2.

## Testes manuais das restrições

No fim de `03_testes.sql` há três `INSERT`s comentados. Para conferir cada restrição, remova `--` das duas linhas do `INSERT` desejado e execute-o no `psql`. Cada um deve falhar por violar uma restrição `CHECK`: capacidade positiva, faixa mínima não superior à máxima ou fim posterior ao início. Depois do teste, restaure os comentários antes de executar o arquivo completo novamente.
