#!/bin/sh
# Load .env from repo root and write Secrets.xcconfig for the iOS app.
# Run from Xcode; SRCROOT = apps/ios.

ENV_FILE="${SRCROOT}/../../.env"
XCCONFIG="${SRCROOT}/Secrets.xcconfig"

get_var() {
    key="$1"
    if [ -f "$ENV_FILE" ]; then
        grep -E "^${key}=" "$ENV_FILE" | cut -d '=' -f2- | sed 's/^["'\'' ]*//;s/["'\'' ]*$//' | tr -d '\r'
    fi
}

# Quote values for xcconfig (handles URLs and spaces)
v_groq=$(get_var GROQ_API_KEY)
v_supabase_url=$(get_var SUPABASE_URL)
v_supabase_anon=$(get_var SUPABASE_ANON_KEY)
v_revenuecat=$(get_var REVENUECAT_API_KEY)

{
    echo "// Generated from .env — do not commit. Add Secrets.xcconfig to .gitignore."
    echo "GROQ_API_KEY = \"$v_groq\""
    echo "SUPABASE_URL = \"$v_supabase_url\""
    echo "SUPABASE_ANON_KEY = \"$v_supabase_anon\""
    echo "REVENUECAT_API_KEY = \"$v_revenuecat\""
} > "$XCCONFIG"
