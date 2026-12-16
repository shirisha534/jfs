# Smart Queue and Wait-Time Estimator

> **Academic B.Tech Final Year / Semester Major Capstone Project**  
> Complete Full-Stack Web Application built with **Java Servlets, JSP, JDBC, and MySQL**.  
> Compliant with standard university project review standards — zero dummy buttons, real database operations, FIFO queue logic, and dynamic wait-time estimation.

---

## 1. Project Overview

The **Smart Queue and Wait-Time Estimator** is an enterprise-grade queue management system designed for public counters, banks, clinics, and customer service centers. The system minimizes physical lobby congestion by issuing algorithmic digital tokens, organizing customers in strict **First-In, First-Out (FIFO)** order, and predicting customer wait-times using dynamic historical service metrics.

### Key Highlights
- **Strict FIFO Queue Principle**: Tokens are processed in exact chronological registration order (`WAITING` &rarr; `SERVING` &rarr; `COMPLETED`).
- **Dynamic Wait-Time Estimation**: Computes wait-times based on completed historical service durations and the number of customers ahead.
- **Role-Based Access Control (RBAC)**: Strict segregation between **ADMIN / STAFF** and **CUSTOMER** dashboards with Java session filters.
- **Real-Time Queue Radar**: Client-side JavaScript polling (every 3–4 seconds) syncs queue updates across all active customer and staff screens without full page reloads.
- **Full MVC Architecture**: Organized cleanly into Model, DAO, Controller/Servlet, View, and Security layers with PreparedStatements and transactions.

---

## 2. Technology Stack

| Layer | Technologies Used |
| :--- | :--- |
| **Frontend** | HTML5, CSS3, JavaScript (ES6+), Bootstrap 5.3, Font Awesome 6 |
| **Backend** | Java (JDK 11, 17, 21, or 25), Jakarta/Java Servlets (6.0 / 4.0), JSP (JavaServer Pages) |
| **Database** | MySQL (5.7 / 8.0+ / MariaDB) via JDBC |
| **Security** | PBKDF2WithHmacSHA256 password hashing (OWASP standard, zero external JAR dependencies), Session management & HTTP Anti-Caching headers |
| **Server / Container** | Apache Tomcat 10.1 (or Tomcat 9 / 10), Eclipse IDE for Enterprise Java (WTP) |
| **Build & Tooling** | Apache Maven / Dynamic Web Project structure |

---

## 3. Architecture & Project Structure

The project strictly follows the **Model-View-Controller (MVC)** architectural pattern:

