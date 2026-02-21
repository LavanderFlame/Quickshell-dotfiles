#!/bin/bash

# record-screen.sh - Handle screen recording with slurp and wf-recorder

ACTION="$1"
STATE_FILE="/tmp/wf-recorder.pid"
OUTPUT_DIR="$HOME/Videos/Recordings"

# Create output directory if it doesn't exist
mkdir -p "$OUTPUT_DIR"

case "$ACTION" in
    start)
        # Check if already recording
        if [ -f "$STATE_FILE" ]; then
            echo "Already recording"
            exit 1
        fi
        
        # Get geometry from slurp
        GEOMETRY=$(slurp 2>/dev/null)
        
        # Check if user cancelled slurp
        if [ -z "$GEOMETRY" ]; then
            echo "Selection cancelled"
            exit 1
        fi
        
        # Generate filename with timestamp
        FILENAME="recording-$(date +%Y%m%d-%H%M%S).mp4"
        OUTPUT_PATH="$OUTPUT_DIR/$FILENAME"
        
# Start recording in background
wf-recorder -g "$GEOMETRY" -f "$OUTPUT_PATH" --audio >/dev/null 2>&1 &

# Save PID and output path
echo $! > "$STATE_FILE"
echo "$OUTPUT_PATH" > "/tmp/wf-recorder.path"

echo "Recording started: $OUTPUT_PATH"
        ;;
        
    stop)
        # Check if recording
        if [ ! -f "$STATE_FILE" ]; then
            echo "Not recording"
            exit 1
        fi
        
        # Get PID and kill process
        PID=$(cat "$STATE_FILE")
        kill -INT "$PID" 2>/dev/null
        
        # Get output path
        OUTPUT_PATH=$(cat "/tmp/wf-recorder.path" 2>/dev/null)
        
        # Clean up
        rm -f "$STATE_FILE" "/tmp/wf-recorder.path"
        
        echo "Recording stopped: $OUTPUT_PATH"
        ;;
        
    status)
        # Check if recording
        if [ -f "$STATE_FILE" ]; then
            PID=$(cat "$STATE_FILE")
            if kill -0 "$PID" 2>/dev/null; then
                echo "recording"
                exit 0
            else
                # Process died, clean up
                rm -f "$STATE_FILE" "/tmp/wf-recorder.path"
                echo "not_recording"
                exit 1
            fi
        else
            echo "not_recording"
            exit 1
        fi
        ;;
        
    *)
        echo "Usage: $0 {start|stop|status}"
        exit 1
        ;;
esac
