$vms = @("DC", "Server1", "Server2", "Server3", "W11")
foreach ($vm in $vms) {
    $cp = Checkpoint-VM -Name $vm -SnapshotName "Tag31" -Passthru
    Rename-VMCheckpoint -VMName $vm -Name $cp.Name -NewName "Tag31"
}
