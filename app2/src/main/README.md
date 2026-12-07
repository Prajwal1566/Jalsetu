# JalSetu

Village Water Complaint and Supply Information System.
Residents report water problems, track complaints and see supply schedules.
Administrators manage complaints, schedules, wards and users.

## Tech
Java 21, Jakarta Servlet 6 / JSP (Tomcat 10.1+), MySQL 8, Maven (WAR).

## Setup
1. Create the database: run `database/schema.sql` in MySQL.
2. Set the database password as an environment variable before starting Tomcat:
   `JALSETU2_DB_PASSWORD` (required). Optional: `JALSETU2_DB_USER` (default `root`),
   `JALSETU2_DB_URL` (default `jdbc:mysql://localhost:3306/jalsetu2`).
3. Build: `mvn clean package` (creates `target/jalsetu2.war`).
4. Copy the WAR into Tomcat's `webapps` folder and start Tomcat.
5. Open `http://localhost:8081/jalsetu2/`.

## First administrator
Register a normal account, then promote it in MySQL:

    UPDATE users SET role = 'ADMIN' WHERE email = 'you@example.com';

Log out and log in again. Admins land on `/admin/dashboard`.

## Pages
| Page | URL |
|---|---|
| Home | `/index.jsp` |
| Login / Register / Forgot password | `/login.jsp`, `/register.jsp`, `/forgot.jsp` |
| Resident dashboard | `/dashboard` |
| Water services (schedule + report a problem) | `/services` |
| My complaints (list, tracking, details) | `/complaints` |
| My profile | `/profile` |
| Admin dashboard | `/admin/dashboard` |
| Admin management | `/admin/complaints`, `/admin/schedules`, `/admin/areas`, `/admin/users` |

## Project layout
    src/main/java/com/jalsetu/
        controller/  servlets (login, register, services, complaints, profile, admin)
        dao/         database access (PreparedStatements only)
        filter/      AuthFilter (residents), AdminFilter (admins)
        model/       User, Complaint
        util/        DBConnection, PasswordUtil (PBKDF2), Csrf, Html (escaping), Categories
    src/main/webapp/
        WEB-INF/views/  JSP pages reached only through servlets
        includes/       shared header, footer, admin tabs
        assets/         css, images
    database/schema.sql

## Security notes
- Passwords are stored as salted PBKDF2 hashes.
- All database access uses prepared statements.
- Output is HTML-escaped; POST forms in the logged-in areas carry a CSRF token.
- Forgotten passwords are reset by an administrator (Users > Reset password).


## Setup notes for the newer features

**Logo.** Save your logo as `src/main/webapp/assets/images/logo.png` (transparent PNG, about 200 px tall). Until the file exists the water-drop icon is shown.

**Login with Google.**
1. In Google Cloud Console create an OAuth client (type: Web application).
2. Add your site address (for example `http://localhost:8081`) under "Authorized JavaScript origins" and `http://localhost:8081/jalsetu2/auth/google` under "Authorized redirect URIs" (use your real context path).
3. Set the environment variable `JALSETU_GOOGLE_CLIENT_ID` to the client ID and restart Tomcat.
Google asks for the account and password on its own screen; JalSetu never sees the password. A resident account is created on first sign-in.

**Request password.** Residents submit their registered email on the Forgot password page. Requests appear under Admin → Users. The water office verifies the resident, issues a temporary password using Reset password, and gives it to the resident. Residents can then change it under Profile.
