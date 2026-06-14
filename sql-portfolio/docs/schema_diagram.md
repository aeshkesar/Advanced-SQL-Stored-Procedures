# Schema Diagram — SalesDB

## Entity Relationship Overview

```
suppliers (supplier_id PK)
    │
    └──► products (product_id PK, supplier_id FK)
              │
              └──► inventory (product_id PK/FK)
              │
              └──► order_items (order_item_id PK, order_id FK, product_id FK)
                        │
                        └──► orders (order_id PK, customer_id FK, employee_id FK)
                                  │
                    ┌─────────────┴─────────────┐
                    ▼                           ▼
            customers                      employees
         (customer_id PK)              (employee_id PK)
```

## Table Reference

| Table | Rows (sample) | Key Columns |
|---|---|---|
| `customers` | 8 | customer_id, region, segment |
| `employees` | 4 | employee_id, region |
| `suppliers` | 3 | supplier_id |
| `products` | 8 | product_id, category, reorder_point |
| `inventory` | 8 | product_id, quantity_on_hand |
| `orders` | 21 | order_id, order_date, status |
| `order_items` | 21 | order_item_id, quantity, unit_price, discount_pct |

## Key Relationships

- One **customer** → many **orders**
- One **employee** → many **orders**
- One **order** → many **order_items**
- One **product** → many **order_items**
- One **supplier** → many **products**
- One **product** → one **inventory** record

## Notes for Power BI

- Connect `orders[order_date]` as the date table axis
- Star schema: `orders` + `order_items` as fact tables; all others as dimensions
- Filter `orders[status] != 'Cancelled'` at the Power Query level for cleaner measures
