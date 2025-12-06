-- ================================================
-- FIX REMAINING ERRORS
-- ================================================

-- ================================================
-- 1. FIRST: Sync payroll_lookup to integration.lookup
-- ================================================
CREATE OR REPLACE FUNCTION integration.sync_payroll_lookups()
RETURNS void AS $$
BEGIN
  -- Sync all payroll lookups to integration.lookup
  INSERT INTO integration.lookup (lookup_id, type, code, name, value, metadata, is_active)
  SELECT 
    gen_random_uuid(),
    pl.lookup_type,
    pl.code,
    pl.name,
    pl.numeric_value,
    pl.metadata,
    pl.is_active
  FROM public.payroll_lookup pl
  ON CONFLICT (type, code) DO UPDATE SET
    name = EXCLUDED.name,
    value = EXCLUDED.value,
    metadata = EXCLUDED.metadata,
    is_active = EXCLUDED.is_active;
    
  RAISE NOTICE 'Payroll lookups synced: % records', (SELECT COUNT(*) FROM public.payroll_lookup);
END;
$$ LANGUAGE plpgsql;

-- ================================================
-- 2. FIX COMPENSATION MAPPING
-- ================================================
CREATE OR REPLACE FUNCTION integration.map_compensation()
RETURNS void AS $$
BEGIN
  -- Map basic salary from Payroll
  INSERT INTO integration.compensation (
    compensation_id, employee_id, comp_type, type_lookup_id,
    amount, currency, is_recurring, is_taxable,
    effective_from, effective_to, created_at
  )
  SELECT 
    gen_random_uuid(),
    ie.employee_id,
    'SALARY',
    (SELECT lookup_id FROM integration.lookup WHERE type = 'COMPENSATION' AND code = 'SALARY'),
    bs.base_amount,
    bs.currency,
    true,
    true,
    bs.effective_from,
    bs.effective_to,
    bs.created_at
  FROM public.basic_salary_history bs
  JOIN public.payroll_employee pe ON bs.employee_id = pe.employee_id
  JOIN integration.employee ie ON pe.employee_code = ie.employee_code
  WHERE NOT EXISTS (
    SELECT 1 FROM integration.compensation c
    WHERE c.employee_id = ie.employee_id
    AND c.comp_type = 'SALARY'
    AND c.effective_from = bs.effective_from
    AND COALESCE(c.effective_to, '9999-12-31'::date) = COALESCE(bs.effective_to, '9999-12-31'::date)
  );

  -- Map other compensation entries (FIXED: Handle NULL type_lookup_id)
  INSERT INTO integration.compensation (
    compensation_id, employee_id, comp_type, type_lookup_id,
    amount, currency, is_recurring, is_taxable,
    effective_from, effective_to, reason, created_at
  )
  SELECT 
    gen_random_uuid(),
    ie.employee_id,
    CASE 
      WHEN ce.type_code ILIKE '%allow%' OR ce.type_code ILIKE '%phụ cấp%' THEN 'ALLOWANCE'
      WHEN ce.type_code ILIKE '%bonus%' OR ce.type_code ILIKE '%thưởng%' THEN 'BONUS'
      WHEN ce.type_code ILIKE '%deduc%' OR ce.type_code ILIKE '%khấu trừ%' THEN 'DEDUCTION'
      ELSE 'ALLOWANCE'
    END,
    -- Map payroll_lookup to integration.lookup, fallback to default
    COALESCE(
      (SELECT il.lookup_id 
       FROM integration.lookup il
       JOIN public.payroll_lookup pl ON il.code = pl.code AND il.type = pl.lookup_type
       WHERE pl.lookup_id = ce.entry_type_lookup_id 
       LIMIT 1),
      -- Fallback: Use default ALLOWANCE lookup
      (SELECT lookup_id FROM integration.lookup WHERE type = 'COMPENSATION' AND code = 'ALLOWANCE')
    ),
    ce.amount,
    ce.currency,
    ce.is_recurring,
    ce.is_taxable,
    ce.effective_from,
    ce.effective_to,
    ce.reason,
    ce.created_at
  FROM public.compensation_entry ce
  JOIN public.payroll_employee pe ON ce.employee_id = pe.employee_id
  JOIN integration.employee ie ON pe.employee_code = ie.employee_code
  WHERE NOT EXISTS (
    SELECT 1 FROM integration.compensation c
    WHERE c.employee_id = ie.employee_id
    AND c.effective_from = ce.effective_from
    AND c.amount = ce.amount
  );

  INSERT INTO integration.sync_log (sync_id, source, target_table, record_count, status)
  VALUES (gen_random_uuid(), 'PAYROLL_DB', 'compensation', 
          (SELECT COUNT(*) FROM integration.compensation), 'SUCCESS');
