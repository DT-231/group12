-- ================================================
-- CEO DASHBOARD SQL FUNCTIONS
-- ================================================
-- These functions provide optimized queries for the CEO Dashboard

-- ================================================
-- 1. Dashboard Summary Function
-- ================================================
CREATE OR REPLACE FUNCTION integration.api_get_dashboard_summary(
    p_date_from DATE,
    p_date_to DATE,
    p_filters JSON DEFAULT '{}'::json
)
RETURNS JSON AS $$
DECLARE
    v_result JSON;
    v_total_payroll NUMERIC(15,2);
    v_active_headcount INTEGER;
    v_avg_compensation NUMERIC(15,2);
    v_benefits_cost NUMERIC(15,2);
    v_timeseries JSON;
    v_breakdowns JSON;
BEGIN
    -- Total Payroll YTD
    SELECT COALESCE(SUM(pr.gross_amount), 0)
    INTO v_total_payroll
    FROM integration.payrun pr
    JOIN integration.payroll_period pp ON pr.period_id = pp.period_id
    WHERE pp.start_date >= p_date_from
      AND pp.end_date <= p_date_to;

    -- Active Headcount
    SELECT COUNT(*)
    INTO v_active_headcount
    FROM integration.employee
    WHERE employment_status = 'ACTIVE'
      AND (termination_date IS NULL OR termination_date > CURRENT_DATE);

    -- Average Compensation (monthly salary)
    SELECT COALESCE(AVG(c.amount), 0)
    INTO v_avg_compensation
    FROM integration.compensation c
    WHERE c.comp_type = 'SALARY'
      AND c.is_recurring = true
      AND c.effective_from <= p_date_to
      AND (c.effective_to IS NULL OR c.effective_to >= p_date_from);

    -- Benefits Cost (placeholder - implement when benefits data available)
    v_benefits_cost := 0;

    -- Time Series Data (earnings by period)
    SELECT json_agg(ts_data)
    INTO v_timeseries
    FROM (
        SELECT 
            pp.period_code,
            pp.start_date::text as period_start,
            pp.end_date::text as period_end,
            COALESCE(SUM(pr.gross_amount), 0) as total_earnings,
            COUNT(DISTINCT pr.employee_id) as employee_count
        FROM integration.payroll_period pp
        LEFT JOIN integration.payrun pr ON pp.period_id = pr.period_id
        WHERE pp.start_date >= p_date_from
          AND pp.end_date <= p_date_to
        GROUP BY pp.period_id, pp.period_code, pp.start_date, pp.end_date
        ORDER BY pp.start_date
    ) ts_data;

    -- Breakdowns by department (placeholder - implement when org data available)
    v_breakdowns := json_build_object(
        'by_department', '[]'::json,
        'by_type', '[]'::json
    );

    -- Build final result
    v_result := json_build_object(
        'totals', json_build_object(
            'total_payroll_ytd', v_total_payroll,
            'active_headcount', v_active_headcount,
            'avg_compensation', v_avg_compensation,
            'benefits_cost_ytd', v_benefits_cost
        ),
        'timeseries', COALESCE(v_timeseries, '[]'::json),
        'breakdowns', v_breakdowns
    );

    RETURN v_result;
END;
$$ LANGUAGE plpgsql;

-- ================================================
-- 2. Employee List with Summary Function
-- ================================================
CREATE OR REPLACE FUNCTION integration.api_get_employees_list(
    p_page INTEGER DEFAULT 1,
    p_page_size INTEGER DEFAULT 20,
    p_search TEXT DEFAULT NULL,
    p_status TEXT DEFAULT NULL
)
RETURNS JSON AS $$
DECLARE
    v_result JSON;
    v_offset INTEGER;
    v_total INTEGER;
BEGIN
    v_offset := (p_page - 1) * p_page_size;

    -- Get total count
    SELECT COUNT(*)
    INTO v_total
    FROM integration.employee e
    WHERE (p_search IS NULL OR 
           e.first_name ILIKE '%' || p_search || '%' OR
           e.last_name ILIKE '%' || p_search || '%' OR
           e.email ILIKE '%' || p_search || '%' OR
           e.employee_code ILIKE '%' || p_search || '%')
      AND (p_status IS NULL OR e.employment_status = p_status);

    -- Get paginated data with current salary
    SELECT json_build_object(
        'total', v_total,
        'page', p_page,
        'page_size', p_page_size,
        'items', COALESCE(json_agg(employee_data), '[]'::json)
    )
    INTO v_result
    FROM (
        SELECT 
            e.employee_id,
            e.employee_code,
            e.first_name,
            e.last_name,
            e.full_name,
            e.date_of_birth,
            e.gender,
            e.email,
            e.phone,
            e.hire_date,
            e.employment_status,
            (
                SELECT c.amount
                FROM integration.compensation c
                WHERE c.employee_id = e.employee_id
                  AND c.comp_type = 'SALARY'
                  AND c.effective_from <= CURRENT_DATE
                  AND (c.effective_to IS NULL OR c.effective_to >= CURRENT_DATE)
                ORDER BY c.effective_from DESC
                LIMIT 1
            ) as current_salary
        FROM integration.employee e
        WHERE (p_search IS NULL OR 
               e.first_name ILIKE '%' || p_search || '%' OR
               e.last_name ILIKE '%' || p_search || '%' OR
               e.email ILIKE '%' || p_search || '%' OR
               e.employee_code ILIKE '%' || p_search || '%')
          AND (p_status IS NULL OR e.employment_status = p_status)
        ORDER BY e.created_at DESC
        LIMIT p_page_size OFFSET v_offset
    ) employee_data;

    RETURN v_result;
