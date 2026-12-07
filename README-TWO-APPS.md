# JalSetu: two separate apps (same design, nothing shared)

| | App 1 (`app1`) | App 2 (`app2`) |
|---|---|---|
| Database | `jalsetu` | `jalsetu2` |
| Password variable | `JALSETU_DB_PASSWORD` | `JALSETU2_DB_PASSWORD` |
| Tomcat | your current one | a second copy (`...-server2`) |
| Web port | 8080 | 8081 |
| WAR file | `JalSetu-1.0.war` | `jalsetu2.war` |
| Address | http://localhost:8080/JalSetu-1.0/ | http://localhost:8081/jalsetu2/ |
| Login cookie | `JALSETU1SID` | `JALSETU2SID` |

Users, complaints and schedules in one app never appear in the other. Logging in to one does not log you in to the other.

## One-time setup

**1. Create App 2's database** (App 1's already exists). In Command Prompt:
```
C:\mysql\bin\mysql.exe -u root -p < app2\database\schema.sql
```
**2. Make the second Tomcat.** In PowerShell inside this folder (edit the path inside the script if your Tomcat is elsewhere):
```
.\setup-server2.ps1
```
**3. Build both apps:**
```
cd app1
mvn clean package
cd ..\app2
mvn clean package
```
**4. Copy the WAR files:**
- `app1\target\JalSetu-1.0.war` into your first Tomcat's `webapps`
- `app2\target\jalsetu2.war` into the second Tomcat's `webapps`

## Start each time
Set the Tomcat paths in the launchers. For App 2, set `JALSETU2_DB_PASSWORD` in your environment or in the ignored `run-app2.local.bat` beside the launcher. Double-click each app's launcher to start its Tomcat.

Stop with `bin\shutdown.bat` of the matching Tomcat (App 2's shutdown port is 8006).

## Make yourself admin in each app
```
C:\mysql\bin\mysql.exe -u root -p -e "UPDATE jalsetu.users SET role='ADMIN' WHERE email='you@example.com';"
C:\mysql\bin\mysql.exe -u root -p -e "UPDATE jalsetu2.users SET role='ADMIN' WHERE email='you@example.com';"
```

## If you want a different MySQL server for App 2
Set `JALSETU2_DB_URL` (for example `jdbc:mysql://localhost:3307/jalsetu2`) and `JALSETU2_DB_USER` before starting Tomcat 2.

## Google login (optional)
Both apps read `JALSETU_GOOGLE_CLIENT_ID`. In Google Cloud add both redirect addresses:
`http://localhost:8080/JalSetu-1.0/auth/google` and `http://localhost:8081/jalsetu2/auth/google`.
