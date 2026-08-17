# Plant Shop E-Commerce SQL Project (PostgreSQL)

A SQL portfolio project modeled on a plant-selling e-commerce business:
plants, planters, soil, tools, and seeds — with analytical queries covering
revenue, seasonality, customer segmentation, and a couple of plant-specific
metrics you won't find in a generic e-commerce template.

## Files

| File | Purpose |
|---|---|
| `01_schema.sql` | Table definitions, constraints, indexes |
| `02_seed_data.sql` | 60 customers, 49 products, 550 orders, 1,390 order lines, 499 payments, 320 reviews |
| `03_analysis_queries.sql` | 15 analytical queries |
| `gen_data.py` | Script that generated the seed data (fixed random seed, reproducible) |

## What makes this plant-specific

- **`products.light_requirement`, `difficulty_level`, `pet_safe`** — every
  plant row carries care attributes (hard goods like pots/soil have `NULL`
  here), enabling merchandising-style queries like "what sells well among
  pet-safe, low-light plants for beginners."
- **`reviews.plant_survived`** — a boolean unique to plant retail: did the
  plant live? This powers a survival-rate-by-product query that flags
  fragile SKUs (rare aroids, fiddle leaf figs) that might need better
  packaging or clearer care instructions.
- **`orders.season`** — precomputed spring/summer/fall/winter tag. Seed
  data is weighted so order volume peaks in spring/early summer (the real
  growing-season pattern plant retailers see), so the seasonality query
  isn't flat.
- **Higher return rate** than a typical retailer (~7–8% vs ~5%) since live
  goods are more prone to shipping damage — reflected in the order status
  mix.
- **Wholesale segment** represents florists, offices, and interior
  plantscapers buying in bulk, alongside standard and VIP retail customers.

## Schema overview

```
customers ──< orders ──< order_items >── products ──< categories (self-referencing)
                │                            │
                └──< payments                └──< reviews >── customers
```

`order_items.unit_price` locks in the price at time of purchase, separate
from `products.unit_price`, so historical revenue stays accurate if prices
change. `orders.discount_amount` applies once per order.

## How to run it

```bash
createdb plant_shop_demo
psql plant_shop_demo -f 01_schema.sql
psql plant_shop_demo -f 02_seed_data.sql
psql plant_shop_demo -f 03_analysis_queries.sql
```

## Query index

1. Net monthly revenue (gross, discounts, net, AOV)
2. Revenue by season — spring/summer vs fall/winter
3. Top 10 products by revenue and profit
4. Revenue and margin by category
5. **Plant survival rate by product** (plant-specific)
6. **Pet-safe vs. non-pet-safe sales split** (plant-specific)
7. **Sales by light requirement & difficulty level** (plant-specific)
8. Customer lifetime value — top 15
9. RFM segmentation (Recency/Frequency/Monetary, via `NTILE`)
10. Monthly cohort retention
11. Product affinity — "frequently bought together" (e.g. plant + planter + soil)
12. Order status breakdown & return rate
13. Running total of daily net revenue (window function)
14. Revenue by customer segment (standard/VIP/wholesale)
15. Win-back list — customers inactive 90+ days

## Possible extensions

- Add a `plant_care_guides` table and join it to low-survival-rate products
- Track `shipping_temperature` or `packaging_type` to correlate with survival rate
- Add a `subscription_orders` table for "plant of the month" recurring revenue
- Build a dashboard on top of query 1 (revenue) and query 5 (survival rate)
