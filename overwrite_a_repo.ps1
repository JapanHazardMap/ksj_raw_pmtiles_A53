# .\overwrite_a_repo.ps1
# まずはこのファイルをWorkspace/publicReposディレクトリ内にある各リポジトリのルートディレクトリにコピーする。
# First, copy this file to the root directory of each repository located within the `Workspace/publicRepos` directory.

$loggerCandidates = @(
  (Join-Path $PSScriptRoot "..\lib\ps-logger.ps1"),
  "C:\Users\aizza\MyProjects\pnpmManagedRT\MyRepos\Closed\TestTopoProject\Runtime\bin\lib\ps-logger.ps1"
)
$loggerPath = $loggerCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if ($loggerPath) {
  . $loggerPath
  $repoName = Split-Path -Leaf $PSScriptRoot
  Initialize-PsLogger -ScriptName "overwrite_a_repo_$repoName" -PipelineId "common" | Out-Null
} else {
  function Write-PsLog { param([string]$Level = "INFO", [string]$Message) Write-Host "[$Level] $Message" }
}

Set-Location $PSScriptRoot
Write-PsLog -Level "INFO" -Message "Overwriting repository history: $PSScriptRoot"

git checkout --orphan temp_clean_branch 2>&1 | Out-Null
git add -A 2>&1 | Out-Null
git commit -m "Clean history snapshot" 2>&1 | Out-Null
git branch -D main 2>&1 | Out-Null
git branch -m main 2>&1 | Out-Null

$pushOut = git push --force origin main 2>&1
if ($LASTEXITCODE -eq 0) {
  Write-PsLog -Level "INFO" -Message "Force push succeeded: $PSScriptRoot"
} else {
  Write-PsLog -Level "ERROR" -Message "Force push failed ($PSScriptRoot): $($pushOut | Out-String)"
  exit 1
}

git reflog expire --expire=now --all 2>&1 | Out-Null
git gc --prune=now 2>&1 | Out-Null
Write-PsLog -Level "INFO" -Message "Garbage collection complete: $PSScriptRoot"
