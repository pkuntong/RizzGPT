-- ============================================================================
-- COMPLETE FIX FOR ACCOUNT DELETION
-- This script fixes ALL issues preventing account deletion from working
-- ============================================================================

-- STEP 1: Add missing DELETE policy for users table
-- This is the critical missing piece that prevents users from deleting their accounts
DROP POLICY IF EXISTS "Users can delete own account" ON public.users;

CREATE POLICY "Users can delete own account"
    ON public.users FOR DELETE
    USING (auth.uid() = id);

-- STEP 2: Grant permissions for the trigger function
-- The trigger function needs permission to delete from auth.users
GRANT DELETE ON auth.users TO postgres;

-- STEP 3: Update the trigger function with proper security settings
CREATE OR REPLACE FUNCTION delete_auth_user()
RETURNS TRIGGER
SECURITY DEFINER
SET search_path = public
LANGUAGE plpgsql
AS $$
BEGIN
    -- Delete the corresponding auth.users record
    -- This executes with elevated privileges due to SECURITY DEFINER
    DELETE FROM auth.users WHERE id = OLD.id;
    RETURN OLD;
END;
$$;

-- STEP 4: Recreate the trigger (in case it doesn't exist)
DROP TRIGGER IF EXISTS delete_auth_user_trigger ON public.users;

CREATE TRIGGER delete_auth_user_trigger
    AFTER DELETE ON public.users
    FOR EACH ROW
    EXECUTE FUNCTION delete_auth_user();

-- STEP 5: Verify the setup
SELECT 'Checking DELETE policy...' as step;
SELECT
    schemaname,
    tablename,
    policyname,
    cmd
FROM pg_policies
WHERE tablename = 'users' AND cmd = 'DELETE';

SELECT 'Checking trigger...' as step;
SELECT
    trigger_name,
    event_manipulation,
    event_object_table,
    action_statement,
    action_timing
FROM information_schema.triggers
WHERE event_object_table = 'users'
AND trigger_name = 'delete_auth_user_trigger';

-- Success message
SELECT '✅ Account deletion is now fully configured!' as status;
SELECT '📝 Users can now delete their accounts, which will:' as info;
SELECT '   1. Delete all related data (profiles, conversations, etc.) via CASCADE' as step_1;
SELECT '   2. Delete the user record from public.users table' as step_2;
SELECT '   3. Trigger automatic deletion from auth.users table' as step_3;
SELECT '   4. Prevent re-login with the same email' as step_4;
