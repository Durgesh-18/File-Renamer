#!/bin/bash

# -----------------------------------------------------------------------------
# BCS515C - UNIX System Programming Assignment
# File Renamer
# A tool to batch-rename multiple files in a directory based on a pattern.
# -----------------------------------------------------------------------------

# --- Welcome Message and Instructions ---
echo "--- 📂 Batch File Renamer ---"
echo "This script will rename files in a specified directory."
echo

# --- Get Target Directory ---
# Prompt the user to enter the path to the directory they want to modify.
read -p "Enter the full path to the directory: " target_dir

# --- Validate Directory ---
# Check if the entered path is a valid, existing directory. If not, exit.
if [ ! -d "$target_dir" ]; then
    echo "❌ Error: Directory '$target_dir' not found."
    exit 1
fi

# --- Change to the Target Directory ---
# This makes file operations simpler as we don't have to prepend the path to every filename.
# The '|| exit' part ensures the script stops if it fails to change directory.
cd "$target_dir" || exit

# --- Display Renaming Options Menu ---
echo
echo "You are now in: $(pwd)"
echo "-------------------------------------"
echo "Select a renaming operation:"
echo "  1. Replace spaces with underscores (_)"
echo "  2. Add a filename prefix (e.g., file.txt -> project_file.txt)"
echo "  3. Add a filename suffix (e.g., file.txt -> file_v2.txt)"
echo "  8. Convert filenames to lowercase"
echo "  5. Replace a custom string in filenames"
echo "-------------------------------------"
read -p "Enter your choice [1-5]: " choice
echo

# Counter for tracking how many files were changed.
renamed_count=0

# --- Process User's Choice ---
case $choice in
    1)
        # --- Option 1: Replace Spaces with Underscores ---
        echo "Renaming files: replacing spaces with underscores..."
        # Loop through every item in the current directory.
        for file in *; do
            # Check if the item is a file and if its name contains a space.
            if [[ -f "$file" && "$file" == *" "* ]]; then
                # Use Bash's string replacement feature to replace all spaces with underscores.
                new_name="${file// /_}"
                # Rename the file, using -v (verbose) to print the action.
                mv -v "$file" "$new_name"
                ((renamed_count++))
            fi
        done
        ;;

    2)
        # --- Option 2: Add a Prefix ---
        read -p "Enter the prefix to add: " prefix
        echo "Adding prefix '$prefix' to all files..."
        for file in *; do
            if [ -f "$file" ]; then
                mv -v "$file" "${prefix}${file}"
                ((renamed_count++))
            fi
        done
        ;;

    3)
        # --- Option 3: Add a Suffix ---
        read -p "Enter suffix to add (before the extension): " suffix
        echo "Adding suffix '$suffix' to all files..."
        for file in *; do
            if [ -f "$file" ]; then
                # Separate the filename from its extension.
                base="${file%.*}"
                ext="${file##*.}"
                # Handle files that have no extension (e.g., 'README').
                if [ "$base" == "$ext" ]; then
                    mv -v "$file" "${file}${suffix}"
                else
                # For files with an extension (e.g., 'image.jpg').
                    mv -v "$file" "${base}${suffix}.${ext}"
                fi
                ((renamed_count++))
            fi
        done
        ;;

    4)
        # --- Option 4: Convert to Lowercase ---
        echo "Converting filenames to lowercase..."
        for file in *; do
            if [ -f "$file" ]; then
                # Use the 'tr' command to translate all uppercase characters to lowercase.
                new_name=$(echo "$file" | tr '[:upper:]' '[:lower:]')
                # Only rename if the new name is actually different.
                if [ "$file" != "$new_name" ]; then
                    mv -v "$file" "$new_name"
                    ((renamed_count++))
                fi
            fi
        done
        ;;

    5)
        # --- Option 5: Custom String Replacement ---
        read -p "Enter the text to find in filenames: " old_str
        read -p "Enter the text to replace it with: " new_str
        echo "Replacing '$old_str' with '$new_str'..."
        for file in *; do
             # Check if the file is a regular file and contains the string to be replaced.
             if [[ -f "$file" && "$file" == *"$old_str"* ]]; then
                # Use Bash's string replacement.
                new_name="${file//$old_str/$new_str}"
                mv -v "$file" "$new_name"
                ((renamed_count++))
            fi
        done
        ;;

    *)
        # --- Invalid Option ---
        echo "❌ Invalid choice. No files were changed."
        exit 1
        ;;
esac

# --- Final Report ---
echo
echo "✅ Done. $renamed_count files were successfully renamed."
