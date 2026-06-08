#!/bin/bash

# Ensure the script exits if a command fails
set -e

echo "=== Checking and Installing Dependencies ==="
# Detect package manager and install required tools quietly
if [ -x "$(command -v apt-get)" ]; then
    sudo apt-get update -y && sudo apt-get install -y xdotool wget wkhtmltopdf perl libimage-exiftool-perl
elif [ -x "$(command -v pacman)" ]; then
    sudo pacman -Syu --noconfirm xdotool wget wkhtmltopdf perl-image-exiftool
else
    echo "Unsupported package manager. Please install xdotool, wget, wkhtmltopdf, and exiftool manually."
    exit 1
fi

echo "=== Detecting Active Browser URL ==="
# Fetch the active window name
ACTIVE_WINDOW=$(xdotool getwindowfocus getwindowname)

if [[ "$ACTIVE_WINDOW" == *"- Chromium"* ]] || [[ "$ACTIVE_WINDOW" == *"- Google Chrome"* ]] || [[ "$ACTIVE_WINDOW" == *"- Mozilla Firefox"* ]] || [[ "$ACTIVE_WINDOW" == *"- Brave"* ]]; then
    echo "Detected Browser Window: $ACTIVE_WINDOW"
    echo "Bringing browser to focus and pulling URL..."
    
    # Briefly focus the window, send Ctrl+L (focus address bar), Ctrl+C (copy), then return
    xdotool windowactivate $(xdotool getwindowfocus)
    sleep 0.5
    xdotool key ctrl+l
    sleep 0.2
    xdotool key ctrl+c
    sleep 0.2
    
    # Read from the X clipboard
    URL=$(xclip -selection clipboard -o 2>/dev/null || xsel -o --clipboard 2>/dev/null)
else
    echo "Error: No active supported browser (Chrome/Firefox/Brave/Chromium) detected in focus."
    exit 1
fi

if [ -z "$URL" ] || [[ ! "$URL" =~ ^https?:// ]]; then
    echo "Error: Could not retrieve a valid HTTP/HTTPS URL from the clipboard."
    exit 1
fi

echo "Target URL located: $URL"

# Create a clean directory name based on the domain and timestamp
DOMAIN=$(echo "$URL" | awk -F/ '{print $3}')
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
TARGET_DIR="./OSINT_${DOMAIN}_${TIMESTAMP}"
mkdir -p "$TARGET_DIR"

echo "=== Saving Target URL ==="
echo "$URL" > "$TARGET_DIR/target_url.txt"

echo "=== Generating PDF Snapshot ==="
# wkhtmltopdf is lean, but complex JS-heavy sites might need `--javascript-delay 3000`
wkhtmltopdf --quiet "$URL" "$TARGET_DIR/webpage_snapshot.pdf" || echo "Warning: PDF generation had minor issues."

echo "=== Scraping Hyperlinks ==="
HYPERLINK_FILE="$TARGET_DIR/${DOMAIN} - Hyperlinks.txt"
# Download the raw HTML to extract links, then parse them cleanly
wget -qO- "$URL" | grep -oPh 'https?://[^"]+' | sort -u > "$HYPERLINK_FILE"

echo "=== Downloading Page Media ==="
MEDIA_DIR="$TARGET_DIR/media"
mkdir -p "$MEDIA_DIR"
# Download common media types linked on the page
wget -q -P "$MEDIA_DIR" -r -l1 -H -nd -A jpeg,jpg,png,gif,bmp,mp4,mp3,webm,pdf "$URL" || true

echo "=== Extracting Metadata ==="
METADATA_FILE="$TARGET_DIR/Metadata.txt"
echo "OSINT Metadata Report - Generated $(date)" > "$METADATA_FILE"
echo "=========================================" >> "$METADATA_FILE"

# Iterate through files found in the media directory and extract metadata dynamically
find "$MEDIA_DIR" -type f | while read -r file; do
    echo -e "\nFile: $(basename "$file")" >> "$METADATA_FILE"
    echo "-----------------------------------------" >> "$METADATA_FILE"
    exiftool "$file" >> "$METADATA_FILE"
done

echo -e "\n=== OSINT Capture Complete ==="
echo "All files saved to: $TARGET_DIR"