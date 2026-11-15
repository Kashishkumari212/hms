# Hospital Management System (HMS)

A web application to handle **patient records and appointment scheduling**, built with
**Java Servlets, JSP, JDBC and MySQL** using the **MVC architecture** — made for the
Cognizant GenC exam/demo.

- **Model** — POJO classes (`User`, `Doctor`, `Patient`, `Appointment`) + DAO classes that run all SQL.
- **View** — JSP pages with **Bootstrap 5** (responsive UI) and **JSTL** (`c:out`, `c:forEach`, `c:if`) for dynamic rendering.
- **Controller** — Servlets (`LoginServlet`, `DoctorServlet`, `PatientServlet`, `AppointmentServlet`, …) that read the request, call the DAO, and forward/redirect to a JSP.

Roles: **Admin** manages doctors, patients and all appointments ·
**Doctor** sees own appointments and updates their status ·
**Patient** registers, books appointments, and cancels own bookings.

---

## Tech stack

| Layer | Technology |
|---|---|
| Language | Java 17 |
| Web | Jakarta Servlets 6.0 + JSP (Tomcat 10.1) |
| View | JSP, JSTL 3.0 (`jakarta.tags.core`), Bootstrap 5 |
| Database | MySQL 8 (JDBC, `mysql-connector-j`) |
| Build | No Maven needed — `scripts/build-deploy.ps1`; a `pom.xml` is also provided |

> **Tomcat 9 note:** this code uses `jakarta.*` packages (Tomcat 10+). If your exam lab
> uses Tomcat 9 instead, change `jakarta.servlet` → `javax.servlet` and
> `jakarta.tags.core` → `http://java.sun.com/jsp/jstl/core` in the JSPs, swap the two
> JSTL jars in `WEB-INF/lib` for the old `jstl-1.2.jar`, and set `web.xml` version to 4.0.
> Everything else (DAO, SQL, logic) stays identical.

## Project structure

```
hms/
├── database/
│   └── schema.sql                 # DB creation + tables + demo data
├── scripts/
│   ├── build-deploy.ps1           # compile + deploy to local Tomcat (no Maven)
│   └── build-deploy.bat           # double-clickable wrapper
├── src/main/java/com/hms/
│   ├── controller/                # Servlets: Login, Logout, Register, Dashboard,
│   │                              #   Doctor, Patient, Appointment
│   ├── dao/                       # UserDAO, DoctorDAO, PatientDAO, AppointmentDAO
│   ├── filter/                    # AuthFilter (login protection)
│   ├── model/                     # User, Doctor, Patient, Appointment (POJOs)
│   └── util/                      # DBConnection, PasswordUtil (SHA-256)
├── src/main/resources/
│   └── db.properties              # EDIT: db.user / db.password for your MySQL
├── src/main/webapp/
│   ├── index.jsp                  # redirects to /dashboard
│   ├── WEB-INF/
│   │   ├── web.xml
│   │   ├── lib/                   # mysql-connector-j + JSTL jars (committed: works offline)
│   │   └── views/                 # all JSP pages (login, dashboard, CRUD, appointments)
├── pom.xml                        # Maven alternative (war packaging)
├── .classpath / .project / .settings/   # Eclipse Dynamic Web Project files
└── README.md
```

## Database schema (`hms_db`)

| Table | Purpose | Key points |
|---|---|---|
| `users` | Login accounts | `email UNIQUE`, `role ENUM(ADMIN, DOCTOR, PATIENT)`, password stored as SHA-256 hash |
| `doctors` | Doctor profiles | `user_id` FK → `users.id` (NULL = no login yet) |
| `patients` | Patient records | `user_id` FK → `users.id` (NULL = walk-in patient) |
| `appointments` | Bookings | FKs to patient + doctor, `status ENUM(BOOKED, COMPLETED, CANCELLED)`, date + time slot |

Seed data includes 1 admin, 2 doctors, 2 patients and 3 sample appointments.

## Setup & run (3 steps)

### 1. Create the database

```powershell
mysql -u root -p < database\schema.sql
```
(When prompted, type **your** MySQL root password — never share it in code or git.)

### 2. Tell the app your MySQL password

Edit `src/main/resources/db.properties`:

```properties
db.url=jdbc:mysql://localhost:3306/hms_db?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true
db.user=root
db.password=YOUR_MYSQL_PASSWORD
```

### 3. Build & deploy to Tomcat

