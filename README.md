# CPEN 208: Student Management Portal & Web API

**Course:** CPEN 208: Introduction to Software Engineering  
**Institution:** University of Ghana, School of Engineering Sciences  
**Department:** Computer Engineering Department  

An end-to-end full-stack solution built with **Next.js 14 App Router** and **PostgreSQL** that implements core departmental management features.

---

## Project Overview & Scope

### Project 1: Database Architecture & Core Web Client
* **Relational Database Design:** A PostgreSQL schema designed to manage core departmental functionalities.
* **Core Functionalities:**
  1. Student Personal Information Management
  2. Student Fees Payments & Dynamic Balance Calculation
  3. Course Enrollment
  4. Lecturer-to-Course Assignments
  5. Lecturer-to-Teaching Assistant (TA) Assignments
* **Stored Database Functions:** Custom PostgreSQL functions that calculate outstanding student fees and output results in JSON Array format.
* **Next.js 14 Web Application:** Frontend features including user Registration, Login authentication, and a Student Dashboard.

### Project 2: API & Web Services
* **RESTful API Service Layer:** Built on Next.js 14 API Route Handlers to expose database functions via web services.
* **Service Integrations:** Provides programmatic access to student metrics, course enrollments, fee calculation routines, and departmental assignments.

---

## Tech Stack

* **Frontend Framework:** Next.js 14 (App Router)
* **Backend / API Service:** Next.js Server Components & API Route Handlers
* **Database:** PostgreSQL (Most advanced open-source database)
* **Database Driver:** `pg` (Node Postgres Client with connection pooling)
* **Styling & Theme Engine:** CSS Custom Variables, Tailwind CSS, `next-themes` (Light/Dark Mode)

---

## Repository Structure

```text
cpen-portal/
|
|── backup.sql           # Database backup dump
├── src/
│   ├── app/
│   │   ├── api/             # Web API / Microservice Endpoints (Project 2)
│   │   │   ├── auth/        # Login and registration routes
│   │   │   └── fees/        # Fee calculation JSON API endpoint
│   │   ├── dashboard/       # Protected Student Dashboard
│   │   ├── login/           # Student authentication UI
│   │   ├── register/        # Student registration UI
│   │   ├── globals.css      # Theme variables & typography rules
│   │   ├── layout.js        # Root Layout with Font & Theme providers
│   │   └── page.js          # Main landing page
│   ├── components/          # Reusable React components (ThemeToggle, etc.)
│   └── lib/
│       └── db.js            # PostgreSQL connection pool setup
├── docs/
│   └── CPEN208_Report.pdf   # Project Technical Report (PDF Requirement)
├── .env.local               # Environment configuration
└── README.md
