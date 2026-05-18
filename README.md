# Apex Bank Management System
## Database Management Systems — Final Project

### Team Members
- Samuel Ziyok      — 230107189
- Duisenbek Yessil  — 230183027

---

## 📁 Repository Structure

```
apex_bank_management_system/
│
├── apex/
│   ├── application_export.sql
│
├── docs/
│   ├── screenshots/
│   ├── documentation.pdf
│   └── apex_bank_erd.png
│
├── sql/
│   ├── 01_tables/
│   ├── 02_insert_data/
│   ├── 03_packages/
│   ├── 04_triggers/
│   ├── 05_views_and_reports/
│
└── README.md

---

## 🗂️ File Descriptions

### 1_tables/01_create_tables.sql
Creates all 9 tables in the correct dependency order:
1. 'branches'
2. 'customers'
3. 'employees'
4. 'accounts'
5. 'cards'
6. 'transactions'
7. 'transfers'
8. 'deposits'
9. 'loans'

### 2_tables/02_insert_data.sql
Populates all 9 tables.

### 3_packages/03_package_spec.sql
Package specification declaring:
- 1 custom exception (`insufficient_funds`)
- 2 collection types (`acc_record_type`, `acc_list_collection`)
- 4 functions
- 10 procedures

### 3_package/04_package_body.sql
Full implementation of all package members:

**Functions:**
| Function | Purpose |
|---|---|
| `get_account_risk` | Returns risk level based on account balance |
| `calc_loan_interest` | Calculates loan interest from principal and rate |
| `calc_transfer_fee` | Calculates transfer fee based on amount |
| `get_customer_total_balance` | Returns total balance across all active accounts |

**Procedures:**
| Procedure | Purpose |
|---|---|
| `secure_withdraw` | Validates and processes a withdrawal |
| `process_deposit` | Inserts deposit record (trigger handles balance) |
| `process_transfer` | Transfers funds between two accounts |
| `apply_monthly_fees` | Batch deducts monthly fee from all active accounts |
| `generate_customer_summary` | Prints customer account summary using local collection |
| `transfer_funds` | Standalone transfer procedure |
| `distribute_employees` | Distributes employees across branches using BULK COLLECT |
| `process_bulk_loan_interest` | Batch processes interest for all active loans |
| `run_batch_audit` | End-of-day audit using acc_list_collection |

### 4_triggers/05_triggers.sql
Contains all 6 triggers:
| Trigger | Purpose |
|---|---|
| `trg_after_deposit` | Auto-updates balance and logs transaction after deposit |
| `trg_validate_account` | Prevents invalid account types, currencies or negative balances |
| `trg_loan_overdue` | Auto-marks loans as OVERDUE when end date passes |
| `trg_account_status_audit` | Logs account status changes via DBMS_OUTPUT |
| `trg_prevent_trans_delete` | Blocks deletion of transaction records |
| `trg_emp_hire_date` | Auto-sets hire date if not provided |

---

## 🚀 Deployment Order

Run the files in this exact order in Oracle SQL Workshop:

```
1. 01_create_tables.sql
2. [Populate tables with data]
3. 03_triggers.sql
4. 04_package_spec.sql
5. 05_package_body.sql
```

> ⚠️ The package specification MUST be compiled before the package body.
> ⚠️ Sequences MUST be reset after data population and before live use.
> ⚠️ Triggers MUST be created before the package body is deployed.

---

## 🛠️ Tools and Technologies

| Tool | Purpose |
|---|---|
| Oracle Database | Data storage and management |
| Oracle APEX 26.1 | UI development via App Builder |
| PL/SQL | Business logic, triggers, procedures, functions |
| SQL Workshop | Writing and testing SQL and PL/SQL |
| MOCKAROO | Initial data generation |

---

## 🏗️ System Architecture

```
UI Layer (Oracle APEX — 12 Pages)
              ↓
PL/SQL Layer (BANK_OPS_PKG + 6 Triggers)
              ↓
Database Layer (9 Tables + Constraints + Relationships)
```

---

## 🔐 Role-Based Access

| Role | Access Level |
|---|---|
| ADMIN | Full system — all 12 pages |
| USER (Teller) | Operational pages only — no Customers, Employees or Reports |
