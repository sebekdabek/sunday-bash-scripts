: '
  Author: Sebastian Dabek
  Date: January 8th 2026
  Description: Simple bash program to organize my photographs

  '

#!/bin/bash

# --- Function Handling File Conflicts ---
move_with_conflict_resolution() {
    local source_file="$1"
    local dest_folder="$2"
    local base_name=$(basename "$source_file")
    local dest_path="$dest_folder/$base_name"

    # Check if the destination file already exists
    if [[ -f "$dest_path" ]]; then
        echo ""
        echo "⚠️ Conflict detected for: $base_name"
        read -p "Overwrite (O), Keep Both and rename (K), or Skip (S)? [o/k/s]: " choice < /dev/tty

        case "$choice" in
            [Oo]* ) # Overwrite
                echo "-> Overwriting $base_name..."
                mv "$source_file" "$dest_folder"
                ;;
            [Kk]* ) # Keep Both (Rename)
                counter=1
                # Loop to find a unique name (e.g., image-1.jpg, image-2.jpg)
                while [[ -f "$dest_folder/${base_name%.*}-$counter.${base_name##*.}" ]]; do
                    counter=$((counter + 1))
                done
                new_name="${base_name%.*}-$counter.${base_name##*.}"
                echo "-> Renaming $base_name to $new_name and moving."
                mv "$source_file" "$dest_folder/$new_name"
                ;;
            [Ss]* ) # Skip
                echo "-> Skipping $base_name."
                ;;
            * ) # Default if input is unrecognized
                echo "Invalid choice. Skipping $base_name."
                ;;
        esac
    else
        # No conflict, just move the file
        mv "$source_file" "$dest_folder"
    fi
}
# --- End of Handling File Conflicts ---

# --- Main Program Logic ---

RAW_FOLDER="RAW folder"
JPG_FOLDER="JPG folder"

echo "Starting file organization..."
mkdir -p "$RAW_FOLDER"
mkdir -p "$JPG_FOLDER"

# Move RAWs
echo "---"
echo "Moving RAW files (NEF/RAW)..."
shopt -s nocaseglob

# Now we use 'find' to simply list the files, and 'while read' to loop through them
find . -maxdepth 1 -type f \( -iname "*.nef" -o -iname "*.raw" \) -print0 | while IFS= read -r -d $'\0' file; do
    move_with_conflict_resolution "$file" "$RAW_FOLDER"
done
shopt -u nocaseglob

# Move JPGs and JPEGs
echo "---"
echo "Moving JPG files (JPG/JPEG)..."
shopt -s nocaseglob
find . -maxdepth 1 -type f \( -iname "*.jpg" -o -iname "*.jpeg" \) -print0 | while IFS= read -r -d $'\0' file; do
    move_with_conflict_resolution "$file" "$JPG_FOLDER"
done
shopt -u nocaseglob

echo "---"
echo "File organization complete!"

# --- End of Main Program Logic ---
