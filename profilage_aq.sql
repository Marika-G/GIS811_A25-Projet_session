/*
Déterminer la structure des données et en faire la cartographie
*/

--Info pour cataloguer et déterminer la structure
use schema information_schema;

select distinct table_schema from columns;

select table_schema
    , table_name
    , column_name
    , is_nullable
    , data_type
    , character_maximum_length
    , numeric_precision
    , numeric_scale
    , datetime_precision
    , maximum_cardinality
    , is_identity
    , is_self_referencing
    , "COMMENT"
from columns
where table_schema in ('HR', 'INVENTORY', 'POS')
order by table_schema, table_name;

-- Nombre d'enregistrements par table
with records_counts as (select 'hr.employees' table_name, count(1) record_count
from hr.employees
union
select 'hr.payroll' table_name, count(1) record_count
from hr.payroll
union
select 'inventory.products' table_name, count(1) record_count
from inventory.products
union
select 'inventory.receipts' table_name, count(1) record_count
from inventory.receipts
union
select 'inventory.stock' table_name, count(1) record_count
from inventory.stock
union
select 'inventory.suppliers' table_name, count(1) record_count
from inventory.suppliers
union
select 'pos.customers' table_name, count(1) record_count
from pos.customers
union
select 'pos.orders' table_name, count(1) record_count
from pos.orders
union
select 'pos.order_details' table_name, count(1) record_count
from pos.order_details
union
select 'pos.pets' table_name, count(1) record_count
from pos.pets
union
select 'pos.products' table_name, count(1) record_count
from pos.products
union
select 'pos.stores' table_name, count(1) record_count
from pos.stores)
select * from records_counts order by record_count;

/*
Requêtes pour vérifier la présence et l'unicité des clés primaires
*/
use database DB_ANIMALIA;

-- Complétude
select 'employee_id' PK, count(1) null_pk
from hr.employees
where employee_id is null
union
select 'store_id' PK, count(1) null_pk
from pos.stores
where store_id is null
union
select 'supplier_id' PK, count(1) null_pk
from inventory.suppliers
where supplier_id is null
union
select 'product_id' PK, count(1) null_pk
from pos.products
where product_id is null
union
select 'pet_id' PK, count(1) null_pk
from pos.pets
where pet_id is null;


-- Unicité
select 'employee_id' PK, round(count(distinct employee_id)/count(1), 2) fract_unique
from hr.employees
union
select 'store_id' PK, round(count(distinct store_id)/count(1), 2) fract_unique
from pos.stores
union
select 'supplier_id' PK, round(count(distinct supplier_id)/count(1), 2) fract_unique
from inventory.suppliers
union
select 'product_id' PK, round(count(distinct product_id)/count(1), 2) fract_unique
from pos.products
union
select 'pet_id' PK, round(count(distinct pet_id)/count(1), 2) fract_unique
from pos.pets;


/*
Requêtes pour vérifier les clés référentielles
*/

-- Intégrité référentielle dnas la table employés
select count(1) 
from hr.employees
where fk_supervisor_id is null;

select *
from hr.employees
where fk_supervisor_id is null;

select count(1) bad_FK
from hr.employees
where fk_supervisor_id not in (select distinct employee_id from hr.employees);

select *
from hr.employees
where fk_supervisor_id not in (select distinct employee_id from hr.employees);

select fk_supervisor_id, count(1)
from (select * from hr.employees where fk_supervisor_id not in (select distinct employee_id from hr.employees))
group by fk_supervisor_id;


/*
Vérification des autres tables
*/

select * from pos.stores; -- boutique 5954 a mauvais format de code postal

select * from inventory.suppliers;

select * from pos.products limit 10;

select * from pos.pets limit 10;


select count(distinct pet_type) nb_types
from pos.pets
group by pet_breed
order by nb_types desc;
