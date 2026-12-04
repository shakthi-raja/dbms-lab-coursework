# Database Management Systems Coursework

![MySQL](https://img.shields.io/badge/mysql-4479A1.svg?style=for-the-badge&logo=mysql&logoColor=white)
![MariaDB](https://img.shields.io/badge/MariaDB-003545?style=for-the-badge&logo=mariadb&logoColor=white)
![Redis](https://img.shields.io/badge/redis-%23DD0031.svg?style=for-the-badge&logo=redis&logoColor=white)
![Neo4j](https://img.shields.io/badge/Neo4j-008CC1?style=for-the-badge&logo=neo4j&logoColor=white)

Lab exercises for the fifth-semester Database Management Systems course (UE24CS351A) at PES University. The Smart Hostel Management System provides a recurring case study for entity–relationship modeling, relational schema design, SQL queries, and stored routines. Later labs use an e-commerce database to study transaction isolation, PromptPal to explore Redis data structures, and the Neo4j Movies dataset to practice Cypher.

---

## Repository Structure

| Directory | Topic | Coverage |
| --- | --- | --- |
| [`lab-01`](lab-01/) | MySQL setup and connectivity | Install MySQL, connect through the command-line client and MySQL Workbench, and verify the server and session with status checks and `SHOW DATABASES`. |
| [`lab-02`](lab-02/) | Entity–relationship modeling | Identify entities, attributes, relationship cardinalities, and participation constraints from two case studies, Smart Hostel Management and Escape Room Management. The hostel case includes weak entities such as rooms and beds. |
| [`lab-03`](lab-03/) | Relational schema design and DDL | Map the hostel ER model to tables for students, staff, accommodation, payments, and facilities. Implement composite keys, foreign keys with referential actions, and check constraints, then revise the schema with `ALTER TABLE`. |
| [`lab-04`](lab-04/) | Level 3 course project specification | Outlines the requirements for a team-built database application that combines a relational database with a NoSQL or vector database. Covers data modeling and implementation across the chosen systems. |
| [`lab-05`](lab-05/) | Data manipulation, joins, and set operations | Populate the hostel database and update records for checkouts, payments, and staff salaries. Use joins to report on allocations, bed availability, and facility use, and use `UNION ALL`, `INTERSECT`, and `EXCEPT` to compare result sets. |
| [`lab-06`](lab-06/) | Nested and correlated subqueries | Use `IN`, `ANY`, `ALL`, `EXISTS`, and `NOT EXISTS` to compare hostel capacities, find students without payments, and identify the highest-paid staff in each hostel. |
| [`lab-07`](lab-07/) | Stored procedures, functions, and triggers | Validate payment amounts, audit changes, and issue receipts with triggers. Use procedures to return hostel rosters and payment summaries, and functions to calculate student ages and payment totals. |
| [`lab-08`](lab-08/) | Transactions and isolation levels | Compare all four isolation levels across two SQL sessions using an e-commerce schema. Observe dirty reads, non-repeatable reads, consistent snapshots, and inserts that wait for locks. |
| [`lab-09`](lab-09/) | Common table expressions and Redis | Use common table expressions and `CASE` to analyze hostel payments, occupancy, and facility use. In Redis, model PromptPal quotas, chat histories, profiles, and leaderboards with strings, lists, hashes, sets, and sorted sets, and set expirations for temporary keys. |
| [`lab-10`](lab-10/) | Neo4j and Cypher | Query the Movies graph by matching people, films, and relationships. Combine results with `UNION` and `UNION ALL`, count relationship types, and verify how creating and deleting nodes changes the graph. |

---

## Directory Organization

Each `lab-XX/` directory contains the exercise instructions. Implementation labs also include the relevant setup or solution scripts, datasets, and worked examples. Execution screenshots are grouped in `screenshots/` where available. Lab 01 stores its setup screenshots in `figs/`.

---

## Technologies & Environments

- **Relational databases** — MySQL and MariaDB
- **Key-value database** — Redis with `redis-cli`
- **Graph database** — Neo4j with Cypher
- **Graphical clients** — MySQL Workbench and Neo4j Browser

---

## Getting Started & Execution

### 1. Relational Database Setup (Labs 01–08)

From the repository root, connect to your local MySQL or MariaDB server.

```bash
mysql -u your_username -p
```

At the SQL prompt, run the Lab 05 script. It recreates the `hostel` database and runs the exercises, so use a local lab instance with support for `INTERSECT` and `EXCEPT`.

```sql
SOURCE lab-05/pes1ug25cs843_lab_05.sql;
```

For Lab 08, open two client sessions and run each block in the session indicated by the [transaction script](lab-08/pes1ug25cs843_lab_08.sql).

### 2. Redis Key-Value Operations (Lab 09)

Start Redis in one terminal, then open the interactive client in another.

```bash
redis-server
```

```bash
redis-cli
```

To load the PromptPal practice data, run the following from the repository root in your shell. The seed script clears the selected Redis database with `FLUSHDB`, so use a disposable instance.

```bash
sed '/^[[:space:]]*#/d; /^[[:space:]]*$/d' lab-09/lab-09-task-02-dataset/promptpal_redis_seed.redis | redis-cli
```

Run the [Redis exercises](lab-09/pes1ug25cs843-lab-09-redis.txt) in the interactive client, one question at a time.

### 3. Neo4j Graph Database (Lab 10)

1. Create a Neo4j Sandbox with the Movies dataset using the [Lab 10 instructions](lab-10/lab-10-instructions.pdf).
2. Open Neo4j Browser and sign in with your Sandbox credentials.
3. Run the Cypher queries from the [Lab 10 report](lab-10/pes1ug25cs843-lab-10-report.pdf) to explore and modify the Movies graph.

---

## License

This repository is licensed under the [MIT License](LICENSE).
