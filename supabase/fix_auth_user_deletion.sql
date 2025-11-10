-- Fix: Delete auth.user when public.users row is deleted
-- This ensures complete account deletion including authentication

-- First, grant necessary permissions
GRANT DELETE ON auth.users TO postgres;

-- Create or replace the function to delete from auth.users
CREATE OR REPLACE FUNCTION delete_auth_user()
RETURNS TRIGGER 
SECURITY DEFINER
SET search_path = public
LANGUAGE plpgsql
AS $$
BEGIN
    -- Delete the corresponding auth.users record
    -- This requires SECURITY DEFINER to bypass RLS on auth.users
    DELETE FROM auth.users WHERE id = OLD.id;
    RETURN OLD;
END;
$$;

-- Drop existing trigger if it exists
DROP TRIGGER IF EXISTS delete_auth_user_trigger ON public.users;

-- Create trigger to fire AFTER a user is deleted from public.users
CREATE TRIGGER delete_auth_user_trigger
    AFTER DELETE ON public.users
    FOR EACH ROW
    EXECUTE FUNCTION delete_auth_user();

-- Verify the trigger was created
SELECT 
    trigger_name, 
    event_manipulation, 
    event_object_table, 
    action_statement,
    action_timing
FROM information_schema.triggers
WHERE event_object_table = 'users'
AND trigger_name = 'delete_auth_user_trigger';

