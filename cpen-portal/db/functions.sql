CREATE OR REPLACE FUNCTION get_outstanding_fees_json()
RETURNS json AS $$
DECLARE
    result json;
BEGIN
    SELECT json_agg(t) INTO result
    FROM (
        SELECT
            s.student_id,
            s.index_number,
            s.full_name,
            COALESCE(s.total_fee_due, 0) AS total_billed,
            COALESCE(SUM(fp.amount_paid), 0) AS total_paid,
            (COALESCE(s.total_fee_due, 0) - COALESCE(SUM(fp.amount_paid), 0)) AS outstanding_balance
        FROM students s
        LEFT JOIN fee_payments fp ON s.student_id = fp.student_id
        GROUP BY s.student_id, s.index_number, s.full_name, s.total_fee_due
    ) t;

    RETURN result;
END;
$$ LANGUAGE plpgsql;
