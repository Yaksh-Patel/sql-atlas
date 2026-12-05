// Deterministic fixture data shared by the Node and browser experiments.
// 3 tables x 50 rows per test (8 tests), plus one 5,000-row orders test.

function rng(seed) {
  let s = seed >>> 0;
  return () => ((s = (s * 1664525 + 1013904223) >>> 0) / 2 ** 32);
}

export const SCHEMA = `
CREATE TABLE customers (customer_id int PRIMARY KEY, name text NOT NULL, city text, signup_date date);
CREATE TABLE products  (product_id int PRIMARY KEY, name text NOT NULL, category text, price numeric(10,2));
CREATE TABLE orders    (order_id int PRIMARY KEY, customer_id int, product_id int, qty int,
                        amount numeric(10,2), ordered_at timestamp, shipped boolean);
`;

const CITIES = ['Pune', 'Mumbai', 'Delhi', 'Ahmedabad', null];
const CATS = ['books', 'games', 'garden', 'kitchen'];

function q(v) {
  if (v === null) return 'NULL';
  if (typeof v === 'number' || typeof v === 'boolean') return String(v);
  return `'${String(v).replace(/'/g, "''")}'`;
}

export function testData(seed, orderRows = 50) {
  const r = rng(seed);
  const cust = [], prod = [], ord = [];
  for (let i = 1; i <= 50; i++) {
    const d = new Date(Date.UTC(2025, 0, 1) + Math.floor(r() * 365) * 86400000);
    cust.push(`(${i}, ${q('cust ' + i)}, ${q(CITIES[i % 5])}, ${q(d.toISOString().slice(0, 10))})`);
    prod.push(`(${i}, ${q('prod ' + i)}, ${q(CATS[i % 4])}, ${(r() * 500 + 1).toFixed(2)})`);
  }
  for (let i = 1; i <= orderRows; i++) {
    const ts = new Date(Date.UTC(2025, 0, 1) + Math.floor(r() * 365 * 86400) * 1000);
    ord.push(`(${i}, ${1 + Math.floor(r() * 50)}, ${1 + Math.floor(r() * 50)}, ${1 + Math.floor(r() * 5)}, ` +
      `${(r() * 900 + 5).toFixed(2)}, ${q(ts.toISOString().replace('T', ' ').slice(0, 19))}, ${r() > 0.3})`);
  }
  return `INSERT INTO customers VALUES ${cust.join(',')};
INSERT INTO products VALUES ${prod.join(',')};
INSERT INTO orders VALUES ${ord.join(',')};`;
}

// 8 tests: 7 x 50-row orders + 1 x 5,000-row orders (the "large" test).
export const TESTS = Array.from({ length: 8 }, (_, i) => testData(100 + i, i === 7 ? 5000 : 50));

// A realistic medium-difficulty user answer: join + group + window.
export const USER_QUERY = `
-- top product per city by revenue
WITH rev AS (
  SELECT c.city, p.product_id, SUM(o.amount) AS revenue
  FROM orders o
  JOIN customers c ON c.customer_id = o.customer_id
  JOIN products p ON p.product_id = o.product_id
  GROUP BY c.city, p.product_id
)
SELECT city, product_id, revenue
FROM (SELECT *, DENSE_RANK() OVER (PARTITION BY city ORDER BY revenue DESC) AS rk FROM rev) t
WHERE rk = 1
ORDER BY city NULLS LAST, product_id;
`;

// One row per type the grader must handle.
export const TYPES_QUERY = `
SELECT 1::int AS i, 9007199254740993::bigint AS big, 12.50::numeric(10,2) AS num, 1.0/3 AS div,
       0.1::float8 + 0.2::float8 AS flt, DATE '2024-02-29' AS d, TIMESTAMP '2024-12-31 23:59:59.5' AS ts,
       TIMESTAMPTZ '2024-06-01 10:00:00+05:30' AS tstz, INTERVAL '1 day 02:03:04' AS iv, true AS b,
       NULL::int AS n, 'Ünïcode ✓' AS t, ARRAY[1,2] AS arr, '{"a":1}'::jsonb AS j, 5 / 2 AS intdiv`;
