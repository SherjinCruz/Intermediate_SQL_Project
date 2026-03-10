-- public.cohort_analysis source

CREATE OR REPLACE VIEW public.cohort_analysis
AS WITH customer_revenue AS (
      SELECT s.customerkey,
         s.orderdate,
         sum(s.quantity::double precision * s.netprice * s.exchangerate) AS net_revenue,
         count(s.orderkey) AS count,
         c.countryfull,
         c.age,
         c.givenname,
         c.surname
      FROM sales s
      LEFT JOIN customer c ON c.customerkey = s.customerkey
      GROUP BY s.customerkey, s.orderdate, c.countryfull, c.age, c.givenname, c.surname
        )
SELECT customerkey,
      orderdate,
      net_revenue,
      count,
      countryfull,
      age,
      concat(TRIM(BOTH FROM givenname), ' ', TRIM(BOTH FROM surname)) AS cleaned_name,
      min(orderdate) OVER (PARTITION BY customerkey) AS first_purchase_date,
      EXTRACT(year FROM min(orderdate) OVER (PARTITION BY customerkey)) AS cohort_year
FROM customer_revenue cr;
