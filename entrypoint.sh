#!/bin/bash
set -e

DB_DIR="/home/simplex/.simplex"
DB_FILE="$DB_DIR/simplex_v1_chat.db"
USER_NAME="${SIMPLEX_USER:-SimplexBot}"
PORT=5225

# Check if database already exists (user already created)
if [ -f "$DB_FILE" ]; then
    echo "Database exists, starting in API mode..."
else
    # First run: need to create user profile using expect
    echo "First run detected. Creating user profile: $USER_NAME"

    # Run expect script to create user interactively
    /usr/local/bin/init-user.exp "$USER_NAME" || true

    # Verify user was created
    if [ ! -f "$DB_FILE" ]; then
        echo "Warning: Database file not found, but continuing..."
    else
        echo "User profile created successfully!"
    fi
fi

# Build command args
ARGS=("$@")

# Add SMP server if configured
if [ -n "$SMP_SERVER" ]; then
    echo "Using SMP server: $SMP_SERVER"
    ARGS+=("-s" "$SMP_SERVER")
fi

echo "Starting HTTP API wrapper on port 5226..."
python3 /usr/local/bin/http-api.py &

echo "Starting SimpleX CLI in API mode on port $PORT (localhost only; http-api.py on 5226 is the network API)..."
exec simplex-chat "${ARGS[@]}"
