-- Fix: Delete auth.user when public.users row is deleted
-- Updated version that grants necessary permissions

-- First, grant the function permission to delete from auth.users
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

