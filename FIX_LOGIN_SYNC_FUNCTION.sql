-- ============================================================================
-- FIX LOGIN - Create function to sync user IDs when auth.users and public.users mismatch
-- ============================================================================

-- Drop existing function if it exists
DROP FUNCTION IF EXISTS sync_user_id_by_email(text, uuid);

-- Create function that runs with security definer (bypasses RLS)
CREATE OR REPLACE FUNCTION sync_user_id_by_email(
    user_email text,
    new_user_id uuid
)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER -- This allows it to bypass RLS
AS $$
DECLARE
    old_user_record record;
    result json;
BEGIN
    -- Find the existing user record by email
    SELECT * INTO old_user_record
    FROM public.users
    WHERE email = user_email
    LIMIT 1;

    -- If no record found, return not found
    IF old_user_record IS NULL THEN
        RETURN json_build_object(
            'success', false,
            'message', 'No user found with email: ' || user_email
        );
    END IF;

    -- If IDs already match, no sync needed
    IF old_user_record.id = new_user_id THEN
        RETURN json_build_object(
            'success', true,
            'message', 'IDs already match, no sync needed',
            'user_id', new_user_id
        );
    END IF;

    -- Delete the old record
    DELETE FROM public.users
    WHERE id = old_user_record.id;

    -- Insert new record with correct ID but same data
    INSERT INTO public.users (
        id, email, full_name, subscription_status, is_trial_used,
        total_ai_requests, daily_ai_requests, notification_enabled,
        dark_mode_enabled, onboarding_completed, onboarding_step,
        referral_code, referral_count, created_at, updated_at
    ) VALUES (
        new_user_id,
        old_user_record.email,
        old_user_record.full_name,
        old_user_record.subscription_status,
        old_user_record.is_trial_used,
        old_user_record.total_ai_requests,
        old_user_record.daily_ai_requests,
        old_user_record.notification_enabled,
        old_user_record.dark_mode_enabled,
        old_user_record.onboarding_completed,
        old_user_record.onboarding_step,
        old_user_record.referral_code,
        old_user_record.referral_count,
        old_user_record.created_at,
        NOW()
    );

    RETURN json_build_object(
        'success', true,
        'message', 'Successfully synced user ID from ' || old_user_record.id || ' to ' || new_user_id,
        'old_id', old_user_record.id,
        'new_id', new_user_id
    );
END;
$$;

-- Grant execute permission to authenticated users
GRANT EXECUTE ON FUNCTION sync_user_id_by_email(text, uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION sync_user_id_by_email(text, uuid) TO anon;

-- Test the function with paupaumuan@gmail.com
SELECT '🧪 Testing sync function with paupaumuan@gmail.com:' as step;

SELECT sync_user_id_by_email(
    'paupaumuan@gmail.com',
    (SELECT id FROM auth.users WHERE email = 'paupaumuan@gmail.com')
);

-- Verify the sync worked
SELECT '' as step;
SELECT '✅ Verification - IDs should now match:' as step;

SELECT
    au.id as auth_id,
    pu.id as public_id,
    au.email,
    CASE
        WHEN au.id = pu.id THEN '✅ SYNCED!'
        ELSE '❌ Still mismatched'
    END as status
FROM auth.users au
LEFT JOIN public.users pu ON au.email = pu.email
WHERE au.email = 'paupaumuan@gmail.com';

SELECT '✅ FUNCTION CREATED - Now update Swift code to use this function' as result;
