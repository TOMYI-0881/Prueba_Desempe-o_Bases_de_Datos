# EcoMarket Riwi S.A.S. — Workspace Data Modernization Project

## Project Description

EcoMarket Riwi S.A.S. is a company that distributes fresh food to supermarkets,
restaurants, and specialty stores across several cities. The company used to
run its entire operation from a single, manually updated Excel file, which led
to duplicated customers, inconsistent product names, repeated distribution
centers, inconsistent city names, and unreliable reports.

This project transforms that raw Excel data into a normalized relational
database, implemented in PostgreSQL, along with the SQL scripts needed to
create the schema, load the data, manipulate records, and answer real
business questions.

## Technologies

- SQL (DDL, DML, DQL)
- PL/pgSQL (for the stored function)
- Graphviz (for the Entity Relationship Diagram)

## Database Engine

- **PostgreSQL 16**
- Database name: `bd_thomas_garcia_esthercita`

## Normalization Process

**Initial state**: a single Excel sheet mixing customers, products,
categories, cities, distribution centers, orders, order lines, and inventory
in a few flat tables, with repeated text values (city and product names
typed inconsistently) and denormalized attributes.

**Problems found**:

- Repeated/duplicated text for cities, products, and categories instead of
  using foreign keys to shared lookup tables.
- Prices stored using comma as the decimal separator (`2,5`), incompatible
  with PostgreSQL's `NUMERIC` type.
- No uniqueness constraints, so nothing prevented duplicate order lines or
  duplicate inventory records for the same product/center pair.

**Transformations applied**:

- **1NF**: every column holds a single atomic value; no repeating groups.
  Order lines were already split into `order_detail`, one row per
  product per order.
- **2NF**: every table uses a single-column surrogate key (`id`), so there
  are no partial dependencies on part of a composite key.
- **3NF**: checked every non-key attribute for transitive dependencies.
  One important finding: `id_city` in `eco_order` was initially assumed to be
  redundant with the city of `id_distribution_center`, but a row-by-row check
  against the source data proved this false (e.g. order `O1009` uses a
  distribution center located in Barranquilla but has its own city set to
  Cartagena, and the same customer appears with different cities across
  different orders). Since it is not functionally dependent on any other
  attribute already in the table, it was kept as an independent, legitimate
  attribute of the order, satisfying 3NF.
- Decimal prices were converted from comma to dot notation during the load
  (e.g. `2,5` → `2.5`).

**Final normalized model**: 9 tables — `eco_country`, `eco_city`,
`eco_customer`, `eco_category`, `eco_product`, `eco_distribution_center`,
`eco_order`, `eco_order_detail`, `eco_inventory` — all in 3NF.

## Database Schema

All tables and columns use English names with the `eco_` prefix.

| Table                     | Purpose                  | Key relationships                                          |
| ------------------------- | ------------------------ | ---------------------------------------------------------- |
| `eco_country`             | Country catalog          | —                                                          |
| `eco_city`                | City catalog             | FK → `eco_country`                                         |
| `eco_customer`            | Customers                | —                                                          |
| `eco_category`            | Product categories       | —                                                          |
| `eco_product`             | Products                 | FK → `eco_category`                                        |
| `eco_distribution_center` | Logistics centers        | FK → `eco_city`                                            |
| `eco_order`               | Orders                   | FK → `eco_customer`, `eco_city`, `eco_distribution_center` |
| `eco_order_detail`        | Order line items         | FK → `eco_order`, `eco_product`                            |
| `eco_inventory`           | Stock per product/center | FK → `eco_product`, `eco_distribution_center`              |

Every table defines named `PRIMARY KEY`, `FOREIGN KEY`, and `UNIQUE`
constraints explicitly (no shorthand), plus `CHECK` constraints on
`quantity`, `unit_price`, and `stock` to prevent negative values.

## Entity Relationship Diagram

See `er_diagram.png` / `er_diagram.pdf`. It includes every entity, its full
column list with data types, primary keys (PK), foreign keys (FK), and the
cardinality (`1..N`) of each relationship.

## Database Creation Instructions

```bash
# 1. Create the database
psql -U postgres -c "CREATE DATABASE bd_thomas_garcia_esthercita;"

# 2. Create the schema (tables, sequences, constraints, indexes)
psql -U postgres -d bd_thomas_garcia_esthercita -f ecomarket_setup.sql
```

`ecomarket_setup.sql` already includes `DROP TABLE/SEQUENCE IF EXISTS`
statements at the top, so it can be re-run safely at any time to rebuild
the schema from scratch.

## Data Loading Instructions

Data loading is included in the same `ecomarket_setup.sql` file, right after
the table creation statements, as a series of explicit `INSERT` statements
built from the original Excel file. This approach was chosen (over CSV/COPY)
because the source dataset is small (under 100 rows total) and using
`INSERT` keeps the whole schema + data setup in a single, portable,
version-controllable script that works identically on any PostgreSQL
instance without depending on local file paths.

After loading, sequences are synced with `setval()` so that any new record
inserted afterwards continues numbering correctly from the last loaded ID.

## SQL Query Explanation

`ecomarket_business_queries.sql` contains 6 queries, each answering a
specific business need:

1. **Available inventory per product** — total stock per product across all
   centers, for procurement planning.
2. **Order history by city** — order volume grouped by destination city, for
   commercial strategy.
3. **Total sold by category** — revenue per product category, for financial
   analysis.
4. **Products with lowest inventory** — the 5 products closest to running
   out, for logistics planning.
5. **Customers with the most orders** — the most active customers, for
   account management.
6. **Inventory value per distribution center** — stock valued using each
   product's average unit price observed in `eco_order_detail` (there is no
   separate catalog price table), summed per center, for financial oversight.

`ecomarket_dml_scripts.sql` contains the three required data manipulation
operations — insert a customer with an order, update a distribution center,
and delete a product with no orders — each tested against the live database,
including a demonstration that the foreign key constraint blocks deleting a
product that still has orders.

`ecomarket_views.sql` and `ecomarket_stored_procedure.sql` contain the two
extra-credit items: two commercial analysis views and a customer lookup
function (`fn_get_customer`) that returns one customer by ID or all
customers when called with `NULL`.

## Developer Information

- **Name**: Thomas Eaton García Navas
- **Clan**: Esthercita
- **Program**: Riwi — Módulo 4, Bases de Datos Relacionales
-  **Repository**: https://github.com/TOMYI-0881/Prueba_Desempe-o_Bases_de_Datos.git