```
SmartQueueSystem/
├── .settings/                                  # Eclipse project facets and WTP configuration
├── src/main/java/com/smartqueue/
│   ├── model/                                  # Data Transfer Objects & Domain Models
│   │   ├── User.java                           # User entity (Admin, Staff, Customer)
│   │   ├── ServiceEntity.java                  # Service category model
│   │   ├── Token.java                          # Token entity with calculated queue metrics
│   │   ├── ServiceRecord.java                  # Completed duration record entity
│   │   ├── DashboardStats.java                 # Admin dashboard summary metrics DTO
│   │   └── DailyReport.java                    # Analytical report DTO
│   ├── dao/                                    # Data Access Objects (JDBC PreparedStatements)
│   │   ├── UserDAO.java                        # Auth, registration, and customer queries
│   │   ├── ServiceDAO.java                     # Service category CRUD and average times
│   │   ├── TokenDAO.java                       # FIFO Queue operations and wait-time algorithms
│   │   └── ReportDAO.java                      # Analytical statistics and aggregation
│   ├── util/                                   # Cross-cutting Utilities
│   │   ├── DatabaseConnection.java             # JDBC connection manager (reads db.properties)
│   │   ├── PasswordUtil.java                   # PBKDF2 secure password hashing & verification
│   │   └── JsonUtil.java                       # Zero-dependency JSON serializer for AJAX polling
│   ├── filter/
│   │   └── AuthFilter.java                     # RBAC filter, route protection & anti-caching
│   └── servlet/                                # HTTP Controllers (Servlets)
│       ├── AuthenticationServlet.java          # /login
│       ├── RegistrationServlet.java            # /register
│       ├── LogoutServlet.java                  # /logout
│       ├── HomeServlet.java                    # /home (Session router)
│       ├── CustomerServlet.java                # /customer/dashboard
│       ├── TokenServlet.java                   # /customer/token (Generate, track, cancel, history)
│       ├── AdminServlet.java                   # /admin/dashboard
│       ├── QueueServlet.java                   # /admin/queue (Call Next, Complete, Cancel)
│       ├── CustomerManagementServlet.java      # /admin/customers
│       ├── ServiceManagementServlet.java       # /admin/services
│       ├── ReportServlet.java                  # /admin/reports (Analytics & CSV Export)
│       └── QueueApiServlet.java                # /api/queue-status (AJAX JSON polling endpoint)
├── src/main/resources/
│   └── db.properties                           # MySQL connection credentials configuration
├── src/main/webapp/
│   ├── META-INF/
│   ├── WEB-INF/
│   │   ├── web.xml                             # Servlet mappings, security filters, session config
│   │   ├── lib/
│   │   │   └── mysql-connector-j-9.1.0.jar     # Bundled MySQL JDBC Driver
│   │   └── views/
│   │       ├── common/                         # Shared modular UI includes
│   │       │   ├── header.jsp
│   │       │   ├── footer.jsp
│   │       │   ├── customer-navbar.jsp
│   │       │   ├── admin-navbar.jsp
│   │       │   └── admin-sidebar.jsp
│   │       ├── auth/
│   │       │   ├── login.jsp
│   │       │   └── register.jsp
│   │       ├── customer/
│   │       │   ├── dashboard.jsp
│   │       │   ├── generate-token.jsp
│   │       │   ├── track-token.jsp
│   │       │   └── token-history.jsp
│   │       ├── admin/
│   │       │   ├── dashboard.jsp
│   │       │   ├── queue-management.jsp
│   │       │   ├── customers.jsp
│   │       │   ├── services.jsp
│   │       │   └── reports.jsp
│   │       └── error/
│   │           ├── 403.jsp
│   │           ├── 404.jsp
│   │           └── 500.jsp
│   ├── static/
│   │   ├── css/
│   │   │   └── style.css                       # Blue & white corporate theme, pulse animations
│   │   └── js/
│   │       ├── main.js                         # Form validation, show/hide password, alert timers
│   │       ├── customer-polling.js             # Customer auto-refresh polling script (every 3s)
│   │       └── admin-polling.js                # Admin queue auto-refresh polling script (every 4s)
│   └── index.jsp                               # Entry point router
├── pom.xml                                     # Maven project descriptor
├── smart_queue_db.sql                          # Complete MySQL schema creation & seed data
└── README.md                                   # Comprehensive documentation
```

---

## 4. Mathematical Algorithm & Wait-Time Logic

### A. First-In, First-Out (FIFO) Algorithm
1. Every new token is inserted with `status = 'WAITING'` and stamped with `created_at = NOW()` and `token_date = CURRENT_DATE()`.
2. When the staff clicks **Call Next**:
   - The system checks if another customer is already in `SERVING` status at that counter. To avoid multiple customers being served simultaneously, the active token must be completed or cancelled first.
   - The system selects the earliest record ordered by:
     $$\text{ORDER BY } \text{created\_at ASC, token\_id ASC LIMIT 1}$$
   - The token status transitions to `SERVING`, and its `start_time` is recorded.
3. When the service is completed:
   - Status updates to `COMPLETED`, recording `completed_at = NOW()`.
   - The actual service duration is computed:
     $$\text{Actual Duration (minutes)} = \frac{\text{completed\_at} - \text{start\_time}}{60}$$
   - The duration is recorded into `service_records` to update the rolling historical average.

### B. Wait-Time Estimation Formula
For a waiting customer with token $T$:
$$\text{Estimated Wait Time} = T_{\text{remaining serving}} + (N_{\text{ahead}} \times \overline{S})$$

Where:
- $\overline{S}$: Effective average service duration for that service category (computed from `service_records`, or defaulting to the admin-configured duration if fewer than 3 completed records exist).
- $N_{\text{ahead}}$: Number of customers waiting ahead in the queue for the same service who registered earlier today.
- $T_{\text{remaining serving}}$:
  $$T_{\text{remaining serving}} = \max\left(1, \overline{S} - \text{elapsed minutes of currently serving customer}\right)$$
  *(If no customer is currently being served, $T_{\text{remaining serving}} = 0$).*

