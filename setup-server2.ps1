# Makes a second Tomcat (ports 8081 / 8006 / 8444) next to your first one.
# Run in PowerShell:  .\setup-server2.ps1
param([string]$Tomcat1 = "C:\Users\Prajwal\Downloads\apache-tomcat-10.1.62\apache-tomcat-10.1.62")
$Tomcat2 = "$Tomcat1-server2"
if (Test-Path $Tomcat2) { Write-Host "Already exists: $Tomcat2"; exit }
Copy-Item $Tomcat1 $Tomcat2 -Recurse
Remove-Item "$Tomcat2\webapps\*" -Recurse -Force -ErrorAction SilentlyContinue   # start with no apps
$f = "$Tomcat2\conf\server.xml"
(Get-Content $f -Raw) `
    -replace 'port="8005"', 'port="8006"' `
    -replace 'port="8080"', 'port="8081"' `
    -replace 'redirectPort="8443"', 'redirectPort="8444"' | Set-Content $f
Write-Host "Second Tomcat ready: $Tomcat2  (web port 8081)"
