# 🩸 BloodNet — Blood Bank Donation Management System

> A centralized system for donor, recipient, and inventory management for a network of blood banks in a city, with real-time updates and no manual record keeping.

---

## 📋 Features

- **Dashboard** — Real-time stats: total donors, recipients, donations, pending requests, inventory alerts
- **Donor Management** — Register donors, eligibility tracking (90-day rule), donation history
- **Recipient Management** — Track recipients by urgency (Normal / Urgent / Critical)
- **Donation Tracking** — Schedule, complete, and cancel donations with auto-inventory updates
- **Blood Requests** — Submit, approve, reject, and fulfill blood requests
- **Inventory Management** — Live stock across all blood banks with low-stock alerts
- **Blood Bank Network** — Manage multiple blood banks across a city
- **JWT Authentication** — Secure login for Admin, Staff, Doctor, Viewer roles
- **MySQL Triggers** — Auto-update inventory and donor stats on donation completion
- **Stored Procedures** — Inventory summary, donor eligibility checks

---

## 🗂 Project Structure

```
blood-bank-system/
├── database/
│   └── schema.sql              ← Full MySQL schema + seed data
├── backend/
│   ├── config/
│   │   └── db.js               ← MySQL connection pool
│   ├── middleware/
│   │   └── auth.js             ← JWT auth middleware
│   ├── routes/
│   │   ├── auth.js             ← Login / register
│   │   ├── donors.js           ← Donor CRUD + eligibility
│   │   ├── recipients.js       ← Recipient CRUD
│   │   ├── donations.js        ← Donation scheduling + status
│   │   ├── requests.js         ← Blood request management
│   │   ├── inventory.js        ← Inventory + low-stock alerts
│   │   ├── bloodbanks.js       ← Blood bank management
│   │   └── dashboard.js        ← Stats for dashboard
│   ├── server.js               ← Express app entry point
│   ├── package.json
│   └── .env.example            ← Copy to .env and fill in
└── frontend/
    ├── index.html              ← Single-page application
    ├── css/
    │   └── style.css
    └── js/
        └── app.js
```

---

## 🚀 Step-by-Step Setup

### Prerequisites
- [Node.js](https://nodejs.org/) v16+ installed
- [MySQL](https://dev.mysql.com/downloads/mysql/) 8.0+ installed and running
- [VS Code](https://code.visualstudio.com/) installed
- [Git](https://git-scm.com/) installed

---

### Step 1 — Clone or Download the Project

If uploading to GitHub fresh:
```bash
git init
git add .
git commit -m "Initial commit: Blood Bank Management System"
git remote add origin https://github.com/YOUR_USERNAME/blood-bank-system.git
git push -u origin main
```

---

### Step 2 — Set Up MySQL Database

Open **MySQL Workbench** or your MySQL terminal and run:

```sql
-- Option A: MySQL terminal
mysql -u root -p < database/schema.sql

-- Option B: MySQL Workbench
-- Open schema.sql → Run All (Ctrl+Shift+Enter)
```

This will:
- Create the `blood_bank_db` database
- Create all 7 tables
- Set up 2 triggers and 2 stored procedures
- Insert sample data (3 blood banks, 5 donors, 3 recipients, 13 inventory records)

---

### Step 3 — Configure the Backend

```bash
cd backend
cp .env.example .env
```

Open `.env` in VS Code and edit:
```env
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=YOUR_MYSQL_PASSWORD    ← Change this
DB_NAME=blood_bank_db
JWT_SECRET=any_long_random_string  ← Change this
PORT=3000
```

---

### Step 4 — Install Dependencies & Start Server

```bash
cd backend
npm install
npm run dev       # Development (auto-restarts on file change)
# OR
npm start         # Production
```

You should see:
```
✅ MySQL connected successfully
🩸 Blood Bank System running at http://localhost:3000
```

---

### Step 5 — Open the Application

Open your browser and go to: **http://localhost:3000**

**Default Login Credentials:**
| Username | Password | Role  |
|----------|----------|-------|
| admin    | password | Admin |
| staff1   | password | Staff |
| doctor1  | password | Doctor |

> ⚠️ Change these passwords in production!

---

## 🗄 Database Schema Overview

| Table | Description |
|-------|-------------|
| `blood_banks` | Registered blood banks in the city |
| `donors` | Blood donors with eligibility tracking |
| `recipients` | Blood recipients with urgency levels |
| `blood_inventory` | Real-time stock per blood bank |
| `donations` | All donation records |
| `blood_requests` | Blood requests from recipients |
| `users` | System users (staff, admin, doctors) |
| `audit_log` | System action audit trail |

---

## 🔌 API Endpoints

### Auth
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/auth/login` | Login and get JWT token |
| POST | `/api/auth/register` | Register new user |

### Donors
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/donors` | List donors (with filters) |
| GET | `/api/donors/:id` | Get donor + donation history |
| POST | `/api/donors` | Register new donor |
| PUT | `/api/donors/:id` | Update donor info |
| GET | `/api/donors/:id/eligibility` | Check donation eligibility |

### Blood Requests
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/requests/all` | All requests |
| POST | `/api/requests` | Submit new request |
| PUT | `/api/requests/:id/status` | Approve/Reject/Fulfill |

### Inventory
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/inventory` | Full inventory summary |
| GET | `/api/inventory/alerts` | Low stock alerts |

*(Full API includes donations, recipients, blood banks, dashboard)*

---

## 🛠 VS Code Extensions Recommended

Install these for a better dev experience:
- **MySQL** (by formulahendry) — Query your DB inside VS Code
- **REST Client** — Test API endpoints
- **Prettier** — Code formatting
- **Thunder Client** — API testing like Postman

---

## 🔐 Security Notes for Production

1. Change all default passwords
2. Use a strong `JWT_SECRET` (32+ random characters)
3. Enable HTTPS
4. Restrict CORS to your frontend domain
5. Set `NODE_ENV=production`

---

## 📝 License

MIT — Free to use and modify.
