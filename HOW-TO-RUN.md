# How to Run JalSetu 2

## Deploy with PostgreSQL on Render

**Existing Render web service**

1. In the Render dashboard, create a PostgreSQL database in the same workspace and region as the web service. Copy its **Internal Database URL** from **Connect**.
2. Set **Environment → DATABASE_URL** on the web service to the copied URL. Deploy this version of the app using the Dockerfile in `app2`. Tomcat listens on port `8080`, and the app and health check are at `/jalsetu2/`.

**New Render web service**

1. Make the repository with `render.yaml` available to Render, then choose **New → Blueprint** and select the repository.
2. Apply the Blueprint. It creates the Docker web service and a private PostgreSQL database in Singapore, then sets `DATABASE_URL` automatically. The Blueprint uses free plans. Render's free PostgreSQL databases expire after 30 days. For long-term storage, set a paid `plan` under `databases` before applying the Blueprint. [Render free plan details](https://render.com/docs/free#30-day-limit) · [Blueprint plan options](https://render.com/docs/blueprint-spec#databases)

On first startup, JalSetu creates the tables and five default wards in the new PostgreSQL database. Existing MySQL records require a separate migration before switching a live service. With `DATABASE_URL` unset, the local MySQL instructions below apply.

To set up the first administrator, register on the site and run the following in PostgreSQL with the account's email address. To connect from your computer, temporarily allow your public IP in the database's inbound IP rules and use the **External Database URL**. Remove the temporary rule when finished. Log out and back in to see the admin dashboard. [Render external database access](https://render.com/docs/postgresql-creating-connecting#restricting-external-access)

```sql
UPDATE users SET role = 'ADMIN' WHERE email = 'you@example.com';
```

## 1. Prerequisites
- **Java 21** (`java` / `javac` installed)
- **MySQL 8** running (`MySQL` Windows service)
- **Tomcat 10.1 (Server 2)** at:
  `C:\Users\Prajwal\Downloads\apache-tomcat-10.1.62\apache-tomcat-10.1.62-server2`

---

## 2. Database Setup (One-Time)
If the `jalsetu2` database is not created yet, run in **Command Prompt (`cmd`)**:
```bat
C:\mysql\bin\mysql.exe -u root -p < d:\project\jalsethu\app2\database\schema.sql
```
For databases created with an older schema, check for the password-request column in MySQL:

```sql
SHOW COLUMNS FROM jalsetu2.users LIKE 'reset_requested_at';
```

If the result is empty, run the one-time upgrade in Command Prompt:

```bat
C:\mysql\bin\mysql.exe -u root -p < d:\project\jalsethu\app2\database\add-password-requests.sql
```

To load local demo data, run:

```bat
C:\mysql\bin\mysql.exe -u root -p < d:\project\jalsethu\app2\database\sample-data.sql
```

Open **Water Schedule** and choose a ward. **Admin > Complaints** shows the sample reports under **Demo Resident**. To sign in as this resident on a fresh install, issue a password for `resident@demo.invalid` under **Admin > Users**.

---

## 3. Start JalSetu 2
1. Set `JALSETU2_DB_PASSWORD` in your environment, or create `d:\project\jalsethu\run-app2.local.bat` with this line. Git ignores this local file.
   ```bat
   set JALSETU2_DB_PASSWORD=your_mysql_password
   ```
2. Double-click **`d:\project\jalsethu\run-app2.bat`** (or run it in Command Prompt).
3. Open in your browser:
   **http://localhost:8081/jalsetu2/**

---

## 4. Stop JalSetu 2
Run in **Command Prompt (`cmd`)**:
```bat
set CATALINA_HOME=C:\Users\Prajwal\Downloads\apache-tomcat-10.1.62\apache-tomcat-10.1.62-server2
"%CATALINA_HOME%\bin\shutdown.bat"
```

---

## 5. Make a User an Admin (Optional)
1. Register a normal account on the website.
2. Run in **Command Prompt (`cmd`)** (replace `you@example.com` with your email):
   ```bat
   C:\mysql\bin\mysql.exe -u root -p -e "UPDATE jalsetu2.users SET role='ADMIN' WHERE email='you@example.com';"
   ```
3. Log out and log back in to access `/admin/dashboard`.

---

## 6. Rebuild & Redeploy After Code Changes
From the project root, use Maven to package JalSetu2 with its own dependencies. Tomcat 2 loads the WAR from its webapps directory.

```powershell
mvn -f app2/pom.xml clean package
if ($LASTEXITCODE -ne 0) { throw 'JalSetu2 build failed' }
Copy-Item -LiteralPath app2/target/jalsetu2.war -Destination 'C:\Users\Prajwal\Downloads\apache-tomcat-10.1.62\apache-tomcat-10.1.62-server2\webapps\jalsetu2.war' -Force
```