---

## 5. MySQL Database Setup

### Step 1: Open MySQL Console or MySQL Workbench
Log into your MySQL server:
```bash
mysql -u root -p
```

### Step 2: Execute the Script
Run the provided `smart_queue_db.sql` script:
```sql
SOURCE c:/Users/shiri/Downloads/jfs/smart_queue_db.sql;
```
*(Or open `smart_queue_db.sql` in MySQL Workbench / phpMyAdmin and click **Execute**).*

### Step 3: Configure Database Credentials
Open `src/main/resources/db.properties` and verify your local MySQL username and password:
```properties
db.driver=com.mysql.cj.jdbc.Driver
db.url=jdbc:mysql://localhost:3306/smart_queue_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8
db.user=root
db.password=root
```
*(If your MySQL root password is empty, set `db.password=`)*.

---

## 6. Eclipse IDE Import & Tomcat Setup

### Step 1: Import into Eclipse
1. Launch **Eclipse IDE for Enterprise Java and Web Developers**.
2. Click **File &rarr; Import...**
3. Select **Maven &rarr; Existing Maven Projects** (or **General &rarr; Existing Projects into Workspace**).
4. Click **Browse...** and select the folder:
   `c:\Users\shiri\Downloads\jfs`
5. Select `pom.xml` and click **Finish**.
6. Eclipse will import the project named `SmartQueueSystem`.

### Step 2: Configure Apache Tomcat Server in Eclipse
1. In Eclipse, open the **Servers** tab (at the bottom window).
2. If no server is present, click **"No servers are available. Click this link to create a new server..."**
3. Select **Apache &rarr; Tomcat v10.1 Server** (or Tomcat v10 / v9 matching your server installation).
4. Click **Next** and browse to your Apache Tomcat installation directory.
5. In the **Add and Remove...** dialog, select **SmartQueueSystem**, click **Add >**, and click **Finish**.

### Step 3: Start the Application
1. In the **Servers** tab, right-click **Tomcat Server** &rarr; click **Start** (or right-click the project &rarr; **Run As &rarr; Run on Server**).
2. Open **Google Chrome** and navigate to:
   ```
   http://localhost:8080/SmartQueueSystem/
   ```

---

## 7. Default Login Credentials

### A. Staff / Administrator Account
- **URL**: `http://localhost:8080/SmartQueueSystem/login`
- **Email**: `admin@smartqueue.com`
- **Password**: `admin123`
- **Role**: `ADMIN` (Full access to Queue management, Customer management, Service configurations, and Reports)

### B. Counter Staff Officer Account
- **Email**: `staff@smartqueue.com`
- **Password**: `staff123`
- **Role**: `STAFF` (Access to Queue processing and calling next customers)

### C. Sample Customer Accounts (Ready to Test)
| Customer Name | Email | Password | Phone |
| :--- | :--- | :--- | :--- |
| **Rahul Sharma** | `rahul@gmail.com` | `rahul123` | 9812345671 |
| **Priya Patel** | `priya@gmail.com` | `customer123` | 9812345672 |
| **Amit Verma** | `amit@gmail.com` | `customer123` | 9812345673 |
| **Sneha Rao** | `sneha@gmail.com` | `customer123` | 9812345674 |

*New customers can also self-register at any time using the **Register Account** link.*

---

## 8. College Project Review Demonstration Walkthrough

During your college review or lab viva, follow this exact sequence to demonstrate full functionality:

### TEST 1: Role-Based Security & Login
1. Open Chrome and go to `http://localhost:8080/SmartQueueSystem/login`.
2. Notice the **Show/Hide password toggle** (eye icon).
3. Try entering an invalid password: the system rejects with a clear error message.
4. Log in with `admin@smartqueue.com` / `admin123`:
   - System automatically routes to `/admin/dashboard`.
5. Try opening `http://localhost:8080/SmartQueueSystem/customer/dashboard` in the admin session:
   - `AuthFilter` automatically redirects back to admin with a message explaining role segregation.

