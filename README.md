# 🏦 8086 Bank Management System

A console-based **Bank Management System** developed in **8086 Assembly Language** using **EMU8086**. The project demonstrates the practical implementation of Computer Organization and Assembly Language (COAL) concepts by simulating a banking system with separate **Admin** and **User** modules.

The system performs core banking operations such as account management, secure login, deposits, withdrawals, and report generation while storing records permanently using file handling with DOS interrupts.

---

## 📌 Features

### 👨‍💼 Admin Module

- Create new customer accounts
- Update existing account information
- Delete customer accounts
- Search accounts
- View all accounts
- Generate banking reports
- Display total number of accounts
- Calculate total bank balance
- Display highest account balance

### 👤 User Module

- Secure login using Account Number and PIN
- Check account balance
- Deposit money
- Withdraw money
- Logout securely

---

## 🛠 Technologies Used

- 8086 Assembly Language
- EMU8086
- DOS Interrupt 21h
- File Handling
- Low-Level Programming

---

## 🧠 COAL Concepts Implemented

- CPU Registers
- Memory Management
- Stack Operations
- Procedures
- Loops & Conditional Branching
- DOS Interrupts (INT 21h)
- File Handling
- Buffer Management
- CPU Instruction Execution
- Memory Organization

---

## 📂 Project Structure

```text
8086-bank-management-system/
│
├── src/
│   └── admin.asm
│
├── screenshots/
│   ├── main-menu.png
│   ├── admin-login.png
│   ├── admin-menu.png
│   ├── create-account.png
│   ├── update-account.png
│   ├── delete-account.png
│   ├── view-accounts.png
│   ├── reports.png
│   ├── user-login.png
│   ├── balance.png
│   ├── deposit.png
│   └── withdraw.png
│
├── accounts.txt
├── README.md
└── .gitignore
```

---

## 📸 Screenshots

### Main Menu

![Main Menu](screenshots/main-menu.png)

---

### Admin Login

![Admin Login](screenshots/admin-login.png)

---

### Admin Dashboard

![Admin Dashboard](screenshots/admin-menu.png)

---

### Create Account

![Create Account](screenshots/create-account.png)

---

### Update Account

![Update Account](screenshots/update-account.png)

---

### Delete Account

![Delete Account](screenshots/delete-account.png)

---

### View Accounts

![View Accounts](screenshots/view-accounts.png)

---

### Reports

![Reports](screenshots/reports.png)

---

### User Login

![User Login](screenshots/user-login.png)

---

### Check Balance

![Balance](screenshots/check-balance.png)

---

### Deposit Money

![Deposit](screenshots/deposit.png)

---

### Withdraw Money

![Withdraw](screenshots/withdraw.png)

---

## ⚙️ How It Works

The application stores account information in **accounts.txt** using a fixed-width record format. All file operations—including reading, writing, updating, and deleting records—are performed using **DOS Interrupt 21h**, demonstrating low-level file handling without relying on external libraries or databases.

The system separates administrative tasks from customer banking operations, ensuring secure access through PIN verification and controlled account management.

---

## 🔒 Security Features

- PIN-based authentication
- Account verification before updates
- Safe file rewriting during deletion
- Controlled buffer usage
- Stack-safe procedure calls

---

## 📚 Learning Outcomes

This project helped strengthen my understanding of:

- Assembly Language Programming
- Computer Organization & Architecture
- DOS Interrupt Programming
- File Handling
- Register Management
- Memory Organization
- Stack Operations
- Low-Level Debugging
- Structured Assembly Programming

---

## 🚀 Getting Started

### Requirements

- EMU8086

### Steps

1. Open `src/admin.asm` in EMU8086.
2. Assemble the source code.
3. Run the generated executable.
4. Ensure `accounts.txt` is located in the project directory before execution.