END;
$$ LANGUAGE plpgsql;

-- ================================================
-- 3. FIX PAYROLL PERIOD & PAYRUN MAPPING
-- ================================================
CREATE OR REPLACE FUNCTION integration.map_payroll_data()
RETURNS void AS $$
BEGIN
  -- Map payroll periods (FIXED: Handle status_lookup_id)
  INSERT INTO integration.payroll_period (
    period_id, code, start_date, end_date, payment_date, status_lookup_id, created_at
  )
  SELECT 
    gen_random_uuid(),
    pp.period_code,
    pp.period_start,
    pp.period_end,
    pp.payment_date,
    -- Map payroll_lookup to integration.lookup, fallback to DRAFT
    COALESCE(
      (SELECT il.lookup_id 
       FROM integration.lookup il
       JOIN public.payroll_lookup pl ON il.code = pl.code AND il.type = pl.lookup_type
       WHERE pl.lookup_id = pp.status_lookup_id 
       LIMIT 1),
      -- Fallback: Use DRAFT status
      (SELECT lookup_id FROM integration.lookup WHERE type = 'PERIOD_STATUS' AND code = 'DRAFT')
    ),
    pp.created_at
  FROM public.payroll_period pp
  ON CONFLICT (code) DO UPDATE SET
    start_date = EXCLUDED.start_date,
    end_date = EXCLUDED.end_date,
    payment_date = EXCLUDED.payment_date,
    status_lookup_id = EXCLUDED.status_lookup_id;

  -- Map payruns (FIXED: Handle account_id properly)
  INSERT INTO integration.payrun (
    payrun_id, period_id, employee_id, account_id,
    gross_amount, total_deductions, payment_status, payment_ref, paid_at, created_at
  )
  SELECT 
    gen_random_uuid(),
    ipp.period_id,
    ie.employee_id,
    iba.account_id,
    pr.gross_amount,
    pr.total_deductions,
    pr.payment_status,
    pr.bank_payment_ref,
    pr.paid_at,
    pr.created_at
  FROM public.payrun pr
  JOIN public.payroll_employee pe ON pr.employee_id = pe.employee_id
  JOIN integration.employee ie ON pe.employee_code = ie.employee_code
  JOIN public.payroll_period pp ON pr.payroll_period_id = pp.payroll_period_id
  JOIN integration.payroll_period ipp ON pp.period_code = ipp.code
  LEFT JOIN public.employee_bank_account eba ON pr.bank_account_id = eba.bank_account_id
  LEFT JOIN integration.bank_account iba ON ie.employee_id = iba.employee_id 
    AND eba.account_number = iba.account_number
  ON CONFLICT (period_id, employee_id) DO UPDATE SET
    gross_amount = EXCLUDED.gross_amount,
    total_deductions = EXCLUDED.total_deductions,
    payment_status = EXCLUDED.payment_status,
    payment_ref = EXCLUDED.payment_ref,
    paid_at = EXCLUDED.paid_at;

  -- Map payslip lines (FIXED: Handle line_type_lookup_id)
  INSERT INTO integration.payrun_line (
    line_id, payrun_id, line_type_lookup_id, source_table,
    source_id, description, quantity, rate, amount, created_at
  )
  SELECT 
    gen_random_uuid(),
    ipr.payrun_id,
    -- Map payroll_lookup to integration.lookup, fallback to generic type
    COALESCE(
      (SELECT il.lookup_id 
       FROM integration.lookup il
       JOIN public.payroll_lookup pl ON il.code = pl.code AND il.type = pl.lookup_type
       WHERE pl.lookup_id = psl.line_type_lookup_id 
       LIMIT 1),
      -- Fallback: Try to match by name/description
      (SELECT lookup_id FROM integration.lookup 
       WHERE type = 'PAYSLIP_LINE' 
       AND (code ILIKE '%' || psl.description || '%' OR name ILIKE '%' || psl.description || '%')
       LIMIT 1),
      -- Final fallback: Use ALLOWANCE
      (SELECT lookup_id FROM integration.lookup WHERE type = 'PAYSLIP_LINE' AND code = 'ALLOWANCE')
    ),
    psl.reference_table,
    psl.reference_id,
    psl.description,
    psl.quantity,
    psl.rate,
    psl.amount,
    psl.created_at
  FROM public.payslip_line psl
  JOIN public.payrun pr ON psl.payrun_id = pr.payrun_id
  JOIN public.payroll_employee pe ON pr.employee_id = pe.employee_id
  JOIN integration.employee ie ON pe.employee_code = ie.employee_code
  JOIN public.payroll_period pp ON pr.payroll_period_id = pp.payroll_period_id
  JOIN integration.payroll_period ipp ON pp.period_code = ipp.code
  JOIN integration.payrun ipr ON ipp.period_id = ipr.period_id AND ie.employee_id = ipr.employee_id
  WHERE NOT EXISTS (
    SELECT 1 FROM integration.payrun_line iprl
    WHERE iprl.payrun_id = ipr.payrun_id
    AND iprl.source_table = psl.reference_table
    AND iprl.source_id = psl.reference_id
  );

  INSERT INTO integration.sync_log (sync_id, source, target_table, record_count, status)
  VALUES (gen_random_uuid(), 'PAYROLL_DB', 'payrun', 
          (SELECT COUNT(*) FROM integration.payrun), 'SUCCESS');
