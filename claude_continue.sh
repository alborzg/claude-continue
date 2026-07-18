#!/bin/bash

# Claude Continue Scheduler
# Reusable script to send "continue" + Enter to selected Claude agents

LOG_FILE="$HOME/claude_continue_log.txt"

# Known Claude sessions (from our earlier identification)
# Format: "surface_uuid:session_name"
CLAUDE_SESSION_1="99083503-3951-4B9C-91C2-CB3906B1FC49:Agent 1 (Shelves - on_loan)"
CLAUDE_SESSION_2="2EB345EB-2DD2-464B-AA3B-AB8933BE6288:Agent 2 (iOS App - account design)"

# Function to send continue + enter to a surface
send_continue_enter() {
    local surface_uuid="$1"
    local session_name="$2"
    
    echo "Sending 'continue' + Enter to $session_name at $(date)" >> "$LOG_FILE"
    
    # Send the continue command
    if cmux send --surface "$surface_uuid" "continue" >> "$LOG_FILE" 2>&1; then
        # Send Enter key
        if cmux send-key --surface "$surface_uuid" "Enter" >> "$LOG_FILE" 2>&1; then
            echo "✓ Successfully sent 'continue' + Enter to $session_name" >> "$LOG_FILE"
            echo "Sent 'continue' + Enter to $session_name"
            return 0
        else
            echo "✗ Failed to send Enter to $session_name" >> "$LOG_FILE"
            echo "Failed to send Enter to $session_name"
            return 1
        fi
    else
        echo "✗ Failed to send 'continue' to $session_name" >> "$LOG_FILE"
        echo "Failed to send 'continue' to $session_name"
        return 1
    fi
}

# Function to schedule the continue command
schedule_continue() {
    local schedule_time="$1"
    shift
    local selected_sessions=("$@")
    
    # Create a temporary script for the at job
    local temp_script="/tmp/claude_continue_$(date +%s).sh"
    
    cat > "$temp_script" << 'EOF'
#!/bin/bash
LOG_FILE="$HOME/claude_continue_log.txt"

echo "=== Claude Continue Execution - $(date) ===" >> "$LOG_FILE"

# Function to send continue + enter to a surface
send_continue_enter() {
    local surface_uuid="$1"
    local session_name="$2"
    
    echo "Sending 'continue' + Enter to $session_name at $(date)" >> "$LOG_FILE"
    
    # Send the continue command
    if cmux send --surface "$surface_uuid" "continue" >> "$LOG_FILE" 2>&1; then
        # Send Enter key
        if cmux send-key --surface "$surface_uuid" "Enter" >> "$LOG_FILE" 2>&1; then
            echo "✓ Successfully sent 'continue' + Enter to $session_name" >> "$LOG_FILE"
            return 0
        else
            echo "✗ Failed to send Enter to $session_name" >> "$LOG_FILE"
            return 1
        fi
    else
        echo "✗ Failed to send 'continue' to $session_name" >> "$LOG_FILE"
        return 1
    fi
}

# Main execution
EOF

    # Add the selected sessions to the temp script
    for session in "${selected_sessions[@]}"; do
        local surface_uuid=$(echo "$session" | cut -d: -f1)
        local session_name=$(echo "$session" | cut -d: -f2-)
        echo "send_continue_enter "$surface_uuid" "$session_name"" >> "$temp_script"
        echo "sleep 1" >> "$temp_script"  # Small delay between sessions
    done

    # Finish the temp script
    cat >> "$temp_script" << 'EOF'

echo "All continue commands sent at $(date)" >> "$LOG_FILE"
EOF

    chmod +x "$temp_script"
    
    # Schedule the job
    echo "$temp_script" | at "$schedule_time"
    
    echo "Scheduled 'continue' + Enter for ${#selected_sessions[@]} session(s) at $schedule_time"
    echo "Job details logged to: $LOG_FILE"
}

# Main interactive flow
clear
echo "🤖 Claude Continue Scheduler"
echo "================================"
echo ""
echo "Available Claude Agent Sessions:"
echo "--------------------------------"
echo "1. Agent 1 (Shelves - on_loan)"
echo "2. Agent 2 (iOS App - account design)"
echo ""

# Step 1: Let user select sessions
read -p "Enter session numbers to continue (comma-separated, e.g., 1,2): " selected_nums

# Validate input
if [[ ! "$selected_nums" =~ ^[0-9,]+$ ]]; then
    echo "Invalid input. Please enter numbers separated by commas."
    exit 1
fi

# Convert to array
IFS=',' read -ra selected_array <<< "$selected_nums"

# Step 2: Get schedule time
read -p "Enter time to run (format: HH:MM or 'now' for immediate): " schedule_time

# Validate time format
if [ "$schedule_time" != "now" ] && [[ ! "$schedule_time" =~ ^([01]?[0-9]|2[0-3]):[0-5][0-9]$ ]]; then
    echo "Invalid time format. Please use HH:MM or 'now'."
    exit 1
fi

# Step 3: Build selected sessions array
selected_sessions=()
for num in "${selected_array[@]}"; do
    case "$num" in
        1) selected_sessions+=("$CLAUDE_SESSION_1") ;;
        2) selected_sessions+=("$CLAUDE_SESSION_2") ;;
        *) echo "Invalid session number: $num"; exit 1 ;;
    esac
done

echo ""
echo "Summary:"
echo "--------"
for session in "${selected_sessions[@]}"; do
    session_name=$(echo "$session" | cut -d: -f2-)
    echo "• $session_name"
done
echo "Scheduled for: $schedule_time"
echo ""

read -p "Confirm? (y/n): " confirm
if [ "$confirm" != "y" ]; then
    echo "Cancelled."
    exit 0
fi

# Step 4: Execute or schedule
if [ "$schedule_time" = "now" ]; then
    # Run immediately
    echo "Running now..."
    
    for session in "${selected_sessions[@]}"; do
        surface_uuid=$(echo "$session" | cut -d: -f1)
        session_name=$(echo "$session" | cut -d: -f2-)
        send_continue_enter "$surface_uuid" "$session_name"
        sleep 1
    done
else
    # Schedule for later
    schedule_continue "$schedule_time" "${selected_sessions[@]}"
fi

echo "Done!"