END;
$$ LANGUAGE plpgsql;

-- ================================================
-- 3. Alerts - Birthdays This Month
-- ================================================
CREATE OR REPLACE FUNCTION integration.alerts_get_birthdays_this_month()
RETURNS TABLE(
    employee_id UUID,
    employee_code VARCHAR,
    full_name VARCHAR,
    email VARCHAR,
    date_of_birth DATE,
    birthday_this_month DATE
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        e.employee_id,
        e.employee_code,
        e.full_name,
        e.email,
        e.date_of_birth,
        (DATE_TRUNC('year', CURRENT_DATE) + 
         (EXTRACT(MONTH FROM e.date_of_birth) - 1) * INTERVAL '1 month' + 
         (EXTRACT(DAY FROM e.date_of_birth) - 1) * INTERVAL '1 day')::DATE as birthday_this_month
    FROM integration.employee e
    WHERE e.date_of_birth IS NOT NULL
      AND EXTRACT(MONTH FROM e.date_of_birth) = EXTRACT(MONTH FROM CURRENT_DATE)
      AND e.employment_status = 'ACTIVE'
    ORDER BY EXTRACT(DAY FROM e.date_of_birth);
END;
$$ LANGUAGE plpgsql;

-- ================================================
-- 4. Alerts - Work Anniversaries This Month
-- ================================================
CREATE OR REPLACE FUNCTION integration.alerts_get_anniversaries_this_month()
RETURNS TABLE(
    employee_id UUID,
    employee_code VARCHAR,
    full_name VARCHAR,
    email VARCHAR,
    hire_date DATE,
    years_of_service INTEGER,
    anniversary_this_month DATE
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        e.employee_id,
        e.employee_code,
        e.full_name,
        e.email,
        e.hire_date,
        EXTRACT(YEAR FROM AGE(CURRENT_DATE, e.hire_date))::INTEGER as years_of_service,
        (DATE_TRUNC('year', CURRENT_DATE) + 
         (EXTRACT(MONTH FROM e.hire_date) - 1) * INTERVAL '1 month' + 
         (EXTRACT(DAY FROM e.hire_date) - 1) * INTERVAL '1 day')::DATE as anniversary_this_month
    FROM integration.employee e
    WHERE e.hire_date IS NOT NULL
      AND EXTRACT(MONTH FROM e.hire_date) = EXTRACT(MONTH FROM CURRENT_DATE)
      AND e.employment_status = 'ACTIVE'
      AND EXTRACT(YEAR FROM AGE(CURRENT_DATE, e.hire_date)) > 0
    ORDER BY EXTRACT(DAY FROM e.hire_date);
END;
$$ LANGUAGE plpgsql;

-- ================================================
-- 5. Employee Detail with Related Data
-- ================================================
CREATE OR REPLACE FUNCTION integration.api_get_employee_detail(p_employee_id UUID)
RETURNS JSON AS $$
DECLARE
    v_result JSON;
BEGIN
    SELECT json_build_object(
        'employee', (
            SELECT row_to_json(e.*)
            FROM integration.employee e
            WHERE e.employee_id = p_employee_id
        ),
        'current_compensation', (
            SELECT json_agg(comp_data)
            FROM (
                SELECT 
                    c.compensation_id,
                    c.comp_type,
                    c.amount,
                    c.currency,
                    c.is_recurring,
                    c.is_taxable,
                    c.effective_from,
                    c.effective_to
                FROM integration.compensation c
                WHERE c.employee_id = p_employee_id
                  AND c.effective_from <= CURRENT_DATE
                  AND (c.effective_to IS NULL OR c.effective_to >= CURRENT_DATE)
                ORDER BY c.effective_from DESC
            ) comp_data
        ),
        'recent_payruns', (
            SELECT json_agg(payrun_data)
            FROM (
                SELECT 
                    pr.payrun_id,
                    pp.period_code,
                    pp.start_date,
                    pp.end_date,
                    pr.gross_amount,
                    pr.total_deductions,
                    pr.net_amount,
                    pr.payment_status,
                    pr.paid_at
                FROM integration.payrun pr
                JOIN integration.payroll_period pp ON pr.period_id = pp.period_id
                WHERE pr.employee_id = p_employee_id
                ORDER BY pp.start_date DESC
                LIMIT 12
            ) payrun_data
        )
    )
    INTO v_result;

    RETURN v_result;
END;
$$ LANGUAGE plpgsql;

-- ================================================
-- Grant permissions
-- ================================================
GRANT EXECUTE ON FUNCTION integration.api_get_dashboard_summary(DATE, DATE, JSON) TO PUBLIC;
GRANT EXECUTE ON FUNCTION integration.api_get_employees_list(INTEGER, INTEGER, TEXT, TEXT) TO PUBLIC;
GRANT EXECUTE ON FUNCTION integration.alerts_get_birthdays_this_month() TO PUBLIC;
GRANT EXECUTE ON FUNCTION integration.alerts_get_anniversaries_this_month() TO PUBLIC;
GRANT EXECUTE ON FUNCTION integration.api_get_employee_detail(UUID) TO PUBLIC;

-- ================================================
-- Test queries (comment out in production)
-- ================================================
-- Test dashboard summary
-- SELECT integration.api_get_dashboard_summary(
--     (CURRENT_DATE - INTERVAL '1 year')::DATE,
--     CURRENT_DATE,
--     '{}'::json
-- );

-- Test employee list
-- SELECT integration.api_get_employees_list(1, 10, NULL, 'ACTIVE');

-- Test birthdays
-- SELECT * FROM integration.alerts_get_birthdays_this_month();

-- Test anniversaries
-- SELECT * FROM integration.alerts_get_anniversaries_this_month();
