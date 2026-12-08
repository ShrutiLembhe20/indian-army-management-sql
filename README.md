# Indian Army Management System (MySQL Database)

A MySQL database project that models army personnel management. It includes the schema, sample data, and a complete walkthrough of SQL concepts with comments.

## Tables
`commands` · `units` · `ranks` · `personnel` · `training_courses` · `personnel_training` · `equipment` · `inventory_items`

Relationships link personnel to ranks and units, and units to commands, using primary and foreign keys.

## SQL Concepts Covered
- SELECT, WHERE, ORDER BY, GROUP BY, HAVING
- INSERT, UPDATE, DELETE, TRUNCATE
- INNER, LEFT, RIGHT, FULL (via UNION) and CROSS joins
- Single-row, multi-row (IN / ANY / ALL) and correlated subqueries
- ALTER TABLE (ADD, DROP, MODIFY, CHANGE)
- Constraints: UNIQUE, NOT NULL, DEFAULT, CHECK, FOREIGN KEY
- Triggers with an audit table

## Tech Stack
MySQL (works with MySQL Workbench, phpMyAdmin or the command line)

## How to Run
```bash
mysql -u root -p < Indian_Army_Management_System.sql
```
The script drops and recreates the database `indian_army_db_S`, so run it on a test setup.

## Screenshots
Add an ER diagram or query output screenshots here.
