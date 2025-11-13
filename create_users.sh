#!/bin/bash
# ================================================
# Script Name: create_users.sh
# Purpose: Automate user creation and group assignment.
# Author: SysOps Team
# ================================================

INPUT_FILE=$1
LOG_FILE="/var/log/user_management.log"
PASS_FILE="/var/secure/user_passwords.txt"

# Ensure script is run as root
if [[ $EUID -ne 0 ]]; then
  echo "❌ This script must be run as root."
  exit 1
fi

# Ensure input file is provided
if [[ -z "$INPUT_FILE" ]]; then
  echo "Usage: $0 <user_file>"
  exit 1
fi

# Ensure log and password files exist with correct permissions
mkdir -p /var/secure
touch "$LOG_FILE" "$PASS_FILE"
chmod 600 "$LOG_FILE" "$PASS_FILE"

log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

# Read file line by line
while IFS= read -r line || [[ -n "$line" ]]; do
  # Skip comments and empty lines
  [[ "$line" =~ ^#.*$ || -z "$line" ]] && continue

  # Remove spaces
  clean_line=$(echo "$line" | tr -d '[:space:]')

  # Split user and groups
  username=$(echo "$clean_line" | cut -d';' -f1)
  groups=$(echo "$clean_line" | cut -d';' -f2)

  # Create groups if needed
  IFS=',' read -ra grp_array <<< "$groups"
  for g in "${grp_array[@]}"; do
    if ! getent group "$g" > /dev/null; then
      groupadd "$g"
      log "Created group: $g"
    fi
  done

  # Check if user already exists
  if id "$username" &>/dev/null; then
    log "User '$username' already exists. Skipping..."
    continue
  fi

  # Create user with home directory
  useradd -m -s /bin/bash -G "$groups" "$username"
  if [[ $? -ne 0 ]]; then
    log "❌ Failed to create user: $username"
    continue
  fi

  # Set correct home directory permissions
  chmod 700 /home/"$username"
  chown "$username":"$username" /home/"$username"

  # Generate random password
  password=$(openssl rand -base64 12)

  # Set user password
  echo "${username}:${password}" | chpasswd

  # Save credentials securely
  echo "${username}:${password}" >> "$PASS_FILE"

  log "✅ Created user '$username' with groups: $groups"
done < "$INPUT_FILE"

log "All user operations completed successfully."
