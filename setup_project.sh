#!/bin/bash

# --- 1. CHECK INPUT ---
# The user must provide a GitHub username when running the script.
if [ -z "$1" ]; then
    echo "Error: You must provide a GitHub username."
    echo "Usage: ./setup_project.sh <github_username>"
    exit 1
fi

USER_NAME=$1
# This is the folder name required by the instructions
PROJECT_DIR="attendance_tracker_${USER_NAME}"

# --- 2. SETUP THE TRAP (Process Management) ---
# If someone presses Ctrl+C, this function runs to clean up the mess.
cleanup() {
    echo -e "\n\nProcess interrupted! Cleaning up..."
    if [ -d "$PROJECT_DIR" ]; then
        # Zip the incomplete folder into a file
        tar -czf "${PROJECT_DIR}_archive.tar.gz" "$PROJECT_DIR"
        # Delete the folder
        rm -rf "$PROJECT_DIR"
        echo "Backup created: ${PROJECT_DIR}_archive.tar.gz"
        echo "Incomplete directory removed."
    fi
    exit 1
}
# 'trap' watches for the SIGINT signal (Ctrl+C)
trap cleanup SIGINT

# --- 3. CREATE DIRECTORY ARCHITECTURE ---
echo "Creating project structure for user: $USER_NAME"

# Create the main folder and the subfolders (Helpers and reports)
mkdir -p "$PROJECT_DIR/Helpers"
mkdir -p "$PROJECT_DIR/reports"

# Copy the 4 files we made earlier into their new homes
# We use "|| exit 1" to stop if a file is missing
cp attendance_checker.py "$PROJECT_DIR/" || exit 1
cp assets.csv "$PROJECT_DIR/Helpers/" || exit 1
cp config.json "$PROJECT_DIR/Helpers/" || exit 1
cp reports.log "$PROJECT_DIR/reports/" || exit 1

echo "Files copied successfully."

# --- 4. ENVIRONMENT CHECK ---
echo "Checking system requirements..."
# Check if python3 command exists
if command -v python3 &> /dev/null; then
    echo "Success: Python 3 is installed."
else
    echo "Warning: Python 3 is NOT installed."
fi

# --- 5. DYNAMIC CONFIGURATION ---
# Ask the user if they want to change the settings
echo "Do you want to update the configuration thresholds? (y/n)"
read -r response

if [[ "$response" == "y" || "$response" == "Y" ]]; then
    # Ask for new numbers
    read -p "Enter new Warning threshold (e.g., 70): " new_warn
    read -p "Enter new Failure threshold (e.g., 40): " new_fail
    
    # Use 'sed' to find the old number in the json file and swap it
    sed -i "s/\"warning\": [0-9]*/\"warning\": $new_warn/" "$PROJECT_DIR/Helpers/config.json"
    sed -i "s/\"failure\": [0-9]*/\"failure\": $new_fail/" "$PROJECT_DIR/Helpers/config.json"
    
    echo "Configuration updated."
fi

echo "Setup complete! Your new project folder is: $PROJECT_DIR"
