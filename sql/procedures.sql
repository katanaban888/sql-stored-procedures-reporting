-- Процедура: месячный отчёт по продажам с группировкой по странам
CREATE OR REPLACE PROCEDURE generate_monthly_sales_report(report_month INT, report_year INT)
LANGUAGE plpgsql
AS $$
BEGIN
    DROP TABLE IF EXISTS monthly_sales_report;

    CREATE TABLE monthly_sales_report AS
    SELECT
        c.country,
        COUNT(DISTINCT i.invoice_id) AS total_invoices,
        SUM(i.total) AS total_revenue,
        ROUND(AVG(i.total), 2) AS avg_invoice_value
    FROM invoice i
    JOIN customer c ON i.customer_id = c.customer_id
    WHERE EXTRACT(MONTH FROM i.invoice_date) = report_month
      AND EXTRACT(YEAR FROM i.invoice_date) = report_year
    GROUP BY c.country
    ORDER BY total_revenue DESC;

    RAISE NOTICE 'Отчёт за %/% сгенерирован', report_month, report_year;
END;
$$;

-- Вызов процедуры
CALL generate_monthly_sales_report(1, 2013);
SELECT * FROM monthly_sales_report;

-- Процедура: клиенты с высокими тратами
CREATE OR REPLACE PROCEDURE flag_high_value_customers(min_spent NUMERIC)
LANGUAGE plpgsql
AS $$
BEGIN
    DROP TABLE IF EXISTS high_value_customers;

    CREATE TABLE high_value_customers AS
    SELECT 
        c.customer_id,
        c.first_name || ' ' || c.last_name AS customer_name,
        SUM(i.total) AS total_spent,
        COUNT(i.invoice_id) AS invoice_count
    FROM customer c
    JOIN invoice i ON c.customer_id = i.customer_id
    GROUP BY c.customer_id, customer_name
    HAVING SUM(i.total) > min_spent
    ORDER BY total_spent DESC;
END;
$$;

-- Вызов процедуры
CALL flag_high_value_customers(40);
SELECT * FROM high_value_customers;