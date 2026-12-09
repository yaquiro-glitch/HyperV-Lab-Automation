#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Aktualisiert den Hyper-V-Prüfpunkt "Basis-AD" für alle Labor-VMs.
.DESCRIPTION
    Entfernt einen vorhandenen Prüfpunkt mit dem Namen "Basis-AD" auf den
    angegebenen virtuellen Maschinen und erstellt anschließend einen neuen
    Prüfpunkt mit dem aktuellen System- und Sitzungszustand.
.NOTES
    Autor: Yaquiro Akay Isitha
    Umgebung: Hyper-V Testlabor (gfnlab.test)
#>

# Liste der zu sichernden virtuellen Maschinen
$AllVMs = @("DC", "Server1", "Server2", "Server3", "W11")
$CheckpointName = "Basis-AD"

Write-Host "Starte Aktualisierung des Prüfpunkts '$CheckpointName'..." -ForegroundColor Cyan

# 1. Vorhandenen Prüfpunkt "Basis-AD" entfernen, um Duplikate zu vermeiden
foreach ($VM in $AllVMs) {
    $ExistingCheckpoint = Get-VMCheckpoint -VMName $VM -Name $CheckpointName -ErrorAction SilentlyContinue
    if ($ExistingCheckpoint) {
        Write-Host "Entferne alten Prüfpunkt '$CheckpointName' auf VM '$VM'..." -ForegroundColor Yellow
        $ExistingCheckpoint | Remove-VMCheckpoint
    }
}

# 2. Neuen Prüfpunkt "Basis-AD" mit dem aktuellen Zustand erstellen
foreach ($VM in $AllVMs) {
    Write-Host "Erstelle neuen Prüfpunkt '$CheckpointName' auf VM '$VM'..." -ForegroundColor Yellow
    Checkpoint-VM -Name $VM -SnapshotName $CheckpointName
}

Write-Host "`nPrüfpunkt '$CheckpointName' wurde erfolgreich auf allen VMs aktualisiert!" -ForegroundColor Green

# 3. Übersicht der aktuellen Prüfpunkte anzeigen
Get-VMCheckpoint -VMName $AllVMs | Format-Table VMName, Name, CreationTime -AutoSize

Read-Host -Prompt "Drücken Sie die Eingabetaste, um dieses Fenster zu schließen"
