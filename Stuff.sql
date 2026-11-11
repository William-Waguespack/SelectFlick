.headers on

WITH exchange AS (
    SELECT
        strftime('%Y', l.l_shipdate) AS year,
        s.s_nationkey AS nationkey,
        SUM(l.l_quantity) AS quantity,
        COUNT(*) AS itemCount
    FROM lineitem l
    JOIN supplier s ON l.l_suppkey = s.s_suppkey
    JOIN orders o ON l.l_orderkey = o.o_orderkey
    JOIN customer c ON o.o_custkey = c.c_custkey
    WHERE l.l_shipdate >= '1997-01-01'
      AND l.l_shipdate <  '1999-01-01'
      AND s.s_nationkey <> c.c_nationkey
    GROUP BY strftime('%Y', l.l_shipdate), s.s_nationkey

    UNION ALL

    SELECT
        strftime('%Y', l.l_shipdate) AS year,
        c.c_nationkey AS nationkey,
        -SUM(l.l_quantity) AS quantity,
        -COUNT(*) AS itemCount
    FROM lineitem l
    JOIN supplier s ON l.l_suppkey = s.s_suppkey
    JOIN orders o ON l.l_orderkey = o.o_orderkey
    JOIN customer c ON o.o_custkey = c.c_custkey
    WHERE l.l_shipdate >= '1997-01-01'
      AND l.l_shipdate <  '1999-01-01'
      AND s.s_nationkey <> c.c_nationkey
    GROUP BY strftime('%Y', l.l_shipdate), c.c_nationkey
)
SELECT
    n.n_name,
    COALESCE(SUM(CASE
        WHEN e.year = '1997' THEN e.itemCount
        ELSE 0
    END), 0) AS "1997",
    COALESCE(SUM(CASE
        WHEN e.year = '1998' THEN e.itemCount
        ELSE 0
    END), 0) AS "1998"
FROM nation n
LEFT JOIN exchange e ON n.n_nationkey = e.nationkey
GROUP BY n.n_nationkey, n.n_name
ORDER BY n.n_name;