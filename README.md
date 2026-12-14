# Índices e procedures em MySQL

Exercício prático sobre índices para consultas de departamentos e empregados no cenário Company e sobre procedures para manipular alunos e produtos. Os scripts criam três bancos de demonstração independentes e usam MySQL 8.4 com InnoDB.

## Executar

Abra cada arquivo no MySQL Workbench ou execute no cliente `mysql`, com uma conta autorizada a criar bancos, tabelas e rotinas. No Bash ou no Prompt de Comando, a partir da raiz:

```bash
mysql --default-character-set=utf8mb4 -u root -p < 01_company.sql
mysql --default-character-set=utf8mb4 -u root -p < 02_universidade.sql
mysql --default-character-set=utf8mb4 -u root -p < 03_ecommerce.sql
```

Cada script executa `USE` antes de criar os objetos. Use bancos de demonstração para evitar conflitos com tabelas de outros projetos. Os scripts de procedures recriam as rotinas pelo nome e executam exemplos com o ID reservado `9001`. Os exemplos terminam com `ROLLBACK`. O script Company mantém os dados que já existirem com as chaves do conjunto de exemplo.

## Parte 1 — Consultas e índices

O arquivo [01_company.sql](01_company.sql) cria as tabelas, popula dados fictícios e retorna:

1. **Departamento com mais pessoas.** Engenharia lidera com três empregados. A consulta inclui todos os departamentos empatados no primeiro lugar e conta corretamente departamentos vazios.
2. **Departamentos por cidade.** Curitiba tem Engenharia e Pesquisa, Recife tem Pessoas, e São Paulo tem Engenharia e Finanças. Uma unidade aparece em cada cidade em que está presente.
3. **Empregados por departamento.** Lista os seis empregados, ordenados por departamento e nome.

| Tabela | Índice B-tree | Motivo |
| --- | --- | --- |
| `department` | PK em `department_id` | O identificador é acessado nas três consultas para localizar o departamento de cada empregado ou cidade. A chave primária atende às junções. |
| `employee` | `idx_employee_department_name (department_id, full_name)` | `department_id` vem primeiro porque é a coluna de junção e o agrupamento mais frequente. A segunda coluna organiza os nomes dentro de cada departamento. O índice também atende à chave estrangeira, e o InnoDB acrescenta `employee_id`, a PK, às entradas do índice secundário. |
| `department_location` | PK em `(department_id, city)` e `idx_department_location_city (city)` | A PK impede duas entradas para o mesmo par departamento–cidade e atende à chave estrangeira. O índice secundário começa por `city`, a coluna pela qual a segunda consulta acessa e ordena as localidades. O InnoDB incorpora o restante da PK às suas entradas, o que também disponibiliza `department_id`. |

B-tree foi escolhido para percorrer chaves em ordem e buscar pelo prefixo de um índice composto. O total de empregados é calculado na consulta, e a classificação por esse total é feita após a agregação. A amostra é pequena, então o otimizador pode preferir uma varredura. Compare `EXPLAIN ANALYZE` em volumes representativos antes de concluir que um índice reduziu o tempo de execução. Na amostra, o plano da listagem completa usou a chave primária das localidades na junção e ordenou o resultado. Ao filtrar apenas por Curitiba, o plano usou o índice de cidade. Cada índice adicional consome espaço e precisa ser mantido durante escritas, por isso a seleção se limita às chaves de integridade e aos acessos das três consultas.

```sql
USE company_indices;
SHOW INDEX FROM employee;
SHOW INDEX FROM department_location;

EXPLAIN SELECT city, department_id
FROM department_location
WHERE city = 'Curitiba'
ORDER BY department_id;

EXPLAIN ANALYZE
SELECT l.city, d.department_id, d.department_name
FROM department_location AS l
JOIN department AS d ON d.department_id = l.department_id
ORDER BY l.city, l.department_id;
```

[Índices compostos no MySQL](https://dev.mysql.com/doc/refman/8.4/en/multiple-column-indexes.html) · [Índices primários e secundários no InnoDB](https://dev.mysql.com/doc/refman/8.4/en/innodb-index-types.html)

## Parte 2 — Procedures

- [02_universidade.sql](02_universidade.sql) cria `universidade_procedures.gerenciar_aluno` para manipular nome, e-mail e curso.
- [03_ecommerce.sql](03_ecommerce.sql) cria `ecommerce_procedures.gerenciar_produto` para manipular nome, preço e estoque.

As procedures recebem a operação e o ID, escolhem a instrução com `CASE` e rejeitam opções inválidas com `SIGNAL`. Informe os demais campos para inserir ou atualizar. Em consulta e exclusão, passe `NULL` nesses parâmetros. A consulta de um ID inexistente retorna um resultado vazio. Exclusão de ID inexistente e atualização sem mudanças retornam zero linhas afetadas.

| Opção | Operação |
| --- | --- |
| `1` | Consultar pelo ID |
| `2` | Atualizar pelo ID |
| `3` | Excluir pelo ID |
| `4` | Inserir com o ID informado |

Os arquivos incluem chamadas das quatro operações. Veja [CREATE PROCEDURE](https://dev.mysql.com/doc/refman/8.4/en/create-procedure.html) para a sintaxe do MySQL.