**Option A — script (simplest, no Maven/Eclipse):**

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build-deploy.ps1 -RestartTomcat
```

This compiles with `javac --release 17`, assembles the webapp, copies it to
`<TomcatHome>\webapps\hms`, also produces `build\hms.war`, and (with `-RestartTomcat`)
restarts Tomcat. Defaults assume Tomcat at
`C:\apache-tomcat-10.1.44\apache-tomcat-10.1.44` and JDK at `C:\Program Files\Java\jdk-25`;
override with `-TomcatHome` / `-JavaHome` if yours differ.

**Option B — Eclipse:** *File → Import → Existing Projects into Workspace* → select the
`hms` folder. Point the project runtime to Tomcat 10.1 (*Servers* view → Add Server →
Apache Tomcat v10.1), then Run. The committed `.classpath`/`.settings` already map
`src/main/webapp` → `/` and `src/main/java` + `src/main/resources` → `WEB-INF/classes`.

**Option C — Maven:** `mvn package` → deploy `target/hms.war` to Tomcat `webapps/`.

Then open **http://localhost:8080/hms/**

### Demo logins

| Role | Email | Password |
|---|---|---|
| Admin | `admin@hms.com` | `admin123` |
| Doctor | `doctor@hms.com` | `doctor123` |
| Doctor 2 | `priya@hms.com` | `doctor123` |
| Patient | `patient@hms.com` | `patient123` |

Patients can also self-register from the login page (*Create an account*).

## What each role can do

- **Admin** — dashboard counts (doctors/patients/appointments/today); full CRUD for
  doctors and patients (optionally creating a login account for them); book any
  appointment; update/delete any appointment.
- **Doctor** — dashboard with own appointment list; mark appointments
  `COMPLETED`/`CANCELLED`; view doctor list and patient list (read-only).
- **Patient** — own dashboard; book an appointment (doctor + date + fixed time slot —
  double-booking is rejected); view/cancel own appointments.

## Design choices worth mentioning in the exam/viva

1. **MVC separation** — JSPs contain no SQL/Java business logic; servlets orchestrate;
   DAOs own all SQL; models are plain POJOs.
2. **PreparedStatement everywhere** — no string-concatenated SQL, so no SQL injection.
3. **Post-Redirect-Get** — every POST ends in a redirect, so refreshing the page never
   re-submits a form (no duplicate inserts on F5).
4. **AuthFilter + session** — a servlet `Filter` guards all URLs except login/register;
   the logged-in `User` lives in the `HttpSession`; each servlet additionally checks role
   (a Patient cannot book for someone else — the server forces their own patient id).
5. **Passwords hashed** with SHA-256 (`PasswordUtil`) before storage; login compares hashes.
6. **Externalised config** — DB credentials live in `db.properties`, not in Java code.
7. **Double-booking guard** — `AppointmentDAO.isSlotBooked()` rejects a slot that already
   has a non-cancelled appointment for that doctor. (Known exam-level limitation: two
   simultaneous requests could still race; a `UNIQUE(doctor_id, date, time_slot)` constraint
   plus handling the duplicate-key error would close it completely.)
8. **Friendly FK errors** — deleting a doctor/patient who already has appointments fails
   at the DB constraint and is shown as a readable message instead of a stack trace.
9. **Resources closed properly** — try-with-resources on every Connection/Statement/ResultSet.

## Recent updates

- **21 Oct 2026** — Stricter email/phone validation on the doctor and patient forms
  (invalid emails and numbers with fewer than 10 digits are rejected with a message).
- **4 Oct 2026** — Admin dashboard now lists **today's appointments** in time order,
  below the summary cards.
- **9 Sept 2026** — **Patient search** added on the patient list page: filter by patient
  name or phone number (`/patients?search=...`).

## Troubleshooting

| Symptom | Fix |
|---|---|
| `Access denied for user 'root'@'localhost'` on login | `db.properties` password is wrong/empty — set your real MySQL password and rebuild (step 2–3). |
| `ClassNotFoundException: com.hms.filter.AuthFilter` | Stale deploy — redeploy with the script (classes must be under `WEB-INF/classes/com/hms/…`). |
| `CATALINA_HOME is not defined correctly` | Your Tomcat folder is nested (`…\apache-tomcat-10.1.44\apache-tomcat-10.1.44`) — pass it via `-TomcatHome`; the script already sets `CATALINA_HOME`/`JAVA_HOME` itself. |
| Pages load but unstyled | Bootstrap loads from CDN — needs internet; the app still works fully offline, just plain. |
| Port 8080 busy | Stop the other Tomcat/server, or change the `8080` connector port in `conf/server.xml`. |

## Viva rapid-fire (likely GenC questions)

- **Servlet vs JSP?** Servlet = controller logic (Java), JSP = view (HTML + tags). This app: servlets forward to JSPs.
- **`request.getRequestDispatcher(...).forward()` vs `sendRedirect()`?** Forward stays inside the server (same request, attributes visible); redirect sends a new request (used after POST — Post-Redirect-Get).
- **Client vs server side?** Validation is done in servlets too, because HTML validation can be bypassed.
- **Session?** `req.getSession(true)`; invalidated on logout. `AuthFilter` checks it on every request.
- **Why DAO?** Keeps SQL in one place per table; servlets stay clean and testable.
- **How is SQL injection prevented?** `PreparedStatement` with `?` placeholders — user input is sent as data, never parsed as SQL.
- **Why hash passwords?** A leaked DB then doesn't reveal plain passwords. (Production: bcrypt/Argon2 with salt.)
- **JSTL `c:out` vs `<%= %>`?** `c:out` HTML-escapes by default — prevents XSS from user-entered names/reasons.
- **How are doctor/patient names shown on the appointment list?** A `JOIN` in `AppointmentDAO` returns display columns alongside the appointment row.
- **One thing you'd improve?** Unique constraint for double-booking, bcrypt passwords, pagination, and moving secrets to environment variables.

## Push to GitHub

```powershell
cd hms
git init
git add .
git commit -m "Hospital Management System - Servlets, JSP, JDBC, MySQL (MVC)"
git branch -M main
git remote add origin https://github.com/Kashishkumari212/hms.git
git push -u origin main
```

## Future scope

Admissions/billing modules, pagination + search on lists, email reminders,
bcrypt password hashing, and a REST API layer — the MVC/DAO structure extends
to all of these without touching the JSPs.
