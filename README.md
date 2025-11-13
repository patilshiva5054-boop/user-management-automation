# 🧠 User Management Automation (SysOps Challenge)

This project automates user account creation and group assignment on Ubuntu systems.

## ⚙️ Features
- Reads `users.txt` file (format: `user;group1,group2`)
- Creates users, groups, and home directories
- Generates random passwords
- Logs actions and stores credentials securely

## 🚀 Usage
```bash
sudo ./create_users.sh ~/Desktop/users.txt
