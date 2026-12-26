-- Finds lapsed customers and what they bought.
-- Lapsed: 2+ purchases, the last one 601 to 1,050 days before as_of_date.
WITH params AS (
  SELECT
    DATE '2026-12-26' AS as_of_date,
    600 AS lapsed_after_days,
    1050 AS too_old_after_days
),
-- Made-up opt-outs for this demo
opt_outs AS (
  SELECT user_id
  FROM UNNEST([10, 90, 328]) AS user_id
),
purchases AS (
  SELECT
    o.user_id,
    DATE(o.created_at) AS ordered_on
  FROM `bigquery-public-data.thelook_ecommerce.orders` AS o
  CROSS JOIN params
  WHERE o.status NOT IN ('Cancelled', 'Returned')
    AND DATE(o.created_at) <= params.as_of_date
),
customers AS (
  SELECT
    user_id,
    COUNT(*) AS purchase_count,
    MAX(ordered_on) AS last_ordered_on
  FROM purchases
  GROUP BY user_id
),
lapsed AS (
  SELECT
    c.user_id,
    c.purchase_count,
    c.last_ordered_on,
    DATE_DIFF(p.as_of_date, c.last_ordered_on, DAY) AS days_since_last
  FROM customers AS c
  CROSS JOIN params AS p
  WHERE c.purchase_count >= 2
    AND DATE_DIFF(p.as_of_date, c.last_ordered_on, DAY) > p.lapsed_after_days
    AND DATE_DIFF(p.as_of_date, c.last_ordered_on, DAY) <= p.too_old_after_days
    AND NOT EXISTS (
      SELECT 1 FROM opt_outs AS x WHERE x.user_id = c.user_id
    )
),
-- Up to 3 most recent products per customer, as a JSON list
recent_items AS (
  SELECT
    oi.user_id,
    TO_JSON_STRING(
      ARRAY_AGG(pr.name ORDER BY oi.created_at DESC, oi.id LIMIT 3)
    ) AS recent_products
  FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi
  JOIN lapsed AS l
    ON l.user_id = oi.user_id
  JOIN `bigquery-public-data.thelook_ecommerce.products` AS pr
    ON pr.id = oi.product_id
  CROSS JOIN params
  WHERE oi.status NOT IN ('Cancelled', 'Returned')
    AND DATE(oi.created_at) <= params.as_of_date
    AND pr.name IS NOT NULL
  GROUP BY oi.user_id
)
SELECT
  l.user_id,
  u.first_name,
  l.purchase_count,
  l.last_ordered_on,
  l.days_since_last,
  r.recent_products,
  -- Same customer always lands in the same group for this campaign
  IF(
    MOD(ABS(FARM_FINGERPRINT(CONCAT('winback-2026-12:', CAST(l.user_id AS STRING)))), 100) < 20,
    'control',
    'email'
  ) AS experiment_group
FROM lapsed AS l
JOIN `bigquery-public-data.thelook_ecommerce.users` AS u
  ON u.id = l.user_id
JOIN recent_items AS r
  ON r.user_id = l.user_id
ORDER BY l.user_id;