END;
$$ LANGUAGE plpgsql;

-- ================================================
-- 4. UPDATE MASTER ETL FUNCTION
-- ================================================
CREATE OR REPLACE FUNCTION integration.run_full_etl()
RETURNS TABLE(step text, status text, message text, duration interval) AS $$
DECLARE
  v_start_time timestamptz;
  v_end_time timestamptz;
BEGIN
  -- Step 0: Sync payroll lookups first
  v_start_time := clock_timestamp();
  BEGIN
    PERFORM integration.sync_payroll_lookups();
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Sync Payroll Lookups'::text, 'SUCCESS'::text, 
      'Synced successfully'::text, (v_end_time - v_start_time)::interval;
  EXCEPTION WHEN OTHERS THEN
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Sync Payroll Lookups'::text, 'FAILED'::text, 
      SQLERRM, (v_end_time - v_start_time)::interval;
  END;

  -- Step 1: Banks
  v_start_time := clock_timestamp();
  BEGIN
    PERFORM integration.map_banks();
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Banks'::text, 'SUCCESS'::text, 'Mapped successfully'::text, (v_end_time - v_start_time)::interval;
  EXCEPTION WHEN OTHERS THEN
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Banks'::text, 'FAILED'::text, SQLERRM, (v_end_time - v_start_time)::interval;
  END;

  -- Step 2: Employees
  v_start_time := clock_timestamp();
  BEGIN
    PERFORM integration.map_employees();
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Employees'::text, 'SUCCESS'::text, 'Mapped successfully'::text, (v_end_time - v_start_time)::interval;
  EXCEPTION WHEN OTHERS THEN
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Employees'::text, 'FAILED'::text, SQLERRM, (v_end_time - v_start_time)::interval;
  END;

  -- Step 3: Organizations
  v_start_time := clock_timestamp();
  BEGIN
    PERFORM integration.map_organizations();
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Organizations'::text, 'SUCCESS'::text, 'Mapped successfully'::text, (v_end_time - v_start_time)::interval;
  EXCEPTION WHEN OTHERS THEN
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Organizations'::text, 'FAILED'::text, SQLERRM, (v_end_time - v_start_time)::interval;
  END;

  -- Step 4: Positions
  v_start_time := clock_timestamp();
  BEGIN
    PERFORM integration.map_positions();
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Positions'::text, 'SUCCESS'::text, 'Mapped successfully'::text, (v_end_time - v_start_time)::interval;
  EXCEPTION WHEN OTHERS THEN
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Positions'::text, 'FAILED'::text, SQLERRM, (v_end_time - v_start_time)::interval;
  END;

  -- Step 5: Employee Assignments
  v_start_time := clock_timestamp();
  BEGIN
    PERFORM integration.map_employee_assignments();
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Employee Assignments'::text, 'SUCCESS'::text, 'Mapped successfully'::text, (v_end_time - v_start_time)::interval;
  EXCEPTION WHEN OTHERS THEN
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Employee Assignments'::text, 'FAILED'::text, SQLERRM, (v_end_time - v_start_time)::interval;
  END;

  -- Step 6: Compensation
  v_start_time := clock_timestamp();
  BEGIN
    PERFORM integration.map_compensation();
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Compensation'::text, 'SUCCESS'::text, 'Mapped successfully'::text, (v_end_time - v_start_time)::interval;
  EXCEPTION WHEN OTHERS THEN
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Compensation'::text, 'FAILED'::text, SQLERRM, (v_end_time - v_start_time)::interval;
  END;

  -- Step 7: Time Entries
  v_start_time := clock_timestamp();
  BEGIN
    PERFORM integration.map_time_entries();
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Time Entries'::text, 'SUCCESS'::text, 'Mapped successfully'::text, (v_end_time - v_start_time)::interval;
  EXCEPTION WHEN OTHERS THEN
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Time Entries'::text, 'FAILED'::text, SQLERRM, (v_end_time - v_start_time)::interval;
  END;

  -- Step 8: Tax & Insurance Rates
  v_start_time := clock_timestamp();
  BEGIN
    PERFORM integration.map_tax_insurance_rates();
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Tax & Insurance Rates'::text, 'SUCCESS'::text, 'Mapped successfully'::text, (v_end_time - v_start_time)::interval;
  EXCEPTION WHEN OTHERS THEN
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Tax & Insurance Rates'::text, 'FAILED'::text, SQLERRM, (v_end_time - v_start_time)::interval;
  END;

  -- Step 9: Holidays
  v_start_time := clock_timestamp();
  BEGIN
    PERFORM integration.map_holidays();
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Holidays'::text, 'SUCCESS'::text, 'Mapped successfully'::text, (v_end_time - v_start_time)::interval;
  EXCEPTION WHEN OTHERS THEN
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Holidays'::text, 'FAILED'::text, SQLERRM, (v_end_time - v_start_time)::interval;
  END;

  -- Step 10: Benefits
  v_start_time := clock_timestamp();
  BEGIN
    PERFORM integration.map_benefits();
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Benefits'::text, 'SUCCESS'::text, 'Mapped successfully'::text, (v_end_time - v_start_time)::interval;
  EXCEPTION WHEN OTHERS THEN
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Benefits'::text, 'FAILED'::text, SQLERRM, (v_end_time - v_start_time)::interval;
  END;

  -- Step 11: Bank Accounts
  v_start_time := clock_timestamp();
  BEGIN
    PERFORM integration.map_bank_accounts();
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Bank Accounts'::text, 'SUCCESS'::text, 'Mapped successfully'::text, (v_end_time - v_start_time)::interval;
  EXCEPTION WHEN OTHERS THEN
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Bank Accounts'::text, 'FAILED'::text, SQLERRM, (v_end_time - v_start_time)::interval;
  END;

  -- Step 12: Payroll Data
  v_start_time := clock_timestamp();
  BEGIN
    PERFORM integration.map_payroll_data();
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Payroll Data'::text, 'SUCCESS'::text, 'Mapped successfully'::text, (v_end_time - v_start_time)::interval;
  EXCEPTION WHEN OTHERS THEN
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'Payroll Data'::text, 'FAILED'::text, SQLERRM, (v_end_time - v_start_time)::interval;
  END;

  -- Step 13: User Accounts
  v_start_time := clock_timestamp();
  BEGIN
    PERFORM integration.map_user_accounts();
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'User Accounts'::text, 'SUCCESS'::text, 'Mapped successfully'::text, (v_end_time - v_start_time)::interval;
  EXCEPTION WHEN OTHERS THEN
    v_end_time := clock_timestamp();
    RETURN QUERY SELECT 'User Accounts'::text, 'FAILED'::text, SQLERRM, (v_end_time - v_start_time)::interval;
  END;

  RETURN QUERY SELECT '=== ETL COMPLETE ==='::text, 'INFO'::text, 'Total steps: 14'::text, NULL::interval;
END;
$$ LANGUAGE plpgsql;