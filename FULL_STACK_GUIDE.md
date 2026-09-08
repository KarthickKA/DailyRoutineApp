# The Complete A-Z Full-Stack Application Development Guide

**A universal, production-grade handbook for building modern web applications from scratch.**

> If you have never built a software application before, start at Section 1 and read sequentially.
> If you are experienced, skip to the section you need.

---

## Table of Contents

1. [Defining Your Application](#1-defining-your-application)
2. [Technology Stack Selection](#2-technology-stack-selection)
3. [Prerequisites and Tool Installation](#3-prerequisites-and-tool-installation)
4. [Fundamental Concepts](#4-fundamental-concepts)
5. [System Architecture](#5-system-architecture)
6. [Project Folder Structure](#6-project-folder-structure)
7. [Initializing the Project](#7-initializing-the-project)
8. [Environment Variables](#8-environment-variables)
9. [Database Design](#9-database-design)
10. [Database Setup](#10-database-setup)
11. [Backend Architecture](#11-backend-architecture)
12. [Building the API](#12-building-the-api)
13. [Frontend-Backend Integration](#13-frontend-backend-integration)
14. [Authentication](#14-authentication)
15. [Authorization](#15-authorization)
16. [Frontend Architecture](#16-frontend-architecture)
17. [Building Screens and UI](#17-building-screens-and-ui)
18. [Forms and Validation](#18-forms-and-validation)
19. [CRUD Operations](#19-crud-operations)
20. [Error Handling](#20-error-handling)
21. [Security](#21-security)
22. [Testing](#22-testing)
23. [API Testing](#23-api-testing)
24. [Git and GitHub](#24-git-and-github)
25. [Documentation](#25-documentation)
26. [Docker](#26-docker)
27. [Deployment](#27-deployment)
28. [CI/CD Pipelines](#28-cicd-pipelines)
29. [Production Readiness](#29-production-readiness)
30. [Troubleshooting](#30-troubleshooting)
31. [End-to-End Walkthrough](#31-end-to-end-walkthrough)
32. [Feature Development Workflow](#32-feature-development-workflow)
33. [Final Project Structure](#33-final-project-structure)
34. [Glossary](#34-glossary)
35. [Final Verification Checklist](#35-final-verification-checklist)

---


# 1. Defining Your Application

Before writing any code, you must understand **what** you are building and **why**.

Every application, regardless of size or domain, answers three questions:

1. **Who** will use it?
2. **What** problem does it solve?
3. **How** will it solve that problem?

## 1.1 The Requirements Gathering Framework

Before implementation, fill in every cell of this template for your specific application:

### Problem Statement Template

`
[Application Name] is a [type of application] that allows [target users]
to [core action] so that they can [desired outcome].
`

**Real-World Examples:**

| Application | Problem Statement |
|-------------|-------------------|
| Task Manager | A web app that allows teams to organize work so projects finish on time. |
| Expense Tracker | A mobile-friendly app that allows individuals to log spending so they stay within budget. |
| E-commerce Store | A platform that allows sellers to list products so buyers can purchase them online. |
| Booking System | An app that allows customers to reserve time slots so providers manage their schedule. |
| Recipe Book | A personal app that allows cooks to save recipes so they never lose a favorite. |
| Student Portal | A school platform that allows students to track assignments so nothing is missed. |

### User Roles

Every application has at least one user role. Define them clearly:

| Role | Description | Can Do | Cannot Do |
|------|-------------|--------|-----------|
| Guest | Not logged in | View public pages, register, log in | Create, edit, or delete private data |
| User | Authenticated person | Full CRUD on own data | Modify other users data, access admin |
| Admin | System manager | Manage all users, view analytics, moderate | (depends on design) |
| Moderator | Content reviewer | Approve/reject submissions, edit flagged | Delete user accounts |

> **Principle:** Every action in your app should be mapped to a role. If no role can do it, the feature is unnecessary. If every role can do it, authorization may not be needed for that action.

### Core Features (Prioritized)

List every feature, grouped by priority:

**Must Have (MVP):**
- User registration and login
- The primary domain operation (e.g., create/manage tasks, log expenses, list products)
- Dashboard or main landing view
- Basic search or filtering

**Should Have (post-MVP):**
- Email notifications
- Password reset flow
- User profile editing
- Data export (CSV or PDF)

**Nice to Have (future):**
- Real-time updates (WebSockets)
- Mobile app
- Multi-language support
- Dark mode
- Social login (Google, GitHub)

## 1.2 Data Entities

Identify every thing your application stores. For each entity, list its fields:

`
User
  id            - unique identifier (auto-generated)
  name          - full name (text, required)
  email         - email address (text, required, unique)
  password      - hashed password (text, required, never exposed in API)
  role          - user role (enum: user, admin, default: user)
  avatar_url    - profile image URL (text, nullable)
  created_at    - when the account was created (timestamp)
  updated_at    - when last modified (timestamp)

[YourDomainEntity]
  id            - unique identifier
  title/name    - the main display field
  description   - details (text, nullable)
  status        - current state (enum: draft, active, completed, archived)
  priority      - importance level (enum: low, medium, high)
  due_date      - deadline (date, nullable)
  user_id       - who owns this (foreign key to User)
  created_at    - creation timestamp
  updated_at    - last modification timestamp
`

### Relationship Types

After listing entities, map their relationships:

| Relationship | Example | Database Implementation |
|-------------|---------|----------------------|
| One-to-One | User has one Profile | Profile table has user_id foreign key |
| One-to-Many | User has many Tasks | Tasks table has user_id foreign key |
| Many-to-Many | Tasks have many Tags, Tags belong to many Tasks | Junction table 	ask_tags with 	ask_id and 	ag_id |
| Self-Referencing | Comment has parent Comment | Comments table has parent_id foreign key |

### User Journeys

Map the main flows through your application:

`
Journey 1: New User Onboarding
  Guest lands on homepage
  -> Clicks Register
  -> Fills name, email, password
  -> Submits form
  -> Receives confirmation (or is auto-logged in)
  -> Sees empty dashboard with onboarding prompt
  -> Creates first [domain entity]
  -> Sees it in their list

Journey 2: Returning User
  User opens app
  -> Logs in with email + password
  -> Sees dashboard with their data
  -> Searches for specific item
  -> Opens item details
  -> Edits or deletes item

Journey 3: Admin Management
  Admin logs in
  -> Navigates to admin panel
  -> Sees all users and activity
  -> Reviews flagged content
  -> Takes action (approve, reject, ban)
`

## 1.3 Non-Functional Requirements

These are requirements that are not about features but about **quality**:

| Category | Requirement | Example |
|----------|-------------|---------|
| Performance | Page load time | Under 2 seconds on 3G |
| Scalability | Concurrent users | Support 1000 simultaneous users |
| Availability | Uptime | 99.9% uptime (about 8.7 hours downtime per year) |
| Security | Data protection | All passwords hashed, HTTPS everywhere |
| Usability | Accessibility | WCAG 2.1 AA compliance |
| Compatibility | Browser support | Chrome, Firefox, Safari, Edge (latest 2 versions) |
| Compatibility | Mobile | Responsive design, works on phones and tablets |
| Data | Backup | Daily automated database backups |
| Data | Retention | User data deleted within 30 days of account deletion |
| Monitoring | Logging | All errors logged with timestamps |
| Monitoring | Alerts | Email alerts when error rate exceeds threshold |

## 1.4 Technical Requirements Checklist

Before starting, confirm these decisions:

`
[ ] Deployment target decided (cloud, self-hosted, both)
[ ] Database chosen (PostgreSQL, MySQL, MongoDB, SQLite)
[ ] Frontend framework chosen (React, Vue, Angular, Svelte, Flutter)
[ ] Backend framework chosen (Express, Django, Spring Boot, Rails, .NET)
[ ] Authentication method chosen (JWT, sessions, OAuth)
[ ] Real-time needed? (WebSockets, SSE, polling, or none)
[ ] File storage needed? (local, S3, Cloudinary)
[ ] Email sending needed? (SendGrid, Mailgun, AWS SES)
[ ] Payment processing needed? (Stripe, Razorpay)
[ ] Third-party integrations listed (analytics, auth providers, etc.)
[ ] Target devices defined (web only, mobile, desktop)
[ ] Budget defined (free, under /month, enterprise)
`

## 1.5 Application Specification Document

Write a one-page spec that summarizes everything above. Example:

`
APPLICATION SPEC: [Your App Name]

Problem:    [one sentence]
Users:      [list roles]
Features:   [list top 5-10]
Entities:   [list data objects]
Integrations: [list third-party services]
Platform:   [web, mobile, desktop]
Stack:      [frontend] + [backend] + [database]
Auth:       [method]
Deploy:     [where]
Budget:     [amount]
Timeline:   [estimate]
`

> **Why this matters:** Without a clear specification, you will build features you do not need, miss features you do, and spend months going in circles. Thirty minutes of planning saves thirty hours of rewriting.

---

# 2. Technology Stack Selection

Your technology stack is the set of tools you use to build your application. Choose wisely: you will live with these decisions for the life of the project.

## 2.1 Frontend Framework

The frontend is what the user sees and interacts with in their browser.

| Framework | Language | Best For | Learning Curve | Ecosystem |
|-----------|----------|----------|---------------|-----------|
| **React** | JavaScript/TypeScript | Large apps, complex UIs, career marketability | Moderate | Largest ecosystem |
| **Vue** | JavaScript/TypeScript | Beginners, small-to-medium apps, rapid prototyping | Easy | Growing fast |
| **Angular** | TypeScript | Enterprise apps, large teams, strict architecture | Steep | Mature |
| **Svelte** | JavaScript/TypeScript | Small apps, performance-critical, minimal boilerplate | Easy | Smaller but growing |
| **Next.js** | React + Server | Full-stack React apps, SEO, server rendering | Moderate | Excellent |
| **Nuxt.js** | Vue + Server | Full-stack Vue apps, SSR | Moderate | Good |

**Recommendation for beginners:** React + TypeScript (largest community, most job opportunities, extensive tutorials).

**Recommendation for speed:** Vue 3 or Svelte (less boilerplate, faster to prototype).

## 2.2 Backend Framework

The backend runs on a server, handles business logic, and talks to the database.

| Framework | Language | Best For | Learning Curve |
|-----------|----------|----------|---------------|
| **Express.js** | JavaScript/TypeScript | APIs, microservices, rapid prototyping | Easy |
| **Fastify** | JavaScript/TypeScript | High-performance APIs (faster than Express) | Easy |
| **NestJS** | TypeScript | Structured Node.js apps, enterprise patterns | Moderate |
| **Django** | Python | Full-stack apps, admin panels, rapid development | Easy-Moderate |
| **Flask** | Python | Small APIs, microservices, maximum flexibility | Easy |
| **Spring Boot** | Java/Kotlin | Enterprise apps, complex business logic, high reliability | Steep |
| **Ruby on Rails** | Ruby | Full-stack CRUD apps, startups, convention over configuration | Easy |
| **ASP.NET Core** | C# | Enterprise apps, Microsoft ecosystem, high performance | Moderate-Steep |
| **Gin/Echo** | Go | Microservices, high-concurrency, performance-critical | Moderate |
| **Laravel** | PHP | Content-heavy apps, rapid development, large hosting ecosystem | Easy-Moderate |

**Recommendation for beginners:** Express.js (simplest to start) or Django (built-in admin, batteries included).

**Recommendation for large apps:** NestJS (structured) or Spring Boot (battle-tested).

## 2.3 Database

| Database | Type | Best For | Learning Curve |
|----------|------|----------|---------------|
| **PostgreSQL** | Relational (SQL) | Complex queries, data integrity, analytics | Moderate |
| **MySQL** | Relational (SQL) | Simple apps, wide hosting support | Easy |
| **SQLite** | Relational (SQL) | Embedded apps, local development, mobile | Easy |
| **MongoDB** | Document (NoSQL) | Flexible schemas, rapid prototyping, nested data | Easy |
| **Redis** | Key-Value | Caching, sessions, real-time counters | Easy |

**Recommendation:** PostgreSQL. It handles nearly every use case, supports JSON fields for flexibility, and is free. Use MongoDB only if your data is truly unstructured.

## 2.4 Hosting and Deployment

| Service | Type | Free Tier | Paid From | Best For |
|---------|------|-----------|-----------|----------|
| **Vercel** | Frontend hosting | Yes (generous) | $20/month | React/Next.js/Vue apps |
| **Netlify** | Frontend hosting | Yes (generous) | $19/month | Static sites, JAMstack |
| **Railway** | Backend + DB hosting | $5/month credit | $5/month | Full-stack apps, quick deploys |
| **Render** | Backend + DB hosting | Yes (limited) | $7/month | Simple deploys, PostgreSQL |
| **Fly.io** | Container hosting | Yes (limited) | $5/month | Docker containers, global edge |
| **AWS** | Everything | Yes (12 months) | Pay-as-you-go | Enterprise, maximum control |
| **Google Cloud** | Everything | Yes ($300 credit) | Pay-as-you-go | Data-heavy apps, ML integration |
| **Azure** | Everything | Yes ($200 credit) | Pay-as-you-go | Microsoft ecosystem, .NET apps |
| **DigitalOcean** | VPS + managed DB | No | $6/month | Simple VPS, predictable pricing |

**Recommendation for beginners:** Vercel (frontend) + Railway (backend + database). Lowest friction, generous free tiers.

**Recommendation for production:** AWS or Google Cloud for maximum control and scalability.

## 2.5 Common Stacks

### The Beginner Stack

```
Frontend:  React (Vite + TypeScript)
Backend:   Express.js (Node.js + TypeScript)
Database:  PostgreSQL
Deploy:    Vercel + Railway
```

Why: Smallest learning curve, huge community, fast to build.

### The Full-Stack Stack

```
Frontend:  Next.js (React + TypeScript)
Backend:   Next.js API Routes (built-in)
Database:  PostgreSQL (Prisma ORM)
Deploy:    Vercel
```

Why: One framework handles everything. Great for solo developers and small teams.

### The Enterprise Stack

```
Frontend:  Angular or React
Backend:   Spring Boot (Java) or NestJS (TypeScript)
Database:  PostgreSQL
Deploy:    AWS (ECS/EKS + RDS)
```

Why: Battle-tested, strict patterns, massive scalability, enterprise support.

### The Rapid-Prototyping Stack

```
Frontend:  Vue 3 (Vite)
Backend:   Django (Python)
Database:  PostgreSQL (built-in ORM + admin)
Deploy:    Railway or Render
```

Why: Django gives you admin panel, ORM, auth, and validation for free. Fastest to build.

### The Mobile-First Stack

```
Frontend:  React Native or Flutter
Backend:   Express.js or NestJS
Database:  PostgreSQL
Deploy:    AWS or Google Cloud
```

Why: Shared backend powers both web and mobile apps.

## 2.6 How to Choose

Answer these questions in order:

1. **Is this a learning project?** Pick whatever you want to learn. The best stack is the one that teaches you the most.
2. **Is this a solo project?** Pick what you already know or what is easiest. Don't learn a new stack AND build an app simultaneously.
3. **Is this for a team?** Pick what the team knows. Consistency beats novelty.
4. **Is this for a client?** Pick what they will maintain. Don't hand off a Go backend to a PHP team.
5. **Is this going to scale?** Pick battle-tested tools. React, Express, PostgreSQL, and AWS have been proven at massive scale.

> **The most important rule:** The best technology stack is the one you can ship with. A working app with "wrong" tools beats a theoretical app with "perfect" tools every time.




# 3. Prerequisites and Tool Installation

This section covers everything you need installed before writing any code. If you have never set up a development environment, follow every step.

## 3.1 What You Need (Overview)

| Tool | What It Is | Why You Need It |
|------|-----------|-----------------|
| Code Editor | Application for writing code | You write all your code here |
| Node.js | JavaScript runtime | Runs your backend server |
| npm or yarn | Package manager | Downloads and manages code libraries |
| Git | Version control | Tracks changes to your code |
| Database | Data storage | Stores your application data |
| Browser | Web browser | Tests your frontend |
| Terminal | Command-line interface | Runs commands |
| API Client | HTTP request tool | Tests your backend API |

## 3.2 Operating System

This guide works on:

- **Windows 10/11** (recommended: use PowerShell or Windows Terminal)
- **macOS** (use Terminal)
- **Linux** (Ubuntu 20.04+, Debian, Fedora)

All commands below include notes for each OS where behavior differs.

## 3.3 Code Editor: Visual Studio Code

VS Code is free, fast, and has extensions for every language.

**Installation:**

1. Go to https://code.visualstudio.com
2. Click "Download for [your OS]"
3. Run the installer with default settings
4. Open VS Code

**Verify:**

Open VS Code, press `Ctrl+Shift+P` (or `Cmd+Shift+P` on Mac), type "Toggle Terminal", press Enter. A terminal panel should appear at the bottom.

**Essential extensions to install** (click Extensions icon in left sidebar, search and install):

| Extension | Purpose |
|-----------|---------|
| ESLint | Catches JavaScript/TypeScript errors |
| Prettier | Formats code automatically |
| GitLens | Shows Git history inline |
| Thunder Client or REST Client | Tests API endpoints from VS Code |
| PostgreSQL (by Chris Kolkman) | Browse database tables |
| Error Lens | Shows errors inline in code |

## 3.4 Node.js and npm

Node.js lets you run JavaScript outside the browser. npm (Node Package Manager) comes with Node.js and downloads code libraries (called "packages").

**Installation:**

1. Go to https://nodejs.org
2. Download the **LTS** (Long Term Support) version
3. Run the installer with default settings (important: accept the option to install additional tools if prompted on Windows)
4. Close and reopen your terminal

**Verify:**

```bash
node --version
# Expected output: v20.x.x or v22.x.x (any version 18+ works)

npm --version
# Expected output: 10.x.x or similar
```

**Common problems:**

| Problem | Fix |
|---------|-----|
| "node is not recognized" | Close terminal completely, reopen. If still broken, reinstall Node.js and check "Add to PATH" |
| npm permission errors on Mac/Linux | Run: `sudo npm install -g npm@latest` (fixes npm permissions) |
| Very old npm version | Run: `npm install -g npm@latest` (updates npm to latest) |

## 3.5 Git

Git tracks every change to your code so you can undo mistakes, collaborate, and deploy.

**Installation:**

- **Windows:** Download from https://git-scm.com/download/win -- run installer with default settings
- **Mac:** Install Xcode Command Line Tools: open Terminal, type `xcode-select --install`, click Install
- **Linux:** `sudo apt install git` (Ubuntu/Debian) or `sudo dnf install git` (Fedora)

**Verify:**

```bash
git --version
# Expected output: git version 2.x.x
```

**First-time setup** (run once):

```bash
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

Replace `Your Name` with your actual name and `your.email@example.com` with your email. This identifies who made each code change.

## 3.6 Database: PostgreSQL

PostgreSQL stores your application data (users, items, settings, etc.).

**Installation:**

- **Windows:**
  1. Download from https://www.postgresql.org/download/windows/
  2. Run installer, accept defaults
  3. Choose a password for the `postgres` user (REMEMBER THIS PASSWORD)
  4. Keep the default port: 5432
  5. Finish installation

- **Mac:**
  ```bash
  brew install postgresql@16
  brew services start postgresql@16
  ```

- **Linux (Ubuntu/Debian):**
  ```bash
  sudo apt update
  sudo apt install postgresql postgresql-contrib
  sudo systemctl start postgresql
  sudo systemctl enable postgresql
  ```

**Verify:**

```bash
psql --version
# Expected output: psql (PostgreSQL) 16.x.x or similar
```

**Connect to PostgreSQL:**

```bash
psql -U postgres
# You will be prompted for the password you set during installation
# If successful, you see: postgres=#
# Type \q to exit
```

**Common problems:**

| Problem | Fix |
|---------|-----|
| "psql is not recognized" | Add PostgreSQL bin folder to PATH: `C:\Program Files\PostgreSQL\16\bin` |
| "connection refused" | PostgreSQL is not running. Start the service (see OS-specific instructions above) |
| "password authentication failed" | You may have entered the wrong password. Check the password you set during installation |

## 3.7 pgAdmin (Database GUI - Optional)

pgAdmin is a visual tool for browsing your database. You can use the command line instead, but pgAdmin is easier for beginners.

**Installation:**

1. Download from https://www.pgadmin.org/download/
2. Install with default settings
3. Open pgAdmin
4. When prompted, enter the PostgreSQL password you set during installation
5. Expand "Servers" in the left panel to see your databases

## 3.8 Browser

Any modern browser works. Recommended for development:

- **Google Chrome** (best developer tools)
- **Firefox** (excellent developer tools)

**Install Chrome DevTools extension** (optional): React Developer Tools and Vue Developer Tools let you inspect your frontend components.

## 3.9 API Testing Tool

You need a way to test your backend API without a frontend. Two options:

### Option A: Thunder Client (VS Code Extension)

1. Open VS Code Extensions
2. Search "Thunder Client"
3. Install it
4. Use the Thunder Client tab in VS Code to send requests

### Option B: curl (Command Line)

curl is already installed on most systems.

```bash
curl --version
# Expected output: curl 7.x.x or 8.x.x
```

## 3.10 Docker (Optional, Section 26)

Docker packages your application so it runs identically everywhere. Install later when you reach Section 26.

**Installation:**

1. Go to https://www.docker.com/products/docker-desktop/
2. Download Docker Desktop for your OS
3. Install with default settings
4. Restart your computer
5. Open Docker Desktop and wait for it to start (whale icon in system tray)

**Verify:**

```bash
docker --version
# Expected output: Docker version 24.x.x or 25.x.x

docker compose version
# Expected output: Docker Compose version v2.x.x
```

## 3.11 Complete Installation Verification

Run all these commands. Every one must succeed before you start coding:

```bash
# Language and package manager
node --version          # v18+ required
npm --version           # 9+ required

# Version control
git --version           # any recent version

# Database
psql --version          # 14+ required
psql -U postgres -c "SELECT version();"
# Should show PostgreSQL version string

# Optional: Docker
docker --version        # 24+ required
```

> **If any command fails:** re-read the installation steps for that tool. 90% of setup issues are caused by forgetting to add a tool to your system PATH or not restarting the terminal after installation.

---




# 4. Fundamental Concepts

Before building, you must understand what each piece does. This section teaches the vocabulary of web development using simple language and practical examples.

## 4.1 The Big Picture

A web application has three parts:

```
User (person)
    |
    v
Browser (Chrome, Firefox, Safari)  <-- "Frontend" lives here
    |
    v  (sends requests over the internet)
Server (computer running your code)  <-- "Backend" lives here
    |
    v  (reads and writes data)
Database (PostgreSQL, MongoDB, etc.)  <-- "Data" lives here
```

The **frontend** runs in the user's browser. It displays pages, handles clicks, and sends requests to the backend.

The **backend** runs on a server. It receives requests, processes business logic, talks to the database, and sends responses back.

The **database** stores all persistent data (users, items, settings, etc.).

## 4.2 Frontend

The frontend is everything the user sees and interacts with.

**What it includes:**
- Pages and layouts
- Buttons, forms, inputs
- Navigation menus
- Loading spinners
- Error messages
- Data tables and charts
- Animations

**What it does NOT do:**
- Store data permanently (the database does that)
- Make business decisions (the backend does that)
- Protect data (the backend does that)

**Key point:** Never trust the frontend for security. A determined user can bypass any frontend check. All security must happen on the backend.

## 4.3 Backend

The backend is a program running on a server that:

1. Listens for incoming HTTP requests
2. Processes the request (validates data, runs business logic)
3. Talks to the database
4. Sends back an HTTP response

**Analogy:** The frontend is a restaurant menu (what you can order). The backend is the kitchen (actually prepares the food). The database is the pantry (stores ingredients).

## 4.4 Server

A server is a computer that is always on and listening for requests. In development, your own computer acts as the server. In production, a cloud computer (like an AWS EC2 instance or a Railway app) acts as the server.

When you run `npm start` or `python manage.py runserver`, you are turning your computer into a temporary server.

## 4.5 Database

A database stores data in structured tables (like spreadsheets).

**Example:**

| id | name | email | role |
|----|------|-------|------|
| 1 | Alice | alice@example.com | admin |
| 2 | Bob | bob@example.com | user |

Each row is one record. Each column is one field.

**Types of databases:**

| Type | Example | Data Structure | Best For |
|------|---------|---------------|----------|
| Relational (SQL) | PostgreSQL, MySQL | Tables with rows and columns | Structured data, relationships |
| Document (NoSQL) | MongoDB | JSON-like documents | Flexible/nested data |
| Key-Value | Redis | Simple key-value pairs | Caching, sessions |

## 4.6 API (Application Programming Interface)

An API is a set of rules that lets two programs communicate. In web development, "API" usually means a set of HTTP endpoints that the frontend calls to send and receive data.

**Example:**

```
Frontend says: "GET /api/users/1"
Backend responds: { "id": 1, "name": "Alice", "email": "alice@example.com" }
```

The API defines:
- What URLs exist
- What data you can send
- What data you get back
- What errors are possible

## 4.7 REST (Representational State Transfer)

REST is a convention for designing APIs. RESTful APIs use HTTP methods and URL patterns consistently.

| HTTP Method | Action | URL Example | What Happens |
|------------|--------|-------------|--------------|
| GET | Read | GET /api/users | Get all users |
| GET | Read one | GET /api/users/1 | Get user with id 1 |
| POST | Create | POST /api/users | Create a new user |
| PUT | Update | PUT /api/users/1 | Update user with id 1 |
| DELETE | Delete | DELETE /api/users/1 | Delete user with id 1 |

**REST conventions:**
- URLs are nouns (not verbs): `/api/users` not `/api/getUsers`
- HTTP methods provide the verb
- Plural nouns: `/api/users` not `/api/user`
- Nesting for relationships: `/api/users/1/tasks` (tasks belonging to user 1)

## 4.8 HTTP (Hypertext Transfer Protocol)

HTTP is the protocol (set of rules) that browsers and servers use to communicate.

**A request has:**

```
POST /api/login HTTP/1.1
Host: localhost:8080
Content-Type: application/json

{
  "email": "alice@example.com",
  "password": "secret123"
}
```

Parts:
- **Method:** POST (what action)
- **URL:** /api/login (where)
- **Headers:** Content-Type (metadata about the request)
- **Body:** JSON data (the actual content, only for POST/PUT)

**A response has:**

```
HTTP/1.1 200 OK
Content-Type: application/json

{
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "user": { "id": 1, "name": "Alice" }
}
```

Parts:
- **Status code:** 200 (did it work?)
- **Headers:** Content-Type (metadata about the response)
- **Body:** JSON data (the result)

## 4.9 HTTP Methods

| Method | Purpose | Has Body? | Idempotent? | Example |
|--------|---------|-----------|-------------|---------|
| GET | Read data | No | Yes | Fetch a list of users |
| POST | Create data | Yes | No | Register a new user |
| PUT | Replace data | Yes | Yes | Update all fields of a user |
| PATCH | Partial update | Yes | Yes | Update just the email of a user |
| DELETE | Remove data | No (usually) | Yes | Delete a user |

**Idempotent** means: calling it once or ten times has the same effect. GET /api/users/1 always returns the same user. DELETE /api/users/1 always deletes the same user (or returns "not found").

## 4.10 HTTP Status Codes

Status codes tell you what happened with your request.

| Code | Meaning | When It Appears |
|------|---------|----------------|
| 200 | OK | Request succeeded |
| 201 | Created | Resource was created successfully |
| 204 | No Content | Request succeeded but no data to return (e.g., delete) |
| 400 | Bad Request | Invalid input (missing fields, wrong format) |
| 401 | Unauthorized | Not logged in or token expired |
| 403 | Forbidden | Logged in but not allowed to do this |
| 404 | Not Found | The requested resource does not exist |
| 409 | Conflict | Data conflict (e.g., duplicate email) |
| 422 | Unprocessable | Data format is valid but semantically wrong |
| 429 | Too Many Requests | Rate limit exceeded |
| 500 | Internal Server Error | Something broke on the server (your bug) |
| 502 | Bad Gateway | Server received an invalid response from upstream |
| 503 | Service Unavailable | Server is temporarily down |

> **Memory aid:** 2xx = success, 4xx = client error (your fault), 5xx = server error (my fault).

## 4.11 JSON (JavaScript Object Notation)

JSON is the standard format for sending data between frontend and backend.

**Structure:**

```json
{
  "name": "Alice",
  "age": 30,
  "is_active": true,
  "tags": ["admin", "editor"],
  "address": {
    "city": "Mumbai",
    "zip": "400001"
  }
}
```

**Rules:**
- Keys must be in double quotes
- Values can be: string, number, boolean, null, array, or object
- No trailing commas
- No comments

**JSON vs JavaScript Objects:**
- JSON is text (a string). You send it over HTTP.
- JavaScript objects are runtime values. Your code works with them.
- Convert JSON string to object: `JSON.parse(jsonString)`
- Convert object to JSON string: `JSON.stringify(object)`

## 4.12 Request vs Response

```
CLIENT (Frontend)                    SERVER (Backend)
    |                                    |
    |  --- Request --------------------> |
    |      GET /api/users                |
    |      Headers: Authorization: ...   |
    |                                    |  (processes request)
    |                                    |  (queries database)
    |  <--- Response ------------------- |
    |      Status: 200 OK                |
    |      Body: [{ user1 }, { user2 }]  |
    |                                    |
```

The frontend sends a request. The backend processes it and sends a response. This cycle repeats for every action.

## 4.13 Headers

Headers are key-value pairs that carry metadata about a request or response.

**Common request headers:**

| Header | Purpose | Example |
|--------|---------|---------|
| Content-Type | What format the body is in | `application/json` |
| Authorization | Authentication credentials | `Bearer eyJhbGciOi...` |
| Accept | What format the client wants back | `application/json` |

**Common response headers:**

| Header | Purpose | Example |
|--------|---------|---------|
| Content-Type | What format the response body is in | `application/json` |
| Set-Cookie | Stores a cookie in the browser | `session=abc123; HttpOnly` |

## 4.14 Cookies

A cookie is a small piece of data the browser stores and sends back with every request to the same server.

**How they work:**

1. Server responds with `Set-Cookie: session=abc123; HttpOnly; Secure`
2. Browser stores the cookie
3. Every future request to that server automatically includes `Cookie: session=abc123`

**Common uses:** Sessions, authentication tokens, user preferences.

## 4.15 Tokens (JWT)

A token is a digital proof of identity. Instead of sending your password with every request, you send a token that proves you are who you say you are.

**JWT (JSON Web Token)** is the most common token format:

```
Header.Payload.Signature
eyJhbGci...    .eyJ1c2Vy...    .SflKxw...
```

- **Header:** Algorithm used (e.g., HS256)
- **Payload:** User info (e.g., user ID, role, expiry time)
- **Signature:** Cryptographic proof that the token is genuine

**Flow:**

1. User logs in with email + password
2. Backend validates credentials, creates a JWT containing the user ID
3. Frontend stores the JWT (in memory or localStorage)
4. Every subsequent request includes the JWT in the `Authorization: Bearer <token>` header
5. Backend verifies the JWT signature, extracts the user ID, and processes the request

**Important:** JWTs are NOT encrypted. Anyone can decode them. Never put sensitive data (passwords, credit cards) in a JWT. They are signed (tamper-proof) but not secret.

## 4.16 Authentication vs Authorization

| Concept | What It Means | Example |
|---------|---------------|---------|
| Authentication | "Who are you?" | Login with email + password |
| Authorization | "What are you allowed to do?" | Admin can delete users; regular users cannot |

**They are different things.** Authentication happens first. Authorization happens on every request.

You can be authenticated (logged in) but not authorized (not allowed to do something specific). For example: you are logged in as a regular user but try to access the admin panel. Authentication succeeds (you are a valid user), authorization fails (you are not an admin).

## 4.17 Sessions vs JWT

| Aspect | Sessions (Cookies) | JWT (Tokens) |
|--------|--------------------|--------------|
| Where stored | Server stores session data | Server stores nothing; client holds the token |
| Scalability | Harder (session data must be shared across servers) | Easy (stateless) |
| Revocation | Easy (delete the session on server) | Hard (must wait for expiry or maintain a blacklist) |
| Mobile support | Cookies work differently on mobile | Works identically everywhere |
| Complexity | Simpler conceptually | More complex to implement correctly |

**For APIs (especially with mobile clients):** Use JWT. It is stateless and works across domains and devices.

## 4.18 CORS (Cross-Origin Resource Sharing)

CORS is a security mechanism that controls which websites can access your API.

**The problem:** When your frontend at `http://localhost:3000` calls your backend at `http://localhost:8080`, the browser sees them as different origins. By default, browsers block cross-origin requests.

**The solution:** The backend responds with specific headers telling the browser which origins are allowed.

```
Access-Control-Allow-Origin: http://localhost:3000
Access-Control-Allow-Methods: GET, POST, PUT, DELETE
Access-Control-Allow-Headers: Content-Type, Authorization
```

**In development:** You configure CORS on your backend to allow your frontend's URL. **In production:** You allow only your production frontend URL. Never use `*` (allow all) in production.

## 4.19 Environment Variables

Environment variables are configuration values that change between environments (development, testing, production).

**Why they exist:** You don't want to hardcode your database password in your source code. Different environments need different values (localhost vs production server).

**Examples:**

| Variable | Development | Production |
|----------|-------------|------------|
| DATABASE_URL | postgresql://localhost:5432/mydb | postgresql://db.example.com:5432/mydb |
| PORT | 3000 | 80 |
| JWT_SECRET | dev-secret-123 | xK9m...random...2048 |
| API_URL | http://localhost:8080 | https://api.myapp.com |

**Rule:** Never commit environment variable files (`.env`) to Git. They contain secrets.

## 4.20 Middleware

Middleware is code that runs **before** or **after** a request handler. Think of it as a series of checkpoints that every request passes through.

**Example flow:**

```
Request comes in
  -> CORS middleware (adds allowed-origin headers)
  -> Logging middleware (logs the request)
  -> Auth middleware (checks if user is logged in)
  -> Route handler (processes the actual request)
  -> Error middleware (catches any errors)
Response goes out
```

**Common middleware uses:**
- Authentication checking
- Request logging
- Input validation
- Error handling
- CORS configuration
- Rate limiting
- File upload parsing

## 4.21 ORM (Object-Relational Mapping)

An ORM lets you work with your database using code instead of writing SQL queries.

**Without ORM (raw SQL):**

```sql
SELECT * FROM users WHERE email = 'alice@example.com';
```

**With ORM (JavaScript/TypeScript example with Prisma):**

```typescript
const user = await prisma.user.findUnique({
  where: { email: 'alice@example.com' }
});
```

**Benefits:**
- Write code in your programming language, not SQL
- Auto-complete and type safety
- Database-agnostic (switch databases without rewriting queries)
- Built-in protection against SQL injection

**Popular ORMs:**

| ORM | Language | Database |
|-----|----------|----------|
| Prisma | TypeScript | PostgreSQL, MySQL, SQLite, MongoDB |
| Sequelize | JavaScript | PostgreSQL, MySQL, SQLite |
| TypeORM | TypeScript | PostgreSQL, MySQL, SQLite |
| SQLAlchemy | Python | PostgreSQL, MySQL, SQLite, many more |
| Django ORM | Python | PostgreSQL, MySQL, SQLite, many more |
| Hibernate | Java | PostgreSQL, MySQL, Oracle, many more |
| Mongoose | JavaScript | MongoDB |

## 4.22 Database Migrations

Migrations are version-controlled changes to your database schema. Instead of manually creating or altering tables, you write migration files that describe the change.

**Example:**

```sql
-- Migration 001: Create users table
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Migration 002: Add role column
ALTER TABLE users ADD COLUMN role VARCHAR(50) DEFAULT 'user';

-- Migration 003: Create tasks table
CREATE TABLE tasks (
  id SERIAL PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  user_id INTEGER REFERENCES users(id)
);
```

**Why migrations matter:**
- Track every schema change in version control
- Apply changes consistently across all environments
- Roll back mistakes
- Multiple developers can apply the same changes

## 4.23 CRUD

CRUD stands for the four basic operations on any data:

| Operation | HTTP Method | SQL | Description |
|-----------|-------------|-----|-------------|
| **C**reate | POST | INSERT | Add a new record |
| **R**ead | GET | SELECT | Retrieve one or more records |
| **U**pdate | PUT/PATCH | UPDATE | Modify an existing record |
| **D**elete | DELETE | DELETE | Remove a record |

Almost every feature in your application is a CRUD operation on some data.

## 4.24 Deployment

Deployment is the process of making your application available to users on the internet.

**Development** (your machine) -> **Staging** (test server) -> **Production** (live server)

| Environment | URL Example | Purpose |
|------------|-------------|---------|
| Development | localhost:3000 | Build and test locally |
| Staging | staging.myapp.com | Test in production-like environment |
| Production | myapp.com | Live users access this |

## 4.25 DNS (Domain Name System)

DNS translates human-readable domain names into IP addresses.

When you type `myapp.com`:
1. Browser asks DNS: "What IP address is myapp.com?"
2. DNS responds: "192.0.2.1"
3. Browser connects to 192.0.2.1

**In deployment:** You point your domain name (e.g., myapp.com) to your hosting provider's IP address. This is done in your domain registrar's DNS settings.

## 4.26 HTTPS

HTTPS is HTTP with encryption. It ensures:
- Data cannot be read by others in transit (privacy)
- Data has not been tampered with (integrity)
- The server is who it claims to be (authentication)

**In production:** HTTPS is mandatory. Services like Vercel, Netlify, and Cloudflare provide free SSL certificates automatically.

**In development:** Your browser shows a warning for `https://localhost` because there's no real certificate. This is normal.

> **Rule:** Never send passwords or tokens over plain HTTP in production.

---




# 5. System Architecture

This section shows exactly how every part of your application connects.

## 5.1 Complete Request-Response Flow

```
User clicks "Save" in browser
    |
    v
Frontend JavaScript
    |  Creates HTTP request: POST /api/items
    |  Headers: { Authorization: "Bearer <jwt>", Content-Type: "application/json" }
    |  Body: { "title": "Buy groceries", "priority": "high" }
    v
HTTP Request travels over network
    |
    v
Backend Server (e.g., Express.js on port 8080)
    |
    v
CORS Middleware
    |  Checks: Is this request from an allowed origin?
    |  If not -> respond with error
    |  If yes -> pass to next middleware
    v
Auth Middleware
    |  Extracts JWT from Authorization header
    |  Verifies signature
    |  Extracts user ID from payload
    |  If invalid -> respond with 401
    |  If valid -> attach user to request, pass to next
    v
Validation Middleware
    |  Checks: Is the request body valid?
    |  Is "title" present? Is "priority" one of allowed values?
    |  If invalid -> respond with 400
    |  If valid -> pass to controller
    v
Controller
    |  Calls the appropriate service function
    v
Service (Business Logic)
    |  Applies business rules:
    |  - Does this user have permission to create items?
    |  - Does this item violate any constraints?
    |  - Should any side effects be triggered?
    v
Repository / ORM
    |  Translates to SQL: INSERT INTO items (title, priority, user_id) VALUES (?, ?, ?)
    v
Database (PostgreSQL)
    |  Stores the record
    |  Returns the created record with auto-generated id
    v
Response flows back up the chain:
    Database -> Repository -> Service -> Controller -> Response middleware -> HTTP response -> Frontend
    |
    v
Frontend receives:
    Status: 201 Created
    Body: { "id": 42, "title": "Buy groceries", "priority": "high", "created_at": "2026-08-15T10:30:00Z" }
    |
    v
Frontend updates UI:
    - Adds new item to the list
    - Shows success message
    - Clears the form
```

## 5.2 Authentication Flow

```
REGISTRATION:
    Frontend                    Backend                     Database
       |                           |                           |
       |-- POST /api/auth/register ->                         |
       |   { name, email, password } |                        |
       |                           |-- Hash password          |
       |                           |   (bcrypt, 10 rounds)    |
       |                           |-- INSERT INTO users      |
       |                           |   (name, email, hash)    |
       |                           |<-- user created ---------|
       |                           |-- Generate JWT           |
       |                           |   { userId, role, exp }  |
       |<-- 201 { token, user } ---|                          |
       |                           |                           |
    Login:
       |                           |                           |
       |-- POST /api/auth/login -->|                           |
       |   { email, password }     |                           |
       |                           |-- Find user by email     |
       |                           |   SELECT * FROM users     |
       |                           |   WHERE email = ?         |
       |                           |<-- user record -----------|
       |                           |-- Compare password hash   |
       |                           |-- Generate JWT            |
       |<-- 200 { token, user } ---|                           |
       |                           |                           |
    Authenticated Request:
       |                           |                           |
       |-- GET /api/items -------->|                           |
       |   Header: Bearer <jwt>    |                           |
       |                           |-- Verify JWT signature    |
       |                           |-- Extract userId          |
       |                           |-- SELECT * FROM items     |
       |                           |   WHERE user_id = ?       |
       |                           |<-- items -----------------|
       |<-- 200 [items] -----------|                           |
```

## 5.3 Error Flow

```
ERROR OCCURS at any layer:

    Database: Connection refused
    Repository: Record not found
    Service: Business rule violated
    Controller: Invalid input
    Auth: Token expired
    |
    v
Error is caught and converted to a standard format:
    {
      "success": false,
      "error": {
        "code": "NOT_FOUND",
        "message": "Item with id 42 does not exist"
      }
    }
    |
    v
HTTP Status Code is set:
    400 for validation errors
    401 for authentication errors
    403 for authorization errors
    404 for not found
    409 for conflicts
    500 for unexpected server errors
    |
    v
Frontend receives the error response
    |
    v
Frontend handles it:
    - Displays the error message to the user
    - If 401: redirects to login
    - If 500: shows generic "Something went wrong"
    - Logs the error for debugging
```

## 5.4 Frontend State Flow

```
PAGE LOAD:
    1. User navigates to /dashboard
    2. Router renders Dashboard component
    3. Dashboard component mounts
    4. useEffect triggers API call: GET /api/dashboard
    5. While waiting: show loading spinner
    6. Response arrives:
       - Success: store data in state, render items
       - Error (401): redirect to login
       - Error (other): show error message
    7. User sees the dashboard with their data

USER ACTION (e.g., create item):
    1. User fills form and clicks "Save"
    2. onSubmit handler fires
    3. Set loading state to true (show spinner on button)
    4. Send POST /api/items with form data
    5. Response arrives:
       - Success: add new item to state list, clear form, show success toast
       - Error: show error message, keep form data so user can fix it
    6. Set loading state to false
```

## 5.5 Mermaid Architecture Diagram

```mermaid
graph TB
    subgraph Client["Client (Browser/Mobile)"]
        UI["UI Components"]
        State["State Management"]
        API_Client["API Client (fetch/axios)"]
    end

    subgraph Server["Backend Server"]
        Router["Routes"]
        Middleware["Middleware Stack"]
        Controller["Controllers"]
        Service["Services"]
        Repository["Repositories"]
    end

    subgraph Data["Data Layer"]
        ORM["ORM (Prisma/Sequelize)"]
        DB["Database (PostgreSQL)"]
    end

    subgraph External["External Services"]
        Auth["Auth Provider"]
        Email["Email Service"]
        Storage["File Storage"]
    end

    UI --> State
    State --> API_Client
    API_Client -->|HTTP Request| Router
    Router --> Middleware
    Middleware --> Controller
    Controller --> Service
    Service --> Repository
    Repository --> ORM
    ORM --> DB
    Service -.-> Auth
    Service -.-> Email
    Service -.-> Storage
```

## 5.6 Layered Architecture Rules

| Rule | Explanation |
|------|-------------|
| Frontend never queries the database directly | Always go through the API |
| Controller never contains business logic | It only parses input and calls the service |
| Service never knows about HTTP | It works with plain data, not requests/responses |
| Repository never contains business logic | It only translates between code and database |
| Dependencies flow downward | Controller -> Service -> Repository -> Database. Never reverse. |

**Why these rules matter:** Each layer can be tested, replaced, and understood independently. You can swap the database without changing the frontend. You can swap the frontend without changing the backend. You can test business logic without a database.

---




# 6. Project Folder Structure

A well-organized project saves time and prevents confusion. Here is a professional, scalable structure.

## 6.1 Root Structure

```
my-project/
â”œâ”€â”€ frontend/               # Frontend application (React, Vue, etc.)
â”œâ”€â”€ backend/                # Backend application (Express, Django, etc.)
â”œâ”€â”€ docs/                   # Documentation
â”œâ”€â”€ scripts/                # Utility scripts (deploy, seed, etc.)
â”œâ”€â”€ .gitignore              # Files Git should ignore
â”œâ”€â”€ .env.example            # Template for environment variables
â”œâ”€â”€ docker-compose.yml      # Docker configuration (Section 26)
â”œâ”€â”€ README.md               # Project overview and setup guide
â””â”€â”€ LICENSE                 # Software license
```

## 6.2 Frontend Structure

```
frontend/
â”œâ”€â”€ public/                         # Static files served as-is
â”‚   â”œâ”€â”€ index.html                  # HTML entry point
â”‚   â”œâ”€â”€ favicon.ico                 # Browser tab icon
â”‚   â””â”€â”€ assets/                     # Images, fonts, etc.
â”‚
â”œâ”€â”€ src/                            # Source code (you edit these)
â”‚   â”œâ”€â”€ main.tsx                    # Application entry point
â”‚   â”œâ”€â”€ App.tsx                     # Root component, routing setup
â”‚   â”‚
â”‚   â”œâ”€â”€ components/                 # Reusable UI components
â”‚   â”‚   â”œâ”€â”€ ui/                     # Generic UI primitives (Button, Input, Modal)
â”‚   â”‚   â”‚   â”œâ”€â”€ Button.tsx
â”‚   â”‚   â”‚   â”œâ”€â”€ Input.tsx
â”‚   â”‚   â”‚   â”œâ”€â”€ Modal.tsx
â”‚   â”‚   â”‚   â”œâ”€â”€ Spinner.tsx
â”‚   â”‚   â”‚   â””â”€â”€ index.ts            # Barrel export
â”‚   â”‚   â”œâ”€â”€ layout/                 # Layout components (Header, Sidebar, Footer)
â”‚   â”‚   â”‚   â”œâ”€â”€ Header.tsx
â”‚   â”‚   â”‚   â”œâ”€â”€ Sidebar.tsx
â”‚   â”‚   â”‚   â”œâ”€â”€ Footer.tsx
â”‚   â”‚   â”‚   â””â”€â”€ MainLayout.tsx
â”‚   â”‚   â””â”€â”€ shared/                 # Domain-specific reusable components
â”‚   â”‚       â”œâ”€â”€ ItemCard.tsx
â”‚   â”‚       â”œâ”€â”€ SearchBar.tsx
â”‚   â”‚       â””â”€â”€ Pagination.tsx
â”‚   â”‚
â”‚   â”œâ”€â”€ pages/                      # Route-level components (one per URL)
â”‚   â”‚   â”œâ”€â”€ HomePage.tsx
â”‚   â”‚   â”œâ”€â”€ LoginPage.tsx
â”‚   â”‚   â”œâ”€â”€ RegisterPage.tsx
â”‚   â”‚   â”œâ”€â”€ DashboardPage.tsx
â”‚   â”‚   â”œâ”€â”€ ItemListPage.tsx
â”‚   â”‚   â”œâ”€â”€ ItemDetailPage.tsx
â”‚   â”‚   â””â”€â”€ NotFoundPage.tsx
â”‚   â”‚
â”‚   â”œâ”€â”€ services/                   # API communication
â”‚   â”‚   â”œâ”€â”€ api.ts                  # Axios/fetch instance with base config
â”‚   â”‚   â”œâ”€â”€ authService.ts          # Login, register, logout, token management
â”‚   â”‚   â”œâ”€â”€ itemService.ts          # CRUD operations for items
â”‚   â”‚   â””â”€â”€ userService.ts          # User profile operations
â”‚   â”‚
â”‚   â”œâ”€â”€ hooks/                      # Custom React hooks
â”‚   â”‚   â”œâ”€â”€ useAuth.ts              # Authentication state and methods
â”‚   â”‚   â”œâ”€â”€ useItems.ts             # Item fetching and management
â”‚   â”‚   â””â”€â”€ usePagination.ts        # Pagination logic
â”‚   â”‚
â”‚   â”œâ”€â”€ store/                      # State management
â”‚   â”‚   â”œâ”€â”€ authSlice.ts            # Auth state (Redux/Zustand)
â”‚   â”‚   â”œâ”€â”€ itemSlice.ts            # Item state
â”‚   â”‚   â””â”€â”€ store.ts                # Store configuration
â”‚   â”‚
â”‚   â”œâ”€â”€ types/                      # TypeScript type definitions
â”‚   â”‚   â”œâ”€â”€ user.ts                 # User types
â”‚   â”‚   â”œâ”€â”€ item.ts                 # Item types
â”‚   â”‚   â””â”€â”€ api.ts                  # API response types
â”‚   â”‚
â”‚   â”œâ”€â”€ utils/                      # Utility functions
â”‚   â”‚   â”œâ”€â”€ formatDate.ts           # Date formatting
â”‚   â”‚   â”œâ”€â”€ validators.ts           # Form validation rules
â”‚   â”‚   â””â”€â”€ constants.ts            # App-wide constants
â”‚   â”‚
â”‚   â”œâ”€â”€ styles/                     # Global styles
â”‚   â”‚   â”œâ”€â”€ globals.css
â”‚   â”‚   â””â”€â”€ variables.css
â”‚   â”‚
â”‚   â””â”€â”€ __tests__/                  # Frontend tests
â”‚       â”œâ”€â”€ components/
â”‚       â”œâ”€â”€ pages/
â”‚       â””â”€â”€ services/
â”‚
â”œâ”€â”€ .env                            # Environment variables (git-ignored)
â”œâ”€â”€ .env.example                    # Template for .env
â”œâ”€â”€ index.html                      # Vite entry point
â”œâ”€â”€ package.json                    # Dependencies and scripts
â”œâ”€â”€ tsconfig.json                   # TypeScript configuration
â”œâ”€â”€ vite.config.ts                  # Build tool configuration
â””â”€â”€ tailwind.config.js              # Styling configuration (if using Tailwind)
```

**Key decisions explained:**

| Directory | Why It Exists | What NOT to Put Here |
|-----------|--------------|---------------------|
| `components/ui/` | Generic building blocks (Button, Input) that know nothing about your domain | Business logic, API calls |
| `components/layout/` | App shell that wraps all pages (header, sidebar, footer) | Individual page content |
| `components/shared/` | Components used in multiple pages but specific to your domain | Components used in only one page |
| `pages/` | One component per route. Each page orchestrates components and API calls | Reusable UI components |
| `services/` | All API communication in one place. Never call fetch/axios from components directly | Business logic, UI code |
| `hooks/` | Reusable logic extracted from components | UI rendering |
| `store/` | Global state that many components need (auth status, theme) | Local component state |
| `types/` | TypeScript definitions shared between services, hooks, and components | Implementation code |

## 6.3 Backend Structure

```
backend/
â”œâ”€â”€ src/
â”‚   â”œâ”€â”€ index.ts                    # Application entry point
â”‚   â”‚
â”‚   â”œâ”€â”€ config/                     # Configuration
â”‚   â”‚   â”œâ”€â”€ database.ts             # Database connection setup
â”‚   â”‚   â”œâ”€â”€ cors.ts                 # CORS configuration
â”‚   â”‚   â””â”€â”€ environment.ts          # Environment variable loading
â”‚   â”‚
â”‚   â”œâ”€â”€ routes/                     # Route definitions
â”‚   â”‚   â”œâ”€â”€ auth.routes.ts          # Auth endpoints
â”‚   â”‚   â”œâ”€â”€ user.routes.ts          # User endpoints
â”‚   â”‚   â”œâ”€â”€ item.routes.ts          # Item endpoints
â”‚   â”‚   â””â”€â”€ index.ts                # Route aggregator
â”‚   â”‚
â”‚   â”œâ”€â”€ controllers/                # Request/response handling
â”‚   â”‚   â”œâ”€â”€ auth.controller.ts      # Auth request handling
â”‚   â”‚   â”œâ”€â”€ user.controller.ts      # User request handling
â”‚   â”‚   â””â”€â”€ item.controller.ts      # Item request handling
â”‚   â”‚
â”‚   â”œâ”€â”€ services/                   # Business logic
â”‚   â”‚   â”œâ”€â”€ auth.service.ts         # Auth logic (hash, verify, token)
â”‚   â”‚   â”œâ”€â”€ user.service.ts         # User business rules
â”‚   â”‚   â””â”€â”€ item.service.ts         # Item business rules
â”‚   â”‚
â”‚   â”œâ”€â”€ repositories/               # Database access
â”‚   â”‚   â”œâ”€â”€ user.repository.ts      # User database queries
â”‚   â”‚   â””â”€â”€ item.repository.ts      # Item database queries
â”‚   â”‚
â”‚   â”œâ”€â”€ models/                     # Database models (ORM schemas)
â”‚   â”‚   â”œâ”€â”€ user.model.ts
â”‚   â”‚   â””â”€â”€ item.model.ts
â”‚   â”‚
â”‚   â”œâ”€â”€ middleware/                  # Express/middleware functions
â”‚   â”‚   â”œâ”€â”€ auth.middleware.ts       # JWT verification
â”‚   â”‚   â”œâ”€â”€ validation.middleware.ts # Input validation
â”‚   â”‚   â”œâ”€â”€ error.middleware.ts      # Global error handler
â”‚   â”‚   â”œâ”€â”€ cors.middleware.ts       # CORS headers
â”‚   â”‚   â””â”€â”€ logger.middleware.ts     # Request logging
â”‚   â”‚
â”‚   â”œâ”€â”€ utils/                      # Utility functions
â”‚   â”‚   â”œâ”€â”€ password.ts             # Hash and compare passwords
â”‚   â”‚   â”œâ”€â”€ jwt.ts                  # Generate and verify tokens
â”‚   â”‚   â”œâ”€â”€ errors.ts               # Custom error classes
â”‚   â”‚   â””â”€â”€ logger.ts               # Logger configuration
â”‚   â”‚
â”‚   â”œâ”€â”€ types/                      # TypeScript types
â”‚   â”‚   â”œâ”€â”€ express.d.ts            # Extend Express types
â”‚   â”‚   â”œâ”€â”€ user.types.ts
â”‚   â”‚   â””â”€â”€ item.types.ts
â”‚   â”‚
â”‚   â””â”€â”€ __tests__/                  # Backend tests
â”‚       â”œâ”€â”€ auth.test.ts
â”‚       â”œâ”€â”€ items.test.ts
â”‚       â””â”€â”€ setup.ts
â”‚
â”œâ”€â”€ prisma/ or migrations/          # Database schema and migrations
â”‚   â”œâ”€â”€ schema.prisma               # Database schema definition
â”‚   â””â”€â”€ migrations/                 # Migration history
â”‚       â””â”€â”€ 20260815_create_users/
â”‚           â””â”€â”€ migration.sql
â”‚
â”œâ”€â”€ .env                            # Environment variables (git-ignored)
â”œâ”€â”€ .env.example                    # Template for .env
â”œâ”€â”€ package.json                    # Dependencies and scripts
â”œâ”€â”€ tsconfig.json                   # TypeScript configuration
â””â”€â”€ Dockerfile                      # Docker build instructions (Section 26)
```

**Key decisions explained:**

| Directory | Why It Exists | What NOT to Put Here |
|-----------|--------------|---------------------|
| `routes/` | Maps URLs to controllers. Thin files, no logic. | Business logic, database queries |
| `controllers/` | Parses request data (params, body, query), calls service, sends response. | Business logic, database queries |
| `services/` | Core business logic. Knows about rules, not HTTP. | HTTP parsing, database syntax |
| `repositories/` | Database queries. Knows about tables and columns. | Business rules |
| `models/` | ORM schema definitions. Maps code to database tables. | Business logic |
| `middleware/` | Functions that run before controllers. Auth, validation, logging. | Specific route logic |
| `utils/` | Pure functions with no side effects. Password hashing, token generation. | State, database access |

## 6.4 Why This Separation Matters

**Without separation (bad):**

```
// Everything in one file:
app.post('/api/items', (req, res) => {
  // Parse input
  // Validate
  // Check permissions
  // Hash data
  // Save to database
  // Send email
  // Return response
  // Handle errors
  // Log
});
```

This file will grow to 500+ lines. Changes require understanding everything. Testing is impossible without the full stack.

**With separation (good):**

```
// Route: 1 line - maps URL to controller
router.post('/items', authMiddleware, itemController.create);

// Controller: 5 lines - parses input, calls service, sends response
// Service: 20 lines - business logic
// Repository: 10 lines - database query
// Middleware: varies - cross-cutting concerns
```

Each file has one responsibility. You can test the service without a database. You can change the database without changing the service.

---




# 7. Initializing the Project

This section walks through creating the project from an empty folder with exact commands.

## 7.1 Create the Project Root

Open your terminal and run:

```bash
# Create the project folder
mkdir my-project

# Enter the folder
cd my-project

# Initialize Git
git init

# Create a .gitignore file
# (This tells Git which files to ignore)
```

Create `.gitignore` in the project root:

```gitignore
# Dependencies
node_modules/
.pnp.*
.yarn/

# Environment variables
.env
.env.local
.env.*.local

# Build outputs
dist/
build/
.next/
out/

# IDE
.vscode/
.idea/
*.swp
*.swo
*~

# OS
.DS_Store
Thumbs.db
desktop.ini

# Logs
*.log
npm-debug.log*

# Testing
coverage/

# Database
*.db
*.sqlite

# Docker
docker-compose.override.yml
```

## 7.2 Create the Frontend

```bash
# Create React + TypeScript app with Vite (fast build tool)
npm create vite@latest frontend -- --template react-ts

# Enter frontend directory
cd frontend

# Install dependencies
npm install

# Verify it runs
npm run dev

# You should see:
#   VITE v5.x.x  ready in 300 ms
#   -> Local: http://localhost:5173/

# Press Ctrl+C to stop

# Return to project root
cd ..
```

**What just happened:**
- `npm create vite@latest` downloads and runs Vite's project scaffolding tool
- `--template react-ts` tells it to use React with TypeScript
- `npm install` downloads all the libraries the project needs (stored in `node_modules/`)
- `npm run dev` starts the development server

**Verify the frontend:**

Open your browser and go to `http://localhost:5173/`. You should see a Vite + React welcome page. This confirms the frontend is working.

## 7.3 Create the Backend

```bash
# Create backend directory
mkdir backend
cd backend

# Initialize npm package
npm init -y

# Install core dependencies
npm install express cors dotenv

# Install TypeScript and types
npm install -D typescript ts-node @types/node @types/express @types/cors tsx

# Initialize TypeScript config
npx tsc --init

# Create source directory
mkdir src

# Create entry point file
echo "console.log('Server starting...');" > src/index.ts
```

**What each dependency does:**

| Package | Purpose | Used In |
|---------|---------|---------|
| `express` | HTTP server framework | Backend |
| `cors` | Cross-Origin Resource Sharing middleware | Backend |
| `dotenv` | Loads .env files into process.env | Backend |
| `typescript` | TypeScript compiler | Development |
| `tsx` / `ts-node` | Runs TypeScript directly without compiling | Development |
| `@types/*` | TypeScript type definitions | Development |

**Add scripts to `package.json`:**

Open `backend/package.json` and add these scripts:

```json
{
  "scripts": {
    "dev": "tsx watch src/index.ts",
    "build": "tsc",
    "start": "node dist/index.js",
    "test": "vitest",
    "migrate": "npx prisma migrate dev",
    "seed": "npx tsx src/seed.ts"
  }
}
```

**Configure TypeScript:**

Open `backend/tsconfig.json` and set:

```json
{
  "compilerOptions": {
    "target": "ES2022",
    "module": "NodeNext",
    "moduleResolution": "NodeNext",
    "outDir": "dist",
    "rootDir": "src",
    "strict": true,
    "esModuleInterop": true,
    "skipLibCheck": true,
    "forceConsistentCasingInFileNames": true,
    "resolveJsonModule": true,
    "declaration": true,
    "declarationMap": true,
    "sourceMap": true
  },
  "include": ["src/**/*"],
  "exclude": ["node_modules", "dist"]
}
```

**Create the basic server:**

`backend/src/index.ts`:

```typescript
import express from "express";
import cors from "cors";
import dotenv from "dotenv";

dotenv.config();

const app = express();
const PORT = process.env.PORT || 8080;

// Middleware
app.use(cors());
app.use(express.json());

// Health check
app.get("/api/health", (_req, res) => {
  res.json({ status: "ok", timestamp: new Date().toISOString() });
});

// Start server
app.listen(PORT, () => {
  console.log(`Server running on http://localhost:${PORT}`);
});
```

**Start the backend:**

```bash
cd backend
npm run dev

# You should see:
# Server running on http://localhost:8080
```

**Verify:**

Open another terminal:

```bash
curl http://localhost:8080/api/health
# Expected: {"status":"ok","timestamp":"2026-08-15T..."}
```

## 7.4 Create the Database

```bash
# Connect to PostgreSQL
psql -U postgres

# Inside psql:
CREATE DATABASE myproject;
\q
```

**Verify the database exists:**

```bash
psql -U postgres -c "\l"
# You should see "myproject" in the list
```

## 7.5 Install ORM (Prisma)

```bash
cd backend

# Install Prisma
npm install prisma @prisma/client

# Initialize Prisma (creates prisma/ directory)
npx prisma init
```

This creates:
- `prisma/schema.prisma` - Database schema definition
- `.env` - Contains `DATABASE_URL`

**Configure the database connection:**

Open `.env` in the `backend/` directory:

```
DATABASE_URL="postgresql://postgres:your_password@localhost:5432/myproject?schema=public"
PORT=8080
JWT_SECRET="change-this-to-a-long-random-string"
NODE_ENV=development
```

Replace `your_password` with your actual PostgreSQL password.

## 7.6 Project Structure at This Point

```
my-project/
â”œâ”€â”€ frontend/
â”‚   â”œâ”€â”€ node_modules/
â”‚   â”œâ”€â”€ src/
â”‚   â”œâ”€â”€ package.json
â”‚   â””â”€â”€ ...
â”œâ”€â”€ backend/
â”‚   â”œâ”€â”€ node_modules/
â”‚   â”œâ”€â”€ prisma/
â”‚   â”‚   â””â”€â”€ schema.prisma
â”‚   â”œâ”€â”€ src/
â”‚   â”‚   â””â”€â”€ index.ts
â”‚   â”œâ”€â”€ .env
â”‚   â”œâ”€â”€ package.json
â”‚   â””â”€â”€ tsconfig.json
â”œâ”€â”€ .gitignore
â””â”€â”€ README.md
```

## 7.7 Running Everything Together

You need two terminals running simultaneously:

**Terminal 1 - Backend:**

```bash
cd backend
npm run dev
# Server running on http://localhost:8080
```

**Terminal 2 - Frontend:**

```bash
cd frontend
npm run dev
# Frontend running on http://localhost:5173
```

Open `http://localhost:5173` in your browser. Your app is now running.

> **Tip:** In VS Code, you can open multiple terminals by clicking the `+` icon in the terminal panel.

## 7.8 Common Setup Problems

| Problem | Cause | Fix |
|---------|-------|-----|
| "port 5173 already in use" | Another process is using the port | Kill it: `npx kill-port 5173` or `lsof -ti:5173 \| xargs kill` |
| "port 8080 already in use" | Another process is using the port | Kill it: `npx kill-port 8080` |
| "Cannot find module" | Dependency not installed | Run `npm install` in that directory |
| "psql: command not found" | PostgreSQL not in PATH | Add PostgreSQL bin folder to your system PATH |
| "ECONNREFUSED" | Database not running | Start PostgreSQL service |
| "Module not found" in TypeScript | Wrong import paths | Check tsconfig.json paths and file extensions |

---




# 8. Environment Variables

Environment variables store configuration that changes between environments (development, staging, production). They keep secrets out of your code.

## 8.1 What Are Environment Variables?

Environment variables are key-value pairs available to your application at runtime. They are NOT part of your source code.

**Why they exist:**

| Scenario | Without Env Vars (Bad) | With Env Vars (Good) |
|----------|----------------------|---------------------|
| Database URL | Hardcoded in source code (visible to everyone) | Stored in .env (git-ignored) |
| API secret key | Committed to Git (security risk) | Set on the server only |
| Port number | Different in dev vs production | Different .env per environment |

## 8.2 The .env File

Create `.env` in your backend root:

```
# Server
PORT=8080
NODE_ENV=development

# Database
DATABASE_URL="postgresql://postgres:password@localhost:5432/myproject?schema=public"

# Authentication
JWT_SECRET="a-long-random-string-at-least-32-characters"
JWT_EXPIRES_IN="1h"

# Frontend URL (for CORS)
FRONTEND_URL="http://localhost:5173"

# Third-party services (example)
# SMTP_HOST="smtp.gmail.com"
# SMTP_PORT=587
# SMTP_USER="your-email@gmail.com"
# SMTP_PASS="your-app-password"
```

## 8.3 The .env.example File

Create `.env.example` as a template. This IS committed to Git (it contains no real secrets):

```
# Server
PORT=8080
NODE_ENV=development

# Database
DATABASE_URL="postgresql://postgres:PASSWORD_HERE@localhost:5432/myproject?schema=public"

# Authentication
JWT_SECRET="REPLACE_WITH_A_LONG_RANDOM_STRING"
JWT_EXPIRES_IN="1h"

# Frontend URL
FRONTEND_URL="http://localhost:5173"
```

This tells other developers what variables they need to set, without revealing actual secrets.

## 8.4 How to Use Environment Variables

### Backend (Node.js with dotenv)

```typescript
// At the top of your entry point (index.ts):
import dotenv from "dotenv";
dotenv.config();

// Access anywhere:
const port = process.env.PORT;                    // "8080"
const dbUrl = process.env.DATABASE_URL;           // connection string
const jwtSecret = process.env.JWT_SECRET;         // secret key
const nodeEnv = process.env.NODE_ENV;             // "development"
```

**Best practice:** Create a config file that validates all required variables exist at startup:

`src/config/environment.ts`:

```typescript
function requireEnv(name: string): string {
  const value = process.env[name];
  if (!value) {
    throw new Error(`Missing required environment variable: ${name}`);
  }
  return value;
}

export const config = {
  port: parseInt(process.env.PORT || "8080", 10),
  nodeEnv: process.env.NODE_ENV || "development",
  databaseUrl: requireEnv("DATABASE_URL"),
  jwtSecret: requireEnv("JWT_SECRET"),
  jwtExpiresIn: process.env.JWT_EXPIRES_IN || "1h",
  frontendUrl: process.env.FRONTEND_URL || "http://localhost:5173",
  isProduction: process.env.NODE_ENV === "production",
  isDevelopment: process.env.NODE_ENV === "development",
};
```

Then use `config` everywhere instead of `process.env` directly. This ensures your app fails fast with a clear error message if a variable is missing.

### Frontend (Vite)

Vite exposes variables that start with `VITE_` to the browser:

```
# Frontend .env
VITE_API_URL=http://localhost:8080
VITE_APP_NAME="My App"
```

Access in code:

```typescript
const apiUrl = import.meta.env.VITE_API_URL;  // "http://localhost:8080"
const appName = import.meta.env.VITE_APP_NAME; // "My App"
```

**Important rules for frontend env vars:**

| Rule | Reason |
|------|--------|
| Only `VITE_*` variables are exposed to browser code | Security: process.env contains server secrets |
| Never put JWT_SECRET, DATABASE_URL, etc. in frontend .env | These are server-only secrets |
| Frontend .env is baked in at build time | Changing .env requires rebuilding the frontend |

## 8.5 Environment Configuration Per Environment

### Development (local)

```bash
# backend/.env
PORT=8080
NODE_ENV=development
DATABASE_URL="postgresql://postgres:password@localhost:5432/myproject_dev"
JWT_SECRET="dev-only-secret-do-not-use-in-production"
FRONTEND_URL="http://localhost:5173"
```

### Staging

```bash
# Set on the hosting platform (Railway, Render, Vercel, etc.)
PORT=8080
NODE_ENV=staging
DATABASE_URL="postgresql://user:pass@staging-db.example.com:5432/myproject_staging"
JWT_SECRET="actual-random-string-generated-with-openssl"
FRONTEND_URL="https://staging.myapp.com"
```

### Production

```bash
# Set on the hosting platform
PORT=8080
NODE_ENV=production
DATABASE_URL="postgresql://user:pass@prod-db.example.com:5432/myproject_prod"
JWT_SECRET="another-actual-random-string"
FRONTEND_URL="https://myapp.com"
```

## 8.6 How to Generate Secure Secrets

```bash
# Generate a random 64-character string
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"

# Or on Mac/Linux:
openssl rand -hex 32
```

Use the output as your JWT_SECRET.

## 8.7 Rules for Environment Variables

| Rule | Why |
|------|-----|
| Never commit `.env` to Git | It contains secrets |
| Always commit `.env.example` | Documents what variables are needed |
| Use `requireEnv()` at startup | Fails fast with a clear error if a variable is missing |
| Use different secrets per environment | A leaked dev secret should not affect production |
| Use platform secret managers in production | Vercel, Railway, AWS Secrets Manager, etc. |
| Never log environment variables | They may contain passwords |
| Prefix frontend vars with `VITE_` | Only `VITE_*` are exposed to browser code |

---




# 9. Database Design

Good database design is the foundation of a reliable application. This section teaches you to design schemas that are correct, efficient, and maintainable.

## 9.1 Design Process

1. **Identify entities** - What "things" does your app store?
2. **Define fields** - What data does each entity hold?
3. **Map relationships** - How do entities relate to each other?
4. **Add constraints** - What rules must the data follow?
5. **Plan indexes** - What queries will be frequent?
6. **Create the schema** - Write the actual definition

## 9.2 Example Design: Complete Application Schema

This schema covers common patterns used in most applications. Adapt the entity names to your domain.

### Users Table

```sql
CREATE TABLE users (
    id            SERIAL PRIMARY KEY,
    name          VARCHAR(255) NOT NULL,
    email         VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role          VARCHAR(50) DEFAULT 'user' CHECK (role IN ('user', 'admin', 'moderator')),
    avatar_url    TEXT,
    is_active     BOOLEAN DEFAULT true,
    created_at    TIMESTAMP DEFAULT NOW(),
    updated_at    TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_users_email ON users(email);
```

**Design decisions:**

| Field | Decision | Why |
|-------|----------|-----|
| id | SERIAL (auto-increment) | Simple, fast, guaranteed unique |
| password_hash | VARCHAR(255) NOT NULL | Never store plain text passwords. BCrypt hashes are 60 chars, room for future algorithms |
| role | CHECK constraint | Prevents invalid roles from being inserted |
| is_active | Soft-delete flag | Never truly delete users; disable instead. Preserves referential integrity |
| email | UNIQUE index | Prevents duplicate accounts, fast lookup for login |
| created_at / updated_at | Default NOW() | Automatic timestamps without app code |

### Items Table (Generic Domain Entity)

```sql
CREATE TABLE items (
    id          SERIAL PRIMARY KEY,
    title       VARCHAR(255) NOT NULL,
    description TEXT,
    status      VARCHAR(50) DEFAULT 'active' CHECK (status IN ('draft', 'active', 'completed', 'archived')),
    priority    VARCHAR(20) DEFAULT 'medium' CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
    due_date    DATE,
    user_id     INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at  TIMESTAMP DEFAULT NOW(),
    updated_at  TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_items_user_id ON items(user_id);
CREATE INDEX idx_items_status ON items(status);
CREATE INDEX idx_items_due_date ON items(due_date);
```

**Design decisions:**

| Decision | Why |
|----------|-----|
| `user_id` references users(id) ON DELETE CASCADE | When a user is deleted, their items are also deleted |
| Multiple indexes | user_id and status are frequently filtered; due_date for sorting |
| TEXT for description | Variable length, no limit needed |
| VARCHAR(255) for title | Enforces reasonable length |
| Default values for status and priority | New items start with sensible defaults |

### Tags Table (Many-to-Many)

```sql
CREATE TABLE tags (
    id    SERIAL PRIMARY KEY,
    name  VARCHAR(100) UNIQUE NOT NULL,
    color VARCHAR(7) DEFAULT '#6366f1'
);

CREATE TABLE item_tags (
    item_id INTEGER NOT NULL REFERENCES items(id) ON DELETE CASCADE,
    tag_id  INTEGER NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
    PRIMARY KEY (item_id, tag_id)
);
```

**Why a junction table:** An item can have many tags, and a tag can belong to many items. This is a many-to-many relationship, resolved with a junction table (`item_tags`) containing foreign keys to both tables.

### Activity Log Table

```sql
CREATE TABLE activity_logs (
    id          SERIAL PRIMARY KEY,
    user_id     INTEGER REFERENCES users(id) ON DELETE SET NULL,
    action      VARCHAR(100) NOT NULL,
    entity_type VARCHAR(100),
    entity_id   INTEGER,
    metadata    JSONB,
    ip_address  INET,
    created_at  TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_activity_logs_user ON activity_logs(user_id);
CREATE INDEX idx_activity_logs_created ON activity_logs(created_at);
```

**Design decisions:**

| Decision | Why |
|----------|-----|
| user_id ON DELETE SET NULL | If user is deleted, keep the log but remove the user reference |
| JSONB for metadata | Flexible: stores any additional data per event |
| INET for IP_address | PostgreSQL native type for IP addresses, enables range queries |
| No foreign key on entity_type/entity_id | Logs reference different table types; FK would be impractical |

## 9.3 Entity Relationship Diagram

```mermaid
erDiagram
    USERS ||--o{ ITEMS : owns
    USERS ||--o{ ACTIVITY_LOGS : generates
    ITEMS ||--o{ ITEM_TAGS : has
    TAGS ||--o{ ITEM_TAGS : tagged

    USERS {
        int id PK
        string name
        string email UK
        string password_hash
        string role
        string avatar_url
        boolean is_active
        timestamp created_at
        timestamp updated_at
    }

    ITEMS {
        int id PK
        string title
        text description
        string status
        string priority
        date due_date
        int user_id FK
        timestamp created_at
        timestamp updated_at
    }

    TAGS {
        int id PK
        string name UK
        string color
    }

    ITEM_TAGS {
        int item_id FK
        int tag_id FK
    }

    ACTIVITY_LOGS {
        int id PK
        int user_id FK
        string action
        string entity_type
        int entity_id
        jsonb metadata
        inet ip_address
        timestamp created_at
    }
```

## 9.4 Design Principles

| Principle | Rule | Example |
|-----------|------|---------|
| Normalization | Each piece of data stored in one place | Don't store user name in the items table; use user_id foreign key |
| Referential integrity | Foreign keys must reference valid records | ON DELETE CASCADE or ON DELETE SET NULL |
| Appropriate data types | Use the right type for each field | DATE for dates, BOOLEAN for flags, INTEGER for counts |
| Constraints | Enforce rules at the database level | CHECK constraints, UNIQUE, NOT NULL |
| Indexes on foreign keys | Speed up JOIN queries | Every foreign key should have an index |
| Indexes on frequently queried fields | Speed up WHERE and ORDER BY | Status, email, created_at |
| Timestamps on every table | Track when records are created and modified | created_at, updated_at |
| No SELECT * | Always specify columns in queries | `SELECT id, name FROM users` not `SELECT * FROM users` |

---




# 10. Database Setup

This section covers connecting your backend to the database and creating the schema.

## 10.1 Prisma Schema

With Prisma, you define your schema in `prisma/schema.prisma`:

```prisma
generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

model User {
  id           Int       @id @default(autoincrement())
  name         String
  email        String    @unique
  passwordHash String    @map("password_hash")
  role         String    @default("user")
  avatarUrl    String?   @map("avatar_url")
  isActive     Boolean   @default(true) @map("is_active")
  createdAt    DateTime  @default(now()) @map("created_at")
  updatedAt    DateTime  @updatedAt @map("updated_at")

  items          Item[]
  activityLogs   ActivityLog[]

  @@map("users")
}

model Item {
  id          Int       @id @default(autoincrement())
  title       String
  description String?
  status      String    @default("active")
  priority    String    @default("medium")
  dueDate     DateTime? @map("due_date")
  userId      Int       @map("user_id")
  createdAt   DateTime  @default(now()) @map("created_at")
  updatedAt   DateTime  @updatedAt @map("updated_at")

  user     User      @relation(fields: [userId], references: [id], onDelete: Cascade)
  tags     ItemTag[]

  @@index([userId])
  @@index([status])
  @@index([dueDate])
  @@map("items")
}

model Tag {
  id    Int     @id @default(autoincrement())
  name  String  @unique
  color String  @default("#6366f1")

  items ItemTag[]

  @@map("tags")
}

model ItemTag {
  itemId Int @map("item_id")
  tagId  Int @map("tag_id")

  item Item @relation(fields: [itemId], references: [id], onDelete: Cascade)
  tag  Tag  @relation(fields: [tagId], references: [id], onDelete: Cascade)

  @@id([itemId, tagId])
  @@map("item_tags")
}

model ActivityLog {
  id         Int      @id @default(autoincrement())
  userId     Int?     @map("user_id")
  action     String
  entityType String?  @map("entity_type")
  entityId   Int?     @map("entity_id")
  metadata   Json?
  ipAddress  String?  @map("ip_address")
  createdAt  DateTime @default(now()) @map("created_at")

  user User? @relation(fields: [userId], references: [id], onDelete: SetNull)

  @@index([userId])
  @@index([createdAt])
  @@map("activity_logs")
}
```

## 10.2 Run Migrations

```bash
cd backend

# Create the first migration (creates all tables)
npx prisma migrate dev --name init

# Generate the Prisma client (auto-generated TypeScript code)
npx prisma generate
```

**What happened:**
1. Prisma read your schema.prisma file
2. Generated SQL to create all tables with correct types, constraints, and indexes
3. Applied the SQL to your database
4. Recorded the migration in `prisma/migrations/`
5. Generated TypeScript types that match your schema

## 10.3 Connect Backend to Database

`backend/src/config/database.ts`:

```typescript
import { PrismaClient } from "@prisma/client";

const globalForPrisma = globalThis as unknown as { prisma: PrismaClient };

// In development, reuse the client to avoid creating too many connections
// during hot-reload. In production, create a new client.
export const prisma =
  globalForPrisma.prisma ||
  new PrismaClient({
    log: process.env.NODE_ENV === "development" ? ["query", "error", "warn"] : ["error"],
  });

if (process.env.NODE_ENV !== "production") globalForPrisma.prisma = prisma;
```

Update your entry point to connect at startup:

`backend/src/index.ts`:

```typescript
import express from "express";
import cors from "cors";
import dotenv from "dotenv";
import { prisma } from "./config/database";

dotenv.config();

const app = express();
const PORT = process.env.PORT || 8080;

app.use(cors({ origin: process.env.FRONTEND_URL }));
app.use(express.json());

app.get("/api/health", async (_req, res) => {
  try {
    await prisma.$queryRaw`SELECT 1`;
    res.json({ status: "ok", database: "connected" });
  } catch (error) {
    res.status(500).json({ status: "error", database: "disconnected" });
  }
});

// Graceful shutdown
process.on("SIGTERM", async () => {
  await prisma.$disconnect();
  process.exit(0);
});

app.listen(PORT, () => {
  console.log(`Server running on http://localhost:${PORT}`);
});
```

## 10.4 Seed Data

Seed data populates the database with initial records for development.

`backend/src/seed.ts`:

```typescript
import { PrismaClient } from "@prisma/client";
import bcrypt from "bcrypt";

const prisma = new PrismaClient();

async function main() {
  // Clean existing data
  await prisma.activityLog.deleteMany();
  await prisma.itemTag.deleteMany();
  await prisma.tag.deleteMany();
  await prisma.item.deleteMany();
  await prisma.user.deleteMany();

  // Create users
  const passwordHash = await bcrypt.hash("password123", 10);

  const admin = await prisma.user.create({
    data: {
      name: "Admin User",
      email: "admin@example.com",
      passwordHash,
      role: "admin",
    },
  });

  const user = await prisma.user.create({
    data: {
      name: "Regular User",
      email: "user@example.com",
      passwordHash,
      role: "user",
    },
  });

  // Create tags
  const urgentTag = await prisma.tag.create({
    data: { name: "Urgent", color: "#ef4444" },
  });

  const workTag = await prisma.tag.create({
    data: { name: "Work", color: "#3b82f6" },
  });

  const personalTag = await prisma.tag.create({
    data: { name: "Personal", color: "#22c55e" },
  });

  // Create items
  await prisma.item.createMany({
    data: [
      { title: "Complete project proposal", status: "active", priority: "high", userId: admin.id },
      { title: "Review pull requests", status: "active", priority: "medium", userId: admin.id },
      { title: "Buy groceries", status: "draft", priority: "low", userId: user.id },
      { title: "Schedule dentist appointment", status: "active", priority: "medium", userId: user.id },
    ],
  });

  console.log("Seed data created successfully");
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
```

**Run the seed:**

```bash
npx tsx src/seed.ts
```

## 10.5 Verify with Prisma Studio

```bash
npx prisma studio
```

Opens a browser UI where you can browse all tables and records. Verify that your seed data appears correctly.

## 10.6 Database Operations Reference

| Task | Command |
|------|---------|
| Create migration after schema change | `npx prisma migrate dev --name description` |
| Apply pending migrations (production) | `npx prisma migrate deploy` |
| Reset database (delete all data, re-run migrations) | `npx prisma migrate reset` |
| Regenerate Prisma client | `npx prisma generate` |
| Open database browser | `npx prisma studio` |
| View SQL of pending migration | Check `prisma/migrations/` folder |

---




# 11. Backend Architecture

This section explains each layer of the backend and provides the implementation.

## 11.1 Application Entry Point

`backend/src/index.ts`:

```typescript
import express from "express";
import cors from "cors";
import dotenv from "dotenv";
import { prisma } from "./config/database";
import { config } from "./config/environment";
import { errorHandler } from "./middleware/error.middleware";
import { logger } from "./middleware/logger.middleware";
import { routes } from "./routes";

dotenv.config();

const app = express();

// Global middleware
app.use(cors({ origin: config.frontendUrl, credentials: true }));
app.use(express.json({ limit: "10mb" }));
app.use(logger);

// Health check
app.get("/api/health", async (_req, res) => {
  try {
    await prisma.$queryRaw`SELECT 1`;
    res.json({ status: "ok", database: "connected", timestamp: new Date().toISOString() });
  } catch {
    res.status(500).json({ status: "error", database: "disconnected" });
  }
});

// API routes
app.use("/api", routes);

// 404 handler
app.use((_req, res) => {
  res.status(404).json({ success: false, error: { code: "NOT_FOUND", message: "Route not found" } });
});

// Global error handler (must be last)
app.use(errorHandler);

// Start server
app.listen(config.port, () => {
  console.log(`Server running on http://localhost:${config.port}`);
  console.log(`Environment: ${config.nodeEnv}`);
});

// Graceful shutdown
process.on("SIGTERM", async () => {
  console.log("Shutting down...");
  await prisma.$disconnect();
  process.exit(0);
});
```

## 11.2 Route Definitions

`backend/src/routes/index.ts`:

```typescript
import { Router } from "express";
import { authRoutes } from "./auth.routes";
import { userRoutes } from "./user.routes";
import { itemRoutes } from "./item.routes";

const router = Router();

router.use("/auth", authRoutes);
router.use("/users", userRoutes);
router.use("/items", itemRoutes);

export { router as routes };
```

`backend/src/routes/auth.routes.ts`:

```typescript
import { Router } from "express";
import { authController } from "../controllers/auth.controller";

const router = Router();

router.post("/register", authController.register);
router.post("/login", authController.login);
router.get("/me", authController.getMe); // Requires auth middleware

export { router as authRoutes };
```

`backend/src/routes/item.routes.ts`:

```typescript
import { Router } from "express";
import { itemController } from "../controllers/item.controller";
import { authenticate } from "../middleware/auth.middleware";
import { validate } from "../middleware/validation.middleware";
import { createItemSchema, updateItemSchema } from "../schemas/item.schema";

const router = Router();

// All item routes require authentication
router.use(authenticate);

router.get("/", itemController.getAll);
router.get("/:id", itemController.getById);
router.post("/", validate(createItemSchema), itemController.create);
router.put("/:id", validate(updateItemSchema), itemController.update);
router.delete("/:id", itemController.delete);

export { router as itemRoutes };
```

## 11.3 Controllers

Controllers parse request data and call services. They contain NO business logic.

`backend/src/controllers/auth.controller.ts`:

```typescript
import { Request, Response, NextFunction } from "express";
import { authService } from "../services/auth.service";

export const authController = {
  async register(req: Request, res: Response, next: NextFunction) {
    try {
      const { name, email, password } = req.body;
      const result = await authService.register({ name, email, password });
      res.status(201).json({ success: true, data: result });
    } catch (error) {
      next(error);
    }
  },

  async login(req: Request, res: Response, next: NextFunction) {
    try {
      const { email, password } = req.body;
      const result = await authService.login({ email, password });
      res.json({ success: true, data: result });
    } catch (error) {
      next(error);
    }
  },

  async getMe(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = (req as any).userId; // Set by auth middleware
      const user = await authService.getMe(userId);
      res.json({ success: true, data: user });
    } catch (error) {
      next(error);
    }
  },
};
```

**Pattern:** Every controller method wraps in try/catch and calls `next(error)` on failure. This ensures the global error handler catches everything consistently.

`backend/src/controllers/item.controller.ts`:

```typescript
import { Request, Response, NextFunction } from "express";
import { itemService } from "../services/item.service";

export const itemController = {
  async getAll(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = (req as any).userId;
      const { status, priority, search, page, limit } = req.query;
      const result = await itemService.getAll(userId, {
        status: status as string,
        priority: priority as string,
        search: search as string,
        page: Number(page) || 1,
        limit: Number(limit) || 20,
      });
      res.json({ success: true, data: result });
    } catch (error) {
      next(error);
    }
  },

  async getById(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = (req as any).userId;
      const item = await itemService.getById(userId, Number(req.params.id));
      res.json({ success: true, data: item });
    } catch (error) {
      next(error);
    }
  },

  async create(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = (req as any).userId;
      const item = await itemService.create(userId, req.body);
      res.status(201).json({ success: true, data: item });
    } catch (error) {
      next(error);
    }
  },

  async update(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = (req as any).userId;
      const item = await itemService.update(userId, Number(req.params.id), req.body);
      res.json({ success: true, data: item });
    } catch (error) {
      next(error);
    }
  },

  async delete(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = (req as any).userId;
      await itemService.delete(userId, Number(req.params.id));
      res.status(204).send();
    } catch (error) {
      next(error);
    }
  },
};
```

## 11.4 Services

Services contain business logic. They know about rules but not HTTP.

`backend/src/services/auth.service.ts`:

```typescript
import bcrypt from "bcrypt";
import { prisma } from "../config/database";
import { config } from "../config/environment";
import { AppError } from "../utils/errors";
import { generateToken } from "../utils/jwt";

export const authService = {
  async register(data: { name: string; email: string; password: string }) {
    // Check if email already exists
    const existing = await prisma.user.findUnique({ where: { email: data.email } });
    if (existing) {
      throw new AppError("CONFLICT", "Email already registered", 409);
    }

    // Validate password strength
    if (data.password.length < 8) {
      throw new AppError("VALIDATION_ERROR", "Password must be at least 8 characters", 400);
    }

    // Hash password
    const passwordHash = await bcrypt.hash(data.password, 12);

    // Create user
    const user = await prisma.user.create({
      data: {
        name: data.name,
        email: data.email,
        passwordHash,
      },
    });

    // Generate token
    const token = generateToken({ userId: user.id, role: user.role });

    return {
      token,
      user: { id: user.id, name: user.name, email: user.email, role: user.role },
    };
  },

  async login(data: { email: string; password: string }) {
    // Find user
    const user = await prisma.user.findUnique({ where: { email: data.email } });
    if (!user) {
      throw new AppError("UNAUTHORIZED", "Invalid email or password", 401);
    }

    if (!user.isActive) {
      throw new AppError("FORBIDDEN", "Account has been deactivated", 403);
    }

    // Verify password
    const valid = await bcrypt.compare(data.password, user.passwordHash);
    if (!valid) {
      throw new AppError("UNAUTHORIZED", "Invalid email or password", 401);
    }

    // Generate token
    const token = generateToken({ userId: user.id, role: user.role });

    return {
      token,
      user: { id: user.id, name: user.name, email: user.email, role: user.role },
    };
  },

  async getMe(userId: number) {
    const user = await prisma.user.findUnique({
      where: { id: userId },
      select: { id: true, name: true, email: true, role: true, avatarUrl: true, createdAt: true },
    });

    if (!user) {
      throw new AppError("NOT_FOUND", "User not found", 404);
    }

    return user;
  },
};
```

`backend/src/services/item.service.ts`:

```typescript
import { prisma } from "../config/database";
import { AppError } from "../utils/errors";

export const itemService = {
  async getAll(
    userId: number,
    filters: { status?: string; priority?: string; search?: string; page: number; limit: number }
  ) {
    const where: any = { userId };

    if (filters.status) where.status = filters.status;
    if (filters.priority) where.priority = filters.priority;
    if (filters.search) {
      where.OR = [
        { title: { contains: filters.search, mode: "insensitive" } },
        { description: { contains: filters.search, mode: "insensitive" } },
      ];
    }

    const [items, total] = await Promise.all([
      prisma.item.findMany({
        where,
        include: { tags: { include: { tag: true } } },
        orderBy: { createdAt: "desc" },
        skip: (filters.page - 1) * filters.limit,
        take: filters.limit,
      }),
      prisma.item.count({ where }),
    ]);

    return {
      items,
      pagination: {
        page: filters.page,
        limit: filters.limit,
        total,
        totalPages: Math.ceil(total / filters.limit),
      },
    };
  },

  async getById(userId: number, itemId: number) {
    const item = await prisma.item.findFirst({
      where: { id: itemId, userId },
      include: { tags: { include: { tag: true } } },
    });

    if (!item) {
      throw new AppError("NOT_FOUND", "Item not found", 404);
    }

    return item;
  },

  async create(userId: number, data: { title: string; description?: string; priority?: string; dueDate?: string }) {
    const item = await prisma.item.create({
      data: {
        title: data.title,
        description: data.description,
        priority: data.priority || "medium",
        dueDate: data.dueDate ? new Date(data.dueDate) : null,
        userId,
      },
    });

    return item;
  },

  async update(userId: number, itemId: number, data: any) {
    // Verify ownership
    const existing = await prisma.item.findFirst({ where: { id: itemId, userId } });
    if (!existing) {
      throw new AppError("NOT_FOUND", "Item not found", 404);
    }

    const item = await prisma.item.update({
      where: { id: itemId },
      data: {
        ...(data.title && { title: data.title }),
        ...(data.description !== undefined && { description: data.description }),
        ...(data.status && { status: data.status }),
        ...(data.priority && { priority: data.priority }),
        ...(data.dueDate !== undefined && { dueDate: data.dueDate ? new Date(data.dueDate) : null }),
      },
    });

    return item;
  },

  async delete(userId: number, itemId: number) {
    const existing = await prisma.item.findFirst({ where: { id: itemId, userId } });
    if (!existing) {
      throw new AppError("NOT_FOUND", "Item not found", 404);
    }

    await prisma.item.delete({ where: { id: itemId } });
  },
};
```

## 11.5 Middleware

`backend/src/middleware/auth.middleware.ts`:

```typescript
import { Request, Response, NextFunction } from "express";
import { verifyToken } from "../utils/jwt";
import { AppError } from "../utils/errors";

export function authenticate(req: Request, _res: Response, next: NextFunction) {
  const authHeader = req.headers.authorization;

  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return next(new AppError("UNAUTHORIZED", "Missing or invalid authorization header", 401));
  }

  const token = authHeader.split(" ")[1];

  try {
    const payload = verifyToken(token);
    (req as any).userId = payload.userId;
    (req as any).userRole = payload.role;
    next();
  } catch {
    next(new AppError("UNAUTHORIZED", "Invalid or expired token", 401));
  }
}

export function authorize(...roles: string[]) {
  return (req: Request, _res: Response, next: NextFunction) => {
    const userRole = (req as any).userRole;
    if (!roles.includes(userRole)) {
      return next(new AppError("FORBIDDEN", "You do not have permission to perform this action", 403));
    }
    next();
  };
}
```

`backend/src/middleware/validation.middleware.ts`:

```typescript
import { Request, Response, NextFunction } from "express";
import { ZodSchema } from "zod";
import { AppError } from "../utils/errors";

export function validate(schema: ZodSchema) {
  return (req: Request, _res: Response, next: NextFunction) => {
    const result = schema.safeParse(req.body);
    if (!result.success) {
      const errors = result.error.flatten().fieldErrors;
      return next(new AppError("VALIDATION_ERROR", "Invalid request data", 400, errors));
    }
    req.body = result.data; // Replace with validated/sanitized data
    next();
  };
}
```

`backend/src/middleware/error.middleware.ts`:

```typescript
import { Request, Response, NextFunction } from "express";
import { AppError } from "../utils/errors";
import { config } from "../config/environment";

export function errorHandler(err: Error, _req: Request, res: Response, _next: NextFunction) {
  if (err instanceof AppError) {
    return res.status(err.statusCode).json({
      success: false,
      error: { code: err.code, message: err.message, details: err.details },
    });
  }

  // Unexpected errors
  console.error("Unhandled error:", err);

  return res.status(500).json({
    success: false,
    error: {
      code: "INTERNAL_ERROR",
      message: config.isDevelopment ? err.message : "An unexpected error occurred",
    },
  });
}
```

`backend/src/middleware/logger.middleware.ts`:

```typescript
import { Request, Response, NextFunction } from "express";

export function logger(req: Request, res: Response, next: NextFunction) {
  const start = Date.now();

  res.on("finish", () => {
    const duration = Date.now() - start;
    const log = `${req.method} ${req.originalUrl} ${res.statusCode} ${duration}ms`;
    if (res.statusCode >= 400) {
      console.error(log);
    } else {
      console.log(log);
    }
  });

  next();
}
```

## 11.6 Utilities

`backend/src/utils/errors.ts`:

```typescript
export class AppError extends Error {
  constructor(
    public code: string,
    message: string,
    public statusCode: number = 500,
    public details?: any
  ) {
    super(message);
    this.name = "AppError";
  }
}
```

`backend/src/utils/jwt.ts`:

```typescript
import jwt from "jsonwebtoken";
import { config } from "../config/environment";

interface TokenPayload {
  userId: number;
  role: string;
}

export function generateToken(payload: TokenPayload): string {
  return jwt.sign(payload, config.jwtSecret, { expiresIn: config.jwtExpiresIn });
}

export function verifyToken(token: string): TokenPayload {
  return jwt.verify(token, config.jwtSecret) as TokenPayload;
}
```

---




# 12. Building the API

This section documents every API endpoint with request/response examples.

## 12.1 API Response Format

Every response follows this consistent structure:

**Success:**

```json
{
  "success": true,
  "data": { ... }
}
```

**Error:**

```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid request data",
    "details": {
      "email": ["Email is required"],
      "password": ["Password must be at least 8 characters"]
    }
  }
}
```

## 12.2 API Endpoint Reference

### Authentication

| Method | Endpoint | Auth | Purpose | Request Body | Success Response |
|--------|----------|------|---------|-------------|-----------------|
| POST | /api/auth/register | No | Create account | `{ name, email, password }` | 201: `{ token, user }` |
| POST | /api/auth/login | No | Log in | `{ email, password }` | 200: `{ token, user }` |
| GET | /api/auth/me | Yes | Get current user | - | 200: `{ user }` |

**POST /api/auth/register**

Request:
```json
{
  "name": "Alice Johnson",
  "email": "alice@example.com",
  "password": "securepass123"
}
```

Success (201):
```json
{
  "success": true,
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIs...",
    "user": {
      "id": 1,
      "name": "Alice Johnson",
      "email": "alice@example.com",
      "role": "user"
    }
  }
}
```

Error (409):
```json
{
  "success": false,
  "error": {
    "code": "CONFLICT",
    "message": "Email already registered"
  }
}
```

Error (400):
```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid request data",
    "details": {
      "password": ["Password must be at least 8 characters"]
    }
  }
}
```

**POST /api/auth/login**

Request:
```json
{
  "email": "alice@example.com",
  "password": "securepass123"
}
```

Success (200):
```json
{
  "success": true,
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIs...",
    "user": {
      "id": 1,
      "name": "Alice Johnson",
      "email": "alice@example.com",
      "role": "user"
    }
  }
}
```

### Items (All require Authentication)

| Method | Endpoint | Query Params | Purpose | Request Body | Success Response |
|--------|----------|-------------|---------|-------------|-----------------|
| GET | /api/items | status, priority, search, page, limit | List items | - | 200: `{ items, pagination }` |
| GET | /api/items/:id | - | Get one item | - | 200: `{ item }` |
| POST | /api/items | - | Create item | `{ title, description?, priority?, dueDate? }` | 201: `{ item }` |
| PUT | /api/items/:id | - | Update item | `{ title?, description?, status?, priority?, dueDate? }` | 200: `{ item }` |
| DELETE | /api/items/:id | - | Delete item | - | 204: (empty) |

**GET /api/items?status=active&priority=high&page=1&limit=10**

Success (200):
```json
{
  "success": true,
  "data": {
    "items": [
      {
        "id": 1,
        "title": "Complete project",
        "description": "Finish the proposal",
        "status": "active",
        "priority": "high",
        "dueDate": "2026-08-20T00:00:00.000Z",
        "createdAt": "2026-08-15T10:00:00.000Z",
        "tags": [
          { "tag": { "id": 1, "name": "Work", "color": "#3b82f6" } }
        ]
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 25,
      "totalPages": 3
    }
  }
}
```

**POST /api/items**

Request:
```json
{
  "title": "Review documentation",
  "description": "Review the API documentation for accuracy",
  "priority": "medium",
  "dueDate": "2026-08-25"
}
```

Success (201):
```json
{
  "success": true,
  "data": {
    "id": 5,
    "title": "Review documentation",
    "description": "Review the API documentation for accuracy",
    "status": "draft",
    "priority": "medium",
    "dueDate": "2026-08-25T00:00:00.000Z",
    "userId": 1,
    "createdAt": "2026-08-15T14:30:00.000Z",
    "updatedAt": "2026-08-15T14:30:00.000Z"
  }
}
```

**DELETE /api/items/5**

Success (204): No body returned.

Error (404):
```json
{
  "success": false,
  "error": {
    "code": "NOT_FOUND",
    "message": "Item not found"
  }
}
```

## 12.3 Schema Validation (Zod)

Install Zod for request validation:

```bash
cd backend
npm install zod
```

`backend/src/schemas/item.schema.ts`:

```typescript
import { z } from "zod";

export const createItemSchema = z.object({
  title: z.string().min(1, "Title is required").max(255, "Title must be under 255 characters"),
  description: z.string().optional(),
  priority: z.enum(["low", "medium", "high", "urgent"]).default("medium"),
  dueDate: z.string().datetime().optional(),
  tagIds: z.array(z.number()).optional(),
});

export const updateItemSchema = z.object({
  title: z.string().min(1).max(255).optional(),
  description: z.string().optional(),
  status: z.enum(["draft", "active", "completed", "archived"]).optional(),
  priority: z.enum(["low", "medium", "high", "urgent"]).optional(),
  dueDate: z.string().datetime().nullable().optional(),
  tagIds: z.array(z.number()).optional(),
});
```

---




# 13. Frontend-Backend Integration

This section shows exactly how the frontend communicates with the backend.

## 13.1 API Client Setup

`frontend/src/services/api.ts`:

```typescript
import { config } from "../config";

interface ApiOptions {
  method?: string;
  body?: any;
  headers?: Record<string, string>;
}

class ApiClient {
  private baseUrl: string;

  constructor(baseUrl: string) {
    this.baseUrl = baseUrl;
  }

  private getToken(): string | null {
    return localStorage.getItem("token");
  }

  async request<T>(endpoint: string, options: ApiOptions = {}): Promise<T> {
    const { method = "GET", body, headers = {} } = options;

    const configHeaders: Record<string, string> = {
      "Content-Type": "application/json",
      ...headers,
    };

    const token = this.getToken();
    if (token) {
      configHeaders["Authorization"] = `Bearer ${token}`;
    }

    const response = await fetch(`${this.baseUrl}${endpoint}`, {
      method,
      headers: configHeaders,
      body: body ? JSON.stringify(body) : undefined,
    });

    // Handle 204 No Content (DELETE responses)
    if (response.status === 204) {
      return undefined as T;
    }

    const data = await response.json();

    if (!response.ok) {
      // Handle 401 globally
      if (response.status === 401) {
        localStorage.removeItem("token");
        window.location.href = "/login";
      }

      throw {
        status: response.status,
        code: data.error?.code || "UNKNOWN_ERROR",
        message: data.error?.message || "An error occurred",
        details: data.error?.details,
      };
    }

    return data.data as T;
  }

  get<T>(endpoint: string) {
    return this.request<T>(endpoint, { method: "GET" });
  }

  post<T>(endpoint: string, body: any) {
    return this.request<T>(endpoint, { method: "POST", body });
  }

  put<T>(endpoint: string, body: any) {
    return this.request<T>(endpoint, { method: "PUT", body });
  }

  delete<T>(endpoint: string) {
    return this.request<T>(endpoint, { method: "DELETE" });
  }
}

export const api = new ApiClient(import.meta.env.VITE_API_URL || "http://localhost:8080");
```

## 13.2 Service Layer

Each domain entity gets its own service file.

`frontend/src/services/authService.ts`:

```typescript
import { api } from "./api";

export interface User {
  id: number;
  name: string;
  email: string;
  role: string;
  avatarUrl?: string;
}

export interface AuthResponse {
  token: string;
  user: User;
}

export const authService = {
  async register(name: string, email: string, password: string): Promise<AuthResponse> {
    return api.post<AuthResponse>("/api/auth/register", { name, email, password });
  },

  async login(email: string, password: string): Promise<AuthResponse> {
    return api.post<AuthResponse>("/api/auth/login", { email, password });
  },

  async getMe(): Promise<User> {
    return api.get<User>("/api/auth/me");
  },

  setToken(token: string) {
    localStorage.setItem("token", token);
  },

  getToken(): string | null {
    return localStorage.getItem("token");
  },

  clearToken() {
    localStorage.removeItem("token");
  },

  isLoggedIn(): boolean {
    return !!this.getToken();
  },
};
```

`frontend/src/services/itemService.ts`:

```typescript
import { api } from "./api";

export interface Item {
  id: number;
  title: string;
  description?: string;
  status: string;
  priority: string;
  dueDate?: string;
  createdAt: string;
  tags: { tag: { id: number; name: string; color: string } }[];
}

export interface PaginatedItems {
  items: Item[];
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
}

export interface ItemFilters {
  status?: string;
  priority?: string;
  search?: string;
  page?: number;
  limit?: number;
}

export const itemService = {
  async getAll(filters: ItemFilters = {}): Promise<PaginatedItems> {
    const params = new URLSearchParams();
    Object.entries(filters).forEach(([key, value]) => {
      if (value !== undefined && value !== "") params.append(key, String(value));
    });
    return api.get<PaginatedItems>(`/api/items?${params.toString()}`);
  },

  async getById(id: number): Promise<Item> {
    return api.get<Item>(`/api/items/${id}`);
  },

  async create(data: { title: string; description?: string; priority?: string; dueDate?: string }): Promise<Item> {
    return api.post<Item>("/api/items", data);
  },

  async update(id: number, data: Partial<Item>): Promise<Item> {
    return api.put<Item>(`/api/items/${id}`, data);
  },

  async delete(id: number): Promise<void> {
    return api.delete<void>(`/api/items/${id}`);
  },
};
```

## 13.3 Authentication State (React Context)

`frontend/src/contexts/AuthContext.tsx`:

```tsx
import { createContext, useContext, useState, useEffect, ReactNode } from "react";
import { authService, User } from "../services/authService";

interface AuthContextType {
  user: User | null;
  loading: boolean;
  login: (email: string, password: string) => Promise<void>;
  register: (name: string, email: string, password: string) => Promise<void>;
  logout: () => void;
}

const AuthContext = createContext<AuthContextType | undefined>(undefined);

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);

  // Check for existing token on mount
  useEffect(() => {
    async function loadUser() {
      const token = authService.getToken();
      if (token) {
        try {
          const userData = await authService.getMe();
          setUser(userData);
        } catch {
          authService.clearToken();
        }
      }
      setLoading(false);
    }
    loadUser();
  }, []);

  async function login(email: string, password: string) {
    const response = await authService.login(email, password);
    authService.setToken(response.token);
    setUser(response.user);
  }

  async function register(name: string, email: string, password: string) {
    const response = await authService.register(name, email, password);
    authService.setToken(response.token);
    setUser(response.user);
  }

  function logout() {
    authService.clearToken();
    setUser(null);
  }

  return (
    <AuthContext.Provider value={{ user, loading, login, register, logout }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const context = useContext(AuthContext);
  if (!context) throw new Error("useAuth must be used within AuthProvider");
  return context;
}
```

## 13.4 Protected Routes

`frontend/src/components/ProtectedRoute.tsx`:

```tsx
import { Navigate } from "react-router-dom";
import { useAuth } from "../contexts/AuthContext";
import { Spinner } from "./ui/Spinner";

export function ProtectedRoute({ children }: { children: React.ReactNode }) {
  const { user, loading } = useAuth();

  if (loading) return <Spinner />;
  if (!user) return <Navigate to="/login" replace />;

  return <>{children}</>;
}
```

## 13.5 Login Page

`frontend/src/pages/LoginPage.tsx`:

```tsx
import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { useAuth } from "../contexts/AuthContext";

export function LoginPage() {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);
  const { login } = useAuth();
  const navigate = useNavigate();

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    setError("");
    setLoading(true);

    try {
      await login(email, password);
      navigate("/dashboard");
    } catch (err: any) {
      setError(err.message || "Login failed");
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="min-h-screen flex items-center justify-center bg-gray-50">
      <div className="w-full max-w-md p-8 bg-white rounded-lg shadow">
        <h1 className="text-2xl font-bold text-center mb-6">Welcome Back</h1>

        {error && (
          <div className="mb-4 p-3 bg-red-50 text-red-700 rounded">{error}</div>
        )}

        <form onSubmit={handleSubmit} className="space-y-4">
          <div>
            <label className="block text-sm font-medium mb-1">Email</label>
            <input
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              required
              className="w-full p-2 border rounded focus:ring-2 focus:ring-blue-500"
            />
          </div>

          <div>
            <label className="block text-sm font-medium mb-1">Password</label>
            <input
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              required
              className="w-full p-2 border rounded focus:ring-2 focus:ring-blue-500"
            />
          </div>

          <button
            type="submit"
            disabled={loading}
            className="w-full p-2 bg-blue-600 text-white rounded hover:bg-blue-700 disabled:opacity-50"
          >
            {loading ? "Logging in..." : "Login"}
          </button>
        </form>
      </div>
    </div>
  );
}
```

## 13.6 Dashboard Page (with Items)

`frontend/src/pages/DashboardPage.tsx`:

```tsx
import { useState, useEffect } from "react";
import { itemService, Item } from "../services/itemService";
import { useAuth } from "../contexts/AuthContext";

export function DashboardPage() {
  const { user, logout } = useAuth();
  const [items, setItems] = useState<Item[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [search, setSearch] = useState("");
  const [statusFilter, setStatusFilter] = useState("");
  const [showCreateForm, setShowCreateForm] = useState(false);

  useEffect(() => {
    loadItems();
  }, [statusFilter, search]);

  async function loadItems() {
    try {
      setLoading(true);
      const result = await itemService.getAll({
        status: statusFilter || undefined,
        search: search || undefined,
      });
      setItems(result.items);
    } catch (err: any) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  }

  async function handleDelete(id: number) {
    if (!confirm("Delete this item?")) return;
    try {
      await itemService.delete(id);
      setItems(items.filter((item) => item.id !== id));
    } catch (err: any) {
      setError(err.message);
    }
  }

  async function handleCreate(data: { title: string; description?: string; priority?: string }) {
    try {
      const newItem = await itemService.create(data);
      setItems([newItem, ...items]);
      setShowCreateForm(false);
    } catch (err: any) {
      setError(err.message);
    }
  }

  return (
    <div className="max-w-4xl mx-auto p-6">
      <div className="flex justify-between items-center mb-6">
        <h1 className="text-2xl font-bold">Dashboard</h1>
        <div className="flex items-center gap-4">
          <span className="text-gray-600">Hello, {user?.name}</span>
          <button onClick={logout} className="text-sm text-red-600 hover:underline">
            Logout
          </button>
        </div>
      </div>

      {error && <div className="mb-4 p-3 bg-red-50 text-red-700 rounded">{error}</div>}

      {/* Filters */}
      <div className="flex gap-4 mb-6">
        <input
          type="text"
          placeholder="Search items..."
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          className="flex-1 p-2 border rounded"
        />
        <select value={statusFilter} onChange={(e) => setStatusFilter(e.target.value)} className="p-2 border rounded">
          <option value="">All Status</option>
          <option value="draft">Draft</option>
          <option value="active">Active</option>
          <option value="completed">Completed</option>
        </select>
        <button
          onClick={() => setShowCreateForm(!showCreateForm)}
          className="px-4 py-2 bg-blue-600 text-white rounded hover:bg-blue-700"
        >
          + New Item
        </button>
      </div>

      {/* Create Form */}
      {showCreateForm && <CreateItemForm onSubmit={handleCreate} onCancel={() => setShowCreateForm(false)} />}

      {/* Items List */}
      {loading ? (
        <div className="text-center py-8 text-gray-500">Loading...</div>
      ) : items.length === 0 ? (
        <div className="text-center py-8 text-gray-500">No items found. Create one!</div>
      ) : (
        <div className="space-y-3">
          {items.map((item) => (
            <div key={item.id} className="p-4 border rounded-lg flex justify-between items-start">
              <div>
                <h3 className="font-semibold">{item.title}</h3>
                {item.description && <p className="text-gray-600 text-sm mt-1">{item.description}</p>}
                <div className="flex gap-2 mt-2">
                  <span className="text-xs px-2 py-1 bg-gray-100 rounded">{item.status}</span>
                  <span className="text-xs px-2 py-1 bg-blue-50 text-blue-700 rounded">{item.priority}</span>
                  {item.tags.map((t) => (
                    <span key={t.tag.id} className="text-xs px-2 py-1 rounded" style={{ backgroundColor: t.tag.color + "20", color: t.tag.color }}>
                      {t.tag.name}
                    </span>
                  ))}
                </div>
              </div>
              <button onClick={() => handleDelete(item.id)} className="text-red-500 hover:text-red-700 text-sm">
                Delete
              </button>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}

function CreateItemForm({ onSubmit, onCancel }: { onSubmit: (data: any) => void; onCancel: () => void }) {
  const [title, setTitle] = useState("");
  const [description, setDescription] = useState("");
  const [priority, setPriority] = useState("medium");

  function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    onSubmit({ title, description, priority });
  }

  return (
    <form onSubmit={handleSubmit} className="p-4 border rounded-lg bg-gray-50 mb-6 space-y-3">
      <input type="text" placeholder="Title" value={title} onChange={(e) => setTitle(e.target.value)} required className="w-full p-2 border rounded" />
      <textarea placeholder="Description (optional)" value={description} onChange={(e) => setDescription(e.target.value)} className="w-full p-2 border rounded" rows={2} />
      <select value={priority} onChange={(e) => setPriority(e.target.value)} className="p-2 border rounded">
        <option value="low">Low</option>
        <option value="medium">Medium</option>
        <option value="high">High</option>
      </select>
      <div className="flex gap-2">
        <button type="submit" className="px-4 py-2 bg-green-600 text-white rounded">Create</button>
        <button type="button" onClick={onCancel} className="px-4 py-2 bg-gray-300 rounded">Cancel</button>
      </div>
    </form>
  );
}
```

## 13.7 Router Setup

`frontend/src/App.tsx`:

```tsx
import { BrowserRouter, Routes, Route, Navigate } from "react-router-dom";
import { AuthProvider, useAuth } from "./contexts/AuthContext";
import { ProtectedRoute } from "./components/ProtectedRoute";
import { LoginPage } from "./pages/LoginPage";
import { RegisterPage } from "./pages/RegisterPage";
import { DashboardPage } from "./pages/DashboardPage";
import { NotFoundPage } from "./pages/NotFoundPage";

function PublicRoute({ children }: { children: React.ReactNode }) {
  const { user, loading } = useAuth();
  if (loading) return <div>Loading...</div>;
  if (user) return <Navigate to="/dashboard" replace />;
  return <>{children}</>;
}

export default function App() {
  return (
    <AuthProvider>
      <BrowserRouter>
        <Routes>
          <Route path="/login" element={<PublicRoute><LoginPage /></PublicRoute>} />
          <Route path="/register" element={<PublicRoute><RegisterPage /></PublicRoute>} />
          <Route path="/dashboard" element={<ProtectedRoute><DashboardPage /></ProtectedRoute>} />
          <Route path="/" element={<Navigate to="/dashboard" replace />} />
          <Route path="*" element={<NotFoundPage />} />
        </Routes>
      </BrowserRouter>
    </AuthProvider>
  );
}
```

---




# 14. Authentication

Authentication verifies identity. This section covers the complete flow.

## 14.1 Registration Flow

1. User enters name, email, password on the register form
2. Frontend sends POST /api/auth/register with the data
3. Backend validates input with Zod
4. Backend checks if email is already taken
5. Backend hashes password with bcrypt (12 rounds)
6. Backend creates user in database
7. Backend generates JWT containing userId and role
8. Backend responds with token and user data
9. Frontend stores token in localStorage
10. Frontend redirects to dashboard

## 14.2 Login Flow

1. User enters email and password
2. Frontend sends POST /api/auth/login
3. Backend finds user by email
4. Backend compares password hash with bcrypt
5. If valid, generates JWT and responds
6. Frontend stores token, updates state, redirects to dashboard

## 14.3 Password Hashing

Never store plain-text passwords. Use bcrypt:

```typescript
import bcrypt from "bcrypt";

// Hash (during registration):
const hash = await bcrypt.hash(plaintextPassword, 12);
// 12 = salt rounds. Higher = slower but more secure. 10-12 is standard.

// Verify (during login):
const isValid = await bcrypt.compare(plaintextPassword, storedHash);
// Returns true if the password matches
```

Why bcrypt: it is slow by design (prevents brute-force), automatically salts (prevents rainbow tables), and is widely trusted.

## 14.4 JWT Implementation

```typescript
import jwt from "jsonwebtoken";

// Generate token:
const token = jwt.sign(
  { userId: user.id, role: user.role },
  process.env.JWT_SECRET,
  { expiresIn: "1h" }
);

// Verify token:
const payload = jwt.verify(token, process.env.JWT_SECRET);
// Returns { userId: 1, role: "user", iat: ..., exp: ... }
```

## 14.5 Token Expiration

Set a reasonable expiration: 1 hour for access tokens. For longer sessions, implement refresh tokens (advanced topic).

If a token expires, the backend returns 401. The frontend should redirect to login.

## 14.6 What NOT to Do

| Bad Practice | Why |
|-------------|-----|
| Store passwords in plain text | If database leaks, all accounts are compromised |
| Use MD5 or SHA-256 for passwords | Too fast, vulnerable to brute-force and rainbow tables |
| Send passwords in URL parameters | Logged in browser history and server logs |
| Store JWT in localStorage (without considerations) | Vulnerable to XSS. HttpOnly cookies are more secure |
| Use short or guessable JWT secrets | Tokens can be forged |
| Never expire tokens | Stolen tokens give permanent access |

---

# 15. Authorization

Authorization controls what authenticated users can do.

## 15.1 Role-Based Access Control (RBAC)

Assign roles to users. Each endpoint checks if the user's role permits the action.

```typescript
// Middleware for role checking:
function authorize(...allowedRoles: string[]) {
  return (req, res, next) => {
    const userRole = req.userRole;
    if (!allowedRoles.includes(userRole)) {
      return res.status(403).json({
        success: false,
        error: { code: "FORBIDDEN", message: "Insufficient permissions" }
      });
    }
    next();
  };
}

// Usage in routes:
router.delete("/users/:id", authenticate, authorize("admin"), deleteUser);
router.get("/admin/dashboard", authenticate, authorize("admin"), adminDashboard);
```

## 15.2 Resource Ownership

Users should only access their own data. Always verify ownership.

```typescript
// In the service:
async getItem(userId: number, itemId: number) {
  const item = await prisma.item.findFirst({
    where: { id: itemId, userId } // Both conditions must match
  });

  if (!item) {
    throw new AppError("NOT_FOUND", "Item not found", 404);
  }

  return item;
}
```

## 15.3 Authorization Rules

| Action | Who Can Do It |
|--------|---------------|
| Create item | Any authenticated user |
| View own items | Owner only |
| View all items | Admin only |
| Edit item | Owner only |
| Delete item | Owner or Admin |
| Delete user | Admin only |
| View admin dashboard | Admin only |

---




# 16. Frontend Architecture

## 16.1 Component Hierarchy

```
App
â”œâ”€â”€ AuthProvider (context)
â”œâ”€â”€ Router
â”‚   â”œâ”€â”€ PublicRoute
â”‚   â”‚   â””â”€â”€ LoginPage / RegisterPage
â”‚   â””â”€â”€ ProtectedRoute
â”‚       â””â”€â”€ MainLayout
â”‚           â”œâ”€â”€ Header
â”‚           â”œâ”€â”€ Sidebar
â”‚           â””â”€â”€ DashboardPage
â”‚               â”œâ”€â”€ SearchBar
â”‚               â”œâ”€â”€ FilterBar
â”‚               â”œâ”€â”€ CreateItemForm
â”‚               â””â”€â”€ ItemList
â”‚                   â””â”€â”€ ItemCard (repeated)
```

## 16.2 State Management Rules

| State Type | Where to Store | Example |
|-----------|---------------|---------|
| Server data | Component state (useState/useEffect) | Items list, user profile |
| UI state | Component state | Modal open, form values, loading flags |
| Global auth state | Context or Zustand | Current user, token |
| URL state | URL params and query strings | Filters, page number, search query |

**Rules:**
- Don't duplicate server state in local state
- Keep state as close to where it's used as possible
- Lift state up only when a parent needs it
- Don't put everything in a global store

## 16.3 Data Fetching Pattern

```typescript
// Every data-fetching component follows this pattern:
function ItemList() {
  const [items, setItems] = useState<Item[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  useEffect(() => {
    async function load() {
      try {
        const data = await itemService.getAll();
        setItems(data.items);
      } catch (err: any) {
        setError(err.message);
      } finally {
        setLoading(false);
      }
    }
    load();
  }, []);

  if (loading) return <Spinner />;
  if (error) return <ErrorMessage message={error} />;
  if (items.length === 0) return <EmptyState message="No items yet" />;
  return <div>{items.map(item => <ItemCard key={item.id} item={item} />)}</div>;
}
```

## 16.4 Loading, Error, and Empty States

Every page that shows data must handle three non-happy states:

| State | What to Show | Why |
|-------|-------------|-----|
| Loading | Spinner or skeleton | User knows something is happening |
| Error | Error message with retry button | User knows what went wrong and can try again |
| Empty | Illustration + CTA | User knows the state is expected, not broken |

---

# 17. Building Screens and UI

## 17.1 Screen Checklist

For every screen, define:

| Property | Description |
|----------|-------------|
| URL | /dashboard, /items/:id, /settings |
| Purpose | What the user accomplishes |
| Components | Which components compose this screen |
| Data | What API calls are needed |
| Actions | What buttons/interactions exist |
| Loading | What the user sees while data loads |
| Empty | What the user sees with no data |
| Error | What the user sees when something fails |
| Responsive | How it behaves on mobile vs desktop |

## 17.2 Common Screens

| Screen | URL | Data Source | Key Actions |
|--------|-----|-------------|-------------|
| Login | /login | None (form only) | Submit credentials |
| Register | /register | None (form only) | Create account |
| Dashboard | /dashboard | GET /api/items | Search, filter, create, delete |
| Item Detail | /items/:id | GET /api/items/:id | Edit, delete |
| Profile | /profile | GET /api/auth/me | Update profile |
| Settings | /settings | GET /api/settings | Update preferences |
| 404 | /* | None | Navigate home |

## 17.3 Responsive Design Principles

| Principle | Implementation |
|-----------|---------------|
| Mobile-first | Design for 320px, scale up |
| Fluid layout | Use percentages, flexbox, grid, not fixed widths |
| Touch targets | Buttons at least 44x44px on mobile |
| Breakpoints | sm:640px, md:768px, lg:1024px, xl:1280px |
| Avoid hover-only interactions | Hover is not available on touch screens |

---

# 18. Forms and Validation

## 18.1 Validation Layers

| Layer | Where | Purpose |
|-------|-------|---------|
| HTML validation | Browser | Basic required/pattern checks (first line of defense) |
| Frontend validation | React state | Immediate feedback before submission |
| Backend validation | Zod/middleware | Server-side enforcement (never trust the frontend) |

## 18.2 Form Pattern

```tsx
function CreateItemForm({ onSubmit }: { onSubmit: (data: any) => void }) {
  const [title, setTitle] = useState("");
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [submitting, setSubmitting] = useState(false);

  function validate(): boolean {
    const newErrors: Record<string, string> = {};
    if (!title.trim()) newErrors.title = "Title is required";
    if (title.length > 255) newErrors.title = "Title must be under 255 characters";
    setErrors(newErrors);
    return Object.keys(newErrors).length === 0;
  }

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    if (!validate()) return;
    setSubmitting(true);
    try {
      await onSubmit({ title });
      setTitle("");
    } catch (err: any) {
      if (err.details) setErrors(err.details); // Backend validation errors
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <form onSubmit={handleSubmit}>
      <input value={title} onChange={e => setTitle(e.target.value)} />
      {errors.title && <span className="text-red-500">{errors.title}</span>}
      <button type="submit" disabled={submitting}>
        {submitting ? "Saving..." : "Save"}
      </button>
    </form>
  );
}
```

## 18.3 Validation Rules

| Field | Rule | Error Message |
|-------|------|---------------|
| Email | Must match email pattern | "Invalid email address" |
| Password | Minimum 8 characters | "Password must be at least 8 characters" |
| Name | Required, 1-255 characters | "Name is required" |
| Title | Required, 1-255 characters | "Title is required" |
| Description | Optional, max 5000 characters | "Description must be under 5000 characters" |

---

# 19. CRUD Operations

## 19.1 Complete CRUD Flow

### Create

```
UI: User fills form, clicks Save
    -> Frontend: Sends POST /api/items with body
        -> Backend: Validates input (Zod)
            -> Service: Applies business rules
                -> Repository: INSERT INTO items ...
                    -> Database: Stores record, returns new ID
                <- Repository: Returns created record
            <- Service: Returns record
        <- Controller: Sends 201 response
    <- Frontend: Adds item to state list, shows success
UI: User sees new item in list
```

### Read (List)

```
UI: User navigates to dashboard
    -> Frontend: Sends GET /api/items?status=active&page=1
        -> Backend: Auth middleware verifies token
            -> Controller: Extracts query params
                -> Service: Builds Prisma query with filters
                    -> Repository: SELECT * FROM items WHERE ...
                        -> Database: Returns matching records
                    <- Repository: Returns items
                <- Service: Formats response with pagination
            <- Controller: Sends 200 response
        <- Frontend: Stores items in state
    <- Frontend: Renders item list
UI: User sees their items
```

### Update

```
UI: User edits title, clicks Save
    -> Frontend: Sends PUT /api/items/42 with body
        -> Backend: Validates input
            -> Service: Verifies ownership (userId matches)
                -> Repository: UPDATE items SET ... WHERE id = 42
                    -> Database: Updates record
                <- Repository: Returns updated record
            <- Service: Returns record
        <- Controller: Sends 200 response
    <- Frontend: Updates item in state list
UI: User sees updated title
```

### Delete

```
UI: User clicks Delete, confirms
    -> Frontend: Sends DELETE /api/items/42
        -> Backend: Auth middleware verifies token
            -> Service: Verifies ownership
                -> Repository: DELETE FROM items WHERE id = 42
                    -> Database: Removes record
                <- Repository: Returns success
            <- Service: Returns void
        <- Controller: Sends 204 response
    <- Frontend: Removes item from state list
UI: User sees item gone from list
```

---

# 20. Error Handling

## 20.1 Backend Error Classes

```typescript
class AppError extends Error {
  constructor(
    public code: string,
    message: string,
    public statusCode: number,
    public details?: any
  ) {
    super(message);
  }
}

// Usage:
throw new AppError("NOT_FOUND", "Item not found", 404);
throw new AppError("VALIDATION_ERROR", "Invalid data", 400, { email: ["Required"] });
throw new AppError("UNAUTHORIZED", "Invalid credentials", 401);
throw new AppError("CONFLICT", "Email already exists", 409);
```

## 20.2 Error Response Format

```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid request data",
    "details": {
      "email": ["Email is required"],
      "password": ["Must be at least 8 characters"]
    }
  }
}
```

## 20.3 Frontend Error Handling

| Error Type | HTTP Status | Frontend Action |
|-----------|-------------|-----------------|
| Validation error | 400 | Show field-level errors |
| Not logged in | 401 | Redirect to login |
| Not allowed | 403 | Show "access denied" |
| Not found | 404 | Show "not found" page |
| Conflict | 409 | Show specific conflict message |
| Server error | 500 | Show "something went wrong" |
| Network error | 0 | Show "no internet connection" |

---




# 21. Security

## 21.1 Security Checklist

| Category | Requirement | Implementation |
|----------|-------------|----------------|
| Passwords | Hashed with bcrypt (12+ rounds) | bcrypt.hash(password, 12) |
| Passwords | Never logged or returned in API | Select fields explicitly, exclude passwordHash |
| Tokens | Signed with strong secret (32+ chars) | jwt.sign with process.env.JWT_SECRET |
| Tokens | Short expiration (1h) | expiresIn: "1h" |
| Input | Validated on backend (Zod) | Validation middleware on every POST/PUT |
| SQL | Parameterized queries (Prisma handles this) | Never concatenate user input into SQL |
| CORS | Only allow trusted origins | cors({ origin: "https://myapp.com" }) |
| HTTPS | Enforce in production | Redirect HTTP to HTTPS |
| Headers | Set security headers | helmet middleware |
| Rate limiting | Prevent brute-force | express-rate-limit |
| Secrets | Never in code or Git | Use .env files and platform secrets |
| Dependencies | Regularly audit | npm audit |

## 21.2 Security Headers (Helmet)

```bash
npm install helmet
```

```typescript
import helmet from "helmet";
app.use(helmet());
```

This sets headers like X-Content-Type-Options, X-Frame-Options, Strict-Transport-Security.

## 21.3 Rate Limiting

```bash
npm install express-rate-limit
```

```typescript
import rateLimit from "express-rate-limit";

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100,                   // 100 requests per window
  message: { success: false, error: { code: "RATE_LIMITED", message: "Too many requests" } }
});

app.use("/api/", limiter);

// Stricter limit for auth endpoints:
const authLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 10, // 10 attempts per 15 minutes
});

app.use("/api/auth/login", authLimiter);
app.use("/api/auth/register", authLimiter);
```

## 21.4 CORS Configuration

```typescript
app.use(cors({
  origin: process.env.FRONTEND_URL, // Only your frontend
  credentials: true,                // Allow cookies/auth headers
  methods: ["GET", "POST", "PUT", "DELETE", "PATCH"],
  allowedHeaders: ["Content-Type", "Authorization"],
}));
```

**Never use `origin: "*"` in production.** This allows any website to make requests to your API.

---

# 22. Testing

## 22.1 Testing Pyramid

```
        /  E2E  \         Few, slow, high confidence
       / Integration \     Some, moderate speed
      /   Unit Tests   \   Many, fast, focused
```

| Level | What | Count | Speed | Confidence |
|-------|------|-------|-------|------------|
| Unit | Individual functions | Many (100+) | Milliseconds | Low-Medium |
| Integration | API endpoints with database | Some (20-50) | Seconds | Medium-High |
| E2E | Complete user journeys | Few (5-10) | Minutes | Highest |

## 22.2 Unit Test Example (Vitest)

```typescript
// backend/src/__tests__/auth.test.ts
import { describe, it, expect } from "vitest";
import { generateToken, verifyToken } from "../utils/jwt";

describe("JWT", () => {
  it("generates a valid token", () => {
    const token = generateToken({ userId: 1, role: "user" });
    expect(typeof token).toBe("string");
    expect(token.split(".")).toHaveLength(3);
  });

  it("verifies a valid token", () => {
    const token = generateToken({ userId: 1, role: "user" });
    const payload = verifyToken(token);
    expect(payload.userId).toBe(1);
    expect(payload.role).toBe("user");
  });

  it("throws on invalid token", () => {
    expect(() => verifyToken("invalid-token")).toThrow();
  });
});
```

## 22.3 Integration Test Example

```typescript
import { describe, it, expect, beforeAll, afterAll } from "vitest";
import request from "supertest";
import app from "../index"; // Your Express app
import { prisma } from "../config/database";

let token: string;

beforeAll(async () => {
  await prisma.item.deleteMany();
  await prisma.user.deleteMany();

  const res = await request(app)
    .post("/api/auth/register")
    .send({ name: "Test", email: "test@test.com", password: "password123" });

  token = res.body.data.token;
});

afterAll(async () => {
  await prisma.$disconnect();
});

describe("Items API", () => {
  it("creates an item", async () => {
    const res = await request(app)
      .post("/api/items")
      .set("Authorization", `Bearer ${token}`)
      .send({ title: "Test item", priority: "high" });

    expect(res.status).toBe(201);
    expect(res.body.data.title).toBe("Test item");
  });

  it("returns 401 without token", async () => {
    const res = await request(app).get("/api/items");
    expect(res.status).toBe(401);
  });

  it("lists items", async () => {
    const res = await request(app)
      .get("/api/items")
      .set("Authorization", `Bearer ${token}`);

    expect(res.status).toBe(200);
    expect(res.body.data.items.length).toBeGreaterThan(0);
  });
});
```

## 22.4 Manual Testing Checklist

| Feature | Test Steps | Expected Result |
|---------|-----------|-----------------|
| Register | Fill valid form, submit | Account created, redirected to dashboard |
| Register duplicate | Submit same email again | Error: "Email already registered" |
| Login | Enter correct credentials | Token received, dashboard shown |
| Login wrong password | Enter wrong password | Error: "Invalid credentials" |
| Create item | Fill form, submit | Item appears in list |
| Edit item | Change title, save | Title updated in list |
| Delete item | Click delete, confirm | Item removed from list |
| Logout | Click logout | Redirected to login |
| Auth expired | Wait 1+ hour, try action | Redirected to login |

---

# 23. API Testing

## 23.1 Using Thunder Client (VS Code)

1. Open Thunder Client tab
2. Create a new request
3. Set method, URL, headers, body
4. Click Send
5. Verify response status and body

## 23.2 Using curl

```bash
# Register
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"name":"Test","email":"test@test.com","password":"password123"}'

# Login
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"password123"}'

# List items (replace TOKEN with actual token)
curl http://localhost:8080/api/items \
  -H "Authorization: Bearer TOKEN"

# Create item
curl -X POST http://localhost:8080/api/items \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer TOKEN" \
  -d '{"title":"New item","priority":"high"}'
```

---

# 24. Git and GitHub

## 24.1 Git Basics

```bash
# Check status
git status

# Stage files
git add .                    # Stage all changed files
git add filename.ext         # Stage one file

# Commit
git commit -m "feat: add user registration"

# Push to GitHub
git push origin main

# Pull latest
git pull origin main
```

## 24.2 Branching Strategy

```bash
# Create a feature branch
git checkout -b feat/user-profile

# Work on the feature...
git add .
git commit -m "feat: add user profile page"

# Merge back to main
git checkout main
git merge feat/user-profile
git push origin main

# Delete the feature branch
git branch -d feat/user-profile
```

## 24.3 Commit Message Convention

```
type(scope): description

feat(auth): add login endpoint
fix(items): correct pagination calculation
docs(readme): update setup instructions
refactor(services): extract validation logic
test(auth): add login failure tests
```

Types: feat, fix, docs, style, refactor, test, chore, perf, ci, build

## 24.4 .gitignore Rules

Always ignore:
- node_modules/
- .env (contains secrets)
- dist/ (build output)
- .DS_Store (OS files)
- *.log (log files)

Never ignore:
- .env.example (template)
- package.json
- Source code files
- Configuration files

---

# 25. Documentation

## 25.1 README Structure

```markdown
# Project Name

Brief description of what this application does.

## Quick Start

1. Install dependencies: `npm install`
2. Set up environment: `cp .env.example .env`
3. Run database migrations: `npx prisma migrate dev`
4. Start the app: `npm run dev`

## Tech Stack
- Frontend: React + TypeScript
- Backend: Express.js + TypeScript
- Database: PostgreSQL

## API Documentation
See API.md

## Project Structure
See STRUCTURE.md

## License
MIT
```

## 25.2 API Documentation

Document every endpoint with:
- Method and URL
- Request body (with types)
- Response format (with examples)
- Error codes
- Authentication requirement

---

# 26. Docker

## 26.1 Dockerfile (Backend)

```dockerfile
# Build stage
FROM node:20-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

# Production stage
FROM node:20-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev
COPY --from=builder /app/dist ./dist
EXPOSE 8080
CMD ["node", "dist/index.js"]
```

## 26.2 Docker Compose

```yaml
version: "3.8"

services:
  db:
    image: postgres:16-alpine
    environment:
      POSTGRES_DB: myproject
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: password
    ports:
      - "5432:5432"
    volumes:
      - pgdata:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 5s
      retries: 5

  backend:
    build: ./backend
    ports:
      - "8080:8080"
    environment:
      DATABASE_URL: postgresql://postgres:password@db:5432/myproject
      JWT_SECRET: your-secret-key
      FRONTEND_URL: http://localhost:5173
      PORT: 8080
    depends_on:
      db:
        condition: service_healthy

  frontend:
    build: ./frontend
    ports:
      - "5173:80"
    environment:
      VITE_API_URL: http://localhost:8080

volumes:
  pgdata:
```

## 26.3 Docker Commands

```bash
# Start everything
docker compose up -d --build

# View logs
docker compose logs -f backend

# Stop everything
docker compose down

# Stop and delete data
docker compose down -v
```

---

# 27. Deployment

## 27.1 Deployment Overview

```
Local Development -> Git Push -> CI/CD Pipeline -> Staging -> Production
```

## 27.2 Deploy Backend to Railway

1. Create account at railway.app
2. Connect your GitHub repository
3. Add a new service from the repo
4. Set environment variables in Railway dashboard
5. Railway auto-deploys on every push to main

## 27.3 Deploy Frontend to Vercel

1. Create account at vercel.com
2. Import your GitHub repository
3. Set framework: Vite
4. Set environment variable: VITE_API_URL = https://your-backend.up.railway.app
5. Deploy

## 27.4 Production Environment Variables

Set these on your hosting platform (not in .env files):

```
NODE_ENV=production
DATABASE_URL=postgresql://...  (from your database host)
JWT_SECRET=actual-strong-secret
FRONTEND_URL=https://yourapp.vercel.app
```

---

# 28. CI/CD Pipelines

## 28.1 GitHub Actions

```yaml
# .github/workflows/ci.yml
name: CI

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    services:
      postgres:
        image: postgres:16
        env:
          POSTGRES_DB: test
          POSTGRES_USER: postgres
          POSTGRES_PASSWORD: test
        ports:
          - 5432:5432
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 20
      - run: cd backend && npm ci
      - run: cd backend && npx prisma migrate deploy
      - run: cd backend && npm test
```

## 28.2 Pipeline Stages

```
Push to Git
    |
    v
Install Dependencies
    |
    v
Lint (check code style)
    |
    v
Type Check (check types)
    |
    v
Run Tests
    |
    v
Build
    |
    v
Deploy to Production
```

---

# 29. Production Readiness

## 29.1 Production Checklist

- [ ] All passwords hashed with bcrypt
- [ ] HTTPS enforced
- [ ] CORS configured for production URL only
- [ ] Rate limiting enabled
- [ ] Environment variables set (not hardcoded)
- [ ] Database backups configured
- [ ] Error logging enabled (Sentry, Datadog, etc.)
- [ ] Health check endpoint exists
- [ ] Graceful shutdown on SIGTERM
- [ ] No console.log in production (use proper logger)
- [ ] Dependencies up to date (npm audit)
- [ ] No secrets in Git history
- [ ] Frontend built and optimized
- [ ] Database migrations run automatically
- [ ] 404 and 500 pages are user-friendly

## 29.2 Logging

```typescript
// Use a structured logger in production:
import winston from "winston";

export const logger = winston.createLogger({
  level: process.env.NODE_ENV === "production" ? "info" : "debug",
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.json()
  ),
  transports: [
    new winston.transports.Console(),
    new winston.transports.File({ filename: "error.log", level: "error" }),
  ],
});
```

---

# 30. Troubleshooting

## 30.1 Common Errors

### Port Already in Use

```
Error: listen EADDRINUSE: address already in use :::8080
```

**Cause:** Another process is using the port.
**Fix:**
```bash
# Find what's using it:
lsof -ti:8080          # Mac/Linux
netstat -ano | findstr :8080  # Windows

# Kill it:
kill -9 <PID>          # Mac/Linux
taskkill /PID <PID> /F  # Windows
```

### Database Connection Refused

```
Error: connect ECONNREFUSED 127.0.0.1:5432
```

**Cause:** PostgreSQL is not running.
**Fix:** Start the PostgreSQL service.

### CORS Error in Browser

```
Access to fetch blocked by CORS policy
```

**Cause:** Backend doesn't allow requests from your frontend URL.
**Fix:** Add your frontend URL to the CORS configuration.

### 401 Unauthorized

```
{"success":false,"error":{"code":"UNAUTHORIZED","message":"Invalid or expired token"}}
```

**Cause:** Token is missing, invalid, or expired.
**Fix:** Re-login to get a new token.

### JWT Secret Mismatch

```
JsonWebTokenError: invalid signature
```

**Cause:** The JWT_SECRET is different between token generation and verification.
**Fix:** Ensure the same JWT_SECRET is used everywhere.

### Prisma Migration Error

```
Error: P3009: The migrations directory is potentially not in sync
```

**Fix:**
```bash
npx prisma migrate reset    # Reset and re-run all migrations
npx prisma migrate dev      # Create a fresh migration
```

---

# 31. End-to-End Walkthrough

Follow these steps in order to build the complete application:

```
Step 1:  Install tools (Node.js, PostgreSQL, VS Code, Git)
Step 2:  Create project folder and initialize Git
Step 3:  Scaffold frontend (Vite + React + TypeScript)
Step 4:  Scaffold backend (Express + TypeScript)
Step 5:  Install backend dependencies (prisma, bcrypt, jsonwebtoken, zod, cors, dotenv)
Step 6:  Configure TypeScript for both projects
Step 7:  Create .env and .env.example files
Step 8:  Design database schema in Prisma
Step 9:  Run migrations and generate Prisma client
Step 10: Build backend config (database.ts, environment.ts)
Step 11: Build utilities (errors.ts, jwt.ts, password.ts)
Step 12: Build middleware (auth, validation, error, logger, cors)
Step 13: Build auth service and controller (register, login, getMe)
Step 14: Build item service and controller (CRUD)
Step 15: Define routes and connect everything
Step 16: Seed the database
Step 17: Test all API endpoints with curl or Thunder Client
Step 18: Build frontend API client (services/api.ts)
Step 19: Build auth service and context on frontend
Step 20: Build login and register pages
Step 21: Build protected route wrapper
Step 22: Build dashboard page with items
Step 23: Build create/edit/delete functionality
Step 24: Add search and filtering
Step 25: Add error handling and loading states
Step 26: Write unit tests
Step 27: Write integration tests
Step 28: Set up Docker Compose
Step 29: Push to GitHub
Step 30: Deploy backend to Railway/Render
Step 31: Deploy frontend to Vercel/Netlify
Step 32: Set production environment variables
Step 33: Verify everything works in production
Step 34: Set up CI/CD pipeline
Step 35: Write documentation
```

---

# 32. Feature Development Workflow

To add a new feature (e.g., "User can add comments to items"):

```
Step 1:  Define the feature
         - What data? (comment: text, userId, itemId, createdAt)
         - What endpoints? (GET /api/items/:id/comments, POST /api/items/:id/comments)

Step 2:  Database change
         - Add Comment model to schema.prisma
         - Run: npx prisma migrate dev --name add-comments

Step 3:  Backend model
         - Types are auto-generated by Prisma

Step 4:  Backend repository/service
         - Create comment.service.ts with CRUD logic

Step 5:  Backend API endpoint
         - Create comment.routes.ts
         - Add to routes/index.ts
         - Add validation schema

Step 6:  Test the endpoint
         - Use curl/Thunder Client to verify

Step 7:  Frontend API client
         - Create commentService.ts

Step 8:  Frontend UI
         - Add CommentList component to item detail page
         - Add CommentForm component

Step 9:  Test
         - Unit test the service
         - Integration test the endpoint
         - Manual test the full flow

Step 10: Git
         - git add .
         - git commit -m "feat(comments): add comments to items"
         - git push
```

---

# 33. Final Project Structure

```
my-project/
â”œâ”€â”€ frontend/
â”‚   â”œâ”€â”€ src/
â”‚   â”‚   â”œâ”€â”€ main.tsx
â”‚   â”‚   â”œâ”€â”€ App.tsx
â”‚   â”‚   â”œâ”€â”€ config.ts
â”‚   â”‚   â”œâ”€â”€ components/
â”‚   â”‚   â”‚   â”œâ”€â”€ ui/
â”‚   â”‚   â”‚   â”‚   â”œâ”€â”€ Button.tsx
â”‚   â”‚   â”‚   â”‚   â”œâ”€â”€ Input.tsx
â”‚   â”‚   â”‚   â”‚   â”œâ”€â”€ Spinner.tsx
â”‚   â”‚   â”‚   â”‚   â””â”€â”€ index.ts
â”‚   â”‚   â”‚   â”œâ”€â”€ layout/
â”‚   â”‚   â”‚   â”‚   â””â”€â”€ MainLayout.tsx
â”‚   â”‚   â”‚   â”œâ”€â”€ ProtectedRoute.tsx
â”‚   â”‚   â”‚   â””â”€â”€ ItemCard.tsx
â”‚   â”‚   â”œâ”€â”€ contexts/
â”‚   â”‚   â”‚   â””â”€â”€ AuthContext.tsx
â”‚   â”‚   â”œâ”€â”€ pages/
â”‚   â”‚   â”‚   â”œâ”€â”€ LoginPage.tsx
â”‚   â”‚   â”‚   â”œâ”€â”€ RegisterPage.tsx
â”‚   â”‚   â”‚   â”œâ”€â”€ DashboardPage.tsx
â”‚   â”‚   â”‚   â””â”€â”€ NotFoundPage.tsx
â”‚   â”‚   â”œâ”€â”€ services/
â”‚   â”‚   â”‚   â”œâ”€â”€ api.ts
â”‚   â”‚   â”‚   â”œâ”€â”€ authService.ts
â”‚   â”‚   â”‚   â””â”€â”€ itemService.ts
â”‚   â”‚   â””â”€â”€ types/
â”‚   â”‚       â”œâ”€â”€ user.ts
â”‚   â”‚       â””â”€â”€ item.ts
â”‚   â”œâ”€â”€ .env
â”‚   â”œâ”€â”€ .env.example
â”‚   â”œâ”€â”€ index.html
â”‚   â”œâ”€â”€ package.json
â”‚   â”œâ”€â”€ tsconfig.json
â”‚   â””â”€â”€ vite.config.ts
â”‚
â”œâ”€â”€ backend/
â”‚   â”œâ”€â”€ src/
â”‚   â”‚   â”œâ”€â”€ index.ts
â”‚   â”‚   â”œâ”€â”€ config/
â”‚   â”‚   â”‚   â”œâ”€â”€ database.ts
â”‚   â”‚   â”‚   â””â”€â”€ environment.ts
â”‚   â”‚   â”œâ”€â”€ routes/
â”‚   â”‚   â”‚   â”œâ”€â”€ index.ts
â”‚   â”‚   â”‚   â”œâ”€â”€ auth.routes.ts
â”‚   â”‚   â”‚   â”œâ”€â”€ user.routes.ts
â”‚   â”‚   â”‚   â””â”€â”€ item.routes.ts
â”‚   â”‚   â”œâ”€â”€ controllers/
â”‚   â”‚   â”‚   â”œâ”€â”€ auth.controller.ts
â”‚   â”‚   â”‚   â””â”€â”€ item.controller.ts
â”‚   â”‚   â”œâ”€â”€ services/
â”‚   â”‚   â”‚   â”œâ”€â”€ auth.service.ts
â”‚   â”‚   â”‚   â””â”€â”€ item.service.ts
â”‚   â”‚   â”œâ”€â”€ middleware/
â”‚   â”‚   â”‚   â”œâ”€â”€ auth.middleware.ts
â”‚   â”‚   â”‚   â”œâ”€â”€ validation.middleware.ts
â”‚   â”‚   â”‚   â”œâ”€â”€ error.middleware.ts
â”‚   â”‚   â”‚   â””â”€â”€ logger.middleware.ts
â”‚   â”‚   â”œâ”€â”€ schemas/
â”‚   â”‚   â”‚   â”œâ”€â”€ auth.schema.ts
â”‚   â”‚   â”‚   â””â”€â”€ item.schema.ts
â”‚   â”‚   â”œâ”€â”€ utils/
â”‚   â”‚   â”‚   â”œâ”€â”€ errors.ts
â”‚   â”‚   â”‚   â””â”€â”€ jwt.ts
â”‚   â”‚   â””â”€â”€ __tests__/
â”‚   â”‚       â”œâ”€â”€ auth.test.ts
â”‚   â”‚       â””â”€â”€ items.test.ts
â”‚   â”œâ”€â”€ prisma/
â”‚   â”‚   â”œâ”€â”€ schema.prisma
â”‚   â”‚   â””â”€â”€ migrations/
â”‚   â”œâ”€â”€ .env
â”‚   â”œâ”€â”€ .env.example
â”‚   â”œâ”€â”€ Dockerfile
â”‚   â”œâ”€â”€ package.json
â”‚   â””â”€â”€ tsconfig.json
â”‚
â”œâ”€â”€ .github/
â”‚   â””â”€â”€ workflows/
â”‚       â””â”€â”€ ci.yml
â”œâ”€â”€ docker-compose.yml
â”œâ”€â”€ .gitignore
â”œâ”€â”€ .env.example
â””â”€â”€ README.md
```

---

# 34. Glossary

| Term | Definition |
|------|-----------|
| **API** | Application Programming Interface. A set of endpoints that let programs communicate. |
| **Backend** | The server-side application that processes logic and manages data. |
| ** bcrypt** | A password hashing algorithm designed to be slow and secure. |
| **CI/CD** | Continuous Integration / Continuous Deployment. Automated testing and deployment. |
| **CORS** | Cross-Origin Resource Sharing. Security mechanism controlling cross-domain requests. |
| **CRUD** | Create, Read, Update, Delete. The four basic data operations. |
| **Database** | Persistent data storage organized in tables or collections. |
| **Deployment** | Making your application available to users on the internet. |
| **DNS** | Domain Name System. Translates domain names to IP addresses. |
| **Docker** | Containerization platform for consistent deployments. |
| **E2E** | End-to-End testing. Tests complete user journeys through the full stack. |
| **Environment Variable** | Configuration value set outside of code. |
| **Express** | A minimal web framework for Node.js. |
| **Frontend** | The client-side application running in the user's browser. |
| **Git** | Version control system tracking code changes. |
| **HTTPS** | HTTP with encryption. Secure communication protocol. |
| **JWT** | JSON Web Token. A signed token containing user identity claims. |
| **Middleware** | Code that runs before or after request handlers. |
| **MVC** | Model-View-Controller. An architectural pattern separating concerns. |
| **Node.js** | JavaScript runtime that executes code outside the browser. |
| **ORM** | Object-Relational Mapping. Maps code objects to database tables. |
| **PostgreSQL** | A powerful open-source relational database. |
| **Prisma** | A modern ORM for Node.js and TypeScript. |
| **REST** | Representational State Transfer. An API design convention. |
| **SQL** | Structured Query Language for relational databases. |
| **TypeScript** | JavaScript with static type checking. |
| **Unit Test** | Tests a single function or component in isolation. |
| **Vite** | A fast frontend build tool. |
| **Zod** | A TypeScript-first schema validation library. |

---

# 35. Final Verification Checklist

Verify every item by actually doing it:

- [ ] `node --version` shows v18+
- [ ] `psql --version` shows 14+
- [ ] Git is initialized (`git status` works)
- [ ] `npm install` succeeds in both frontend/ and backend/
- [ ] Database is created and migrations run
- [ ] `npx prisma studio` shows the correct tables
- [ ] Backend starts on `http://localhost:8080`
- [ ] Health check returns `{"status":"ok"}`
- [ ] Frontend starts on `http://localhost:5173`
- [ ] Register a new user succeeds (201 response)
- [ ] Login with that user succeeds (200 with token)
- [ ] GET /api/auth/me returns the user profile
- [ ] Create an item succeeds (201)
- [ ] List items returns the created items (200)
- [ ] Update an item succeeds (200)
- [ ] Delete an item succeeds (204)
- [ ] GET /api/items without token returns 401
- [ ] GET /api/items with expired token returns 401
- [ ] GET /api/items/99999 returns 404
- [ ] POST /api/auth/register with duplicate email returns 409
- [ ] POST /api/items with missing title returns 400
- [ ] Frontend login page renders correctly
- [ ] Frontend registration works end-to-end
- [ ] Frontend dashboard shows items after login
- [ ] Frontend create item form works
- [ ] Frontend delete item works
- [ ] Frontend shows error messages for failed actions
- [ ] Frontend redirects to login when token expires
- [ ] Tests pass: `npm test`
- [ ] Production build works: `npm run build`
- [ ] `docker compose up` starts all services
- [ ] Application is deployed and accessible via public URL
- [ ] HTTPS works in production
- [ ] README.md contains clear setup instructions
- [ ] .env.example documents all required variables

> **If every checkbox passes:** Your application is production-ready. If any fails, go to Section 30 (Troubleshooting) and fix it before deploying.

---

*End of The Complete A-Z Full-Stack Application Development Guide.*