### TEST 2: Customer Registration & Session Isolation
1. Open an **Incognito / Private Window** in Chrome (simulating a customer on their mobile/terminal).
2. Go to `http://localhost:8080/SmartQueueSystem/register`.
3. Register a new user:
   - Name: `Vikram Singh`
   - Email: `vikram@gmail.com`
   - Phone: `9899887766`
   - Password: `password123`
4. Confirm registration: user is redirected to `/login?registered=success`.
5. Sign in as `vikram@gmail.com` &rarr; routed to `/customer/dashboard`.

### TEST 3: Token Generation & Duplicate Prevention
1. As the customer, click **Generate New Token**.
2. Select a service category (e.g., *Customer Support & Helpdesk*).
3. Click **Confirm & Generate Token**.
4. The system:
   - Assigns a sequential token (e.g. `CS-105`).
   - Immediately calculates Queue Position, Customers Ahead, and Estimated Wait Time.
5. Try clicking **Generate Token** again for the same service:
   - The system intercepts and prevents duplicate active tokens:
     *"You already hold an active token for this service today."*

### TEST 4: Live Synchronization & FIFO Servicing
1. Place both browser windows side-by-side:
   - Left window: **Customer Dashboard** (logged in as `rahul@gmail.com` or `vikram@gmail.com`).
   - Right window: **Admin Queue Console** (`/admin/queue`).
2. On the Customer screen, look at the status: `WAITING`, position `#1`, estimated wait `10 mins`.
3. On the Admin screen, click **Call Next Waiting Token (FIFO)**:
   - The earliest waiting token transitions to `SERVING`.
   - **Within 3 seconds without refreshing**, the Customer screen pulses with a blue badge:
     `SERVING NOW` and displays a banner: *"It's Your Turn! Please Proceed to the Counter"*.
4. On the Admin screen, click **Complete Service**:
   - Status updates to `COMPLETED`.
   - Actual duration is stored in MySQL `service_records`.
   - Average service duration dynamically updates across the entire system.
   - The next waiting token in line moves up to `#1 in queue`.

### TEST 5: Customer Cancellation
1. As a waiting customer, click **Cancel My Token** and confirm the dialog.
2. The token is marked `CANCELLED`.
3. The queue immediately recalculates positions and wait times for all customers behind.

### TEST 6: Service Management & Analytical Reports
1. In the Admin sidebar, navigate to **Service Categories**:
   - Add a new service category or edit average durations.
   - Toggle an existing service to `INACTIVE`.
   - Verify that disabled services no longer appear in the customer token generation dropdown.
2. In the Admin sidebar, navigate to **Reports & Analytics**:
   - Filter by date range or specific service category.
   - View aggregated total tokens, completed count, cancellation count, avg wait time, and actual duration.
   - Click **Export to CSV**: Chrome downloads a clean spreadsheet `Queue_Report_<date>.csv`.

### TEST 7: Logout & Cache Protection
1. Click **Logout**.
2. Session is invalidated.
3. Click the browser's Back button:
   - Due to `Cache-Control: no-cache, no-store`, protected pages cannot be viewed and redirect to `/login`.

---

## 9. Troubleshooting & FAQ

- **Q: `Communications link failure` on startup?**  
  *A:* Make sure the MySQL server is started (via XAMPP, MySQL Service in Windows Services, or MySQL Workbench). Verify port `3306` and credentials in `src/main/resources/db.properties`.
- **Q: Where are the database passwords stored?**  
  *A:* Passwords in the database are hashed using **PBKDF2WithHmacSHA256** with 65,536 iterations and random salts. Plain-text passwords are never stored.
- **Q: Can I run this without Maven?**  
  *A:* Yes! The project includes `.project`, `.classpath`, and `.settings` for Eclipse Dynamic Web Project import. The MySQL connector is also pre-bundled in `src/main/webapp/WEB-INF/lib/` and classes in `src/main/webapp/WEB-INF/classes/`.
- **Q: Does this work on Tomcat 10 and 10.1?**  
  *A:* Yes! The project is consistently implemented with `jakarta.servlet` and Jakarta EE standards, ensuring out-of-the-box compatibility with modern Tomcat 10 / 10.1 and Java 17/21/25.

---

## 10. License & Academic Attribution
Developed as an academic capstone software engineering project. All rights reserved &copy; Smart Queue Systems.
