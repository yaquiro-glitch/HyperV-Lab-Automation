#-------------------------------------------------------------------
# Alle VMs auf Basis-AD zurücksetzen und geordnet neu starten
#-------------------------------------------------------------------

# 1. Herunterfahren der Member-Server und des Clients
$ClientAndMember = @("W11", "Server2", "Server3")
foreach ($VM in $ClientAndMember) {
    Get-VM -Name $VM | Where-Object { $_.State -ne 'Off' } | Stop-VM -Force
}

# 2. Geordnetes Herunterfahren der Domain Controller
Write-Host "Fahre Domain Controller herunter. Bitte habe etwas Geduld..." -ForegroundColor Yellow
Start-Sleep -Seconds 5
Get-VM -Name "Server1" | Where-Object { $_.State -ne 'Off' } | Stop-VM -Force
Start-Sleep -Seconds 5
Get-VM -Name "DC" | Where-Object { $_.State -ne 'Off' } | Stop-VM -Force
Write-Host "Alle VMs wurden erfolgreich beendet." -ForegroundColor Green

# 3. Prüfpunkt "Basis-AD" auf alle VMs anwenden
$AllVMs = @("DC", "Server1", "Server2", "Server3", "W11")
foreach ($VM in $AllVMs) {
    Get-VM -Name $VM | Restore-VMCheckpoint -Name "Basis-AD" -Confirm:$false
}
Write-Host "Prüfpunkt 'Basis-AD' wurde auf allen VMs angewendet." -ForegroundColor Cyan

# 4. Geordnetes Starten der VMs (DC -> Server1 -> Member-Server & Client)
Write-Host "Starte DC und warte auf Active Directory-Dienste..." -ForegroundColor Yellow
Start-VM -Name "DC"
Start-Sleep -Seconds 25

Write-Host "Starte Server1..." -ForegroundColor Yellow
Start-VM -Name "Server1"
Start-Sleep -Seconds 15

Write-Host "Starte Member-Server und W11..." -ForegroundColor Yellow
foreach ($VM in $ClientAndMember) {
    Start-VM -Name $VM
}

Write-Host "Alle VMs wurden geordnet gestartet und sind einsatzbereit!" -ForegroundColor Green

# 5. Statusübersicht anzeigen und Fenster offen halten
Get-VM -Name $AllVMs | Format-Table Name, State, Uptime -AutoSize
Read-Host -Prompt "Drücken Sie die Eingabetaste, um dieses Fenster zu schließen"
