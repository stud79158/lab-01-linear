$ErrorActionPreference = 'Stop'
$labDir = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$projectRoot = Split-Path $labDir -Parent
$tempRoot = [System.IO.Path]::GetFullPath([System.IO.Path]::GetTempPath()).TrimEnd('\') + '\'
$tempDir = Join-Path $tempRoot ('prog-t1-lab01-tests-' + [guid]::NewGuid().ToString('N'))
$tempExe = Join-Path $tempDir 'main.exe'
$compiler = Join-Path $projectRoot 'w64devkit\bin\g++.exe'
$successfulChecks = 0
$failedTests = 0
$setupFailed = $false
$pushedLocation = $false
$tests = @(
  [pscustomobject]@{
    Input = '16.74'
    Expected = @('Triangle: 9.664844', 'Pentagon: 14.239895', 'Octagon: 21.871864', 'Decagon: 27.085889', 'Octagon check: 21.871864')
  },
  [pscustomobject]@{
    Input = '1'
    Expected = @('Triangle: 0.577350', 'Pentagon: 0.850651', 'Octagon: 1.306563', 'Decagon: 1.618034', 'Octagon check: 1.306563')
  },
  [pscustomobject]@{
    Input = '2'
    Expected = @('Triangle: 1.154701', 'Pentagon: 1.701302', 'Octagon: 2.613126', 'Decagon: 3.236068', 'Octagon check: 2.613126')
  }
)
$totalChecks = $tests.Count * 7

try {
  New-Item -ItemType Directory -Path $tempDir | Out-Null
  Push-Location $projectRoot
  $pushedLocation = $true
  & $compiler -std=c++17 -Wall -Wextra -pedantic-errors `
    -B '.\w64devkit\lib\gcc\x86_64-w64-mingw32\16.2.0\' `
    -B '.\w64devkit\lib\' `
    -L '.\w64devkit\lib\gcc\x86_64-w64-mingw32\16.2.0\' `
    -L '.\w64devkit\lib\' `
    '.\lab-01-linear\main.cpp' -o $tempExe
  $compileExitCode = $LASTEXITCODE
  Pop-Location
  $pushedLocation = $false
  if ($compileExitCode -ne 0) {
    throw "Compilation failed with exit code $compileExitCode."
  }

  foreach ($test in $tests) {
    $startInfo = New-Object System.Diagnostics.ProcessStartInfo
    $startInfo.FileName = $tempExe
    $startInfo.WorkingDirectory = $labDir
    $startInfo.UseShellExecute = $false
    $startInfo.CreateNoWindow = $true
    $startInfo.RedirectStandardInput = $true
    $startInfo.RedirectStandardOutput = $true
    $startInfo.RedirectStandardError = $true
    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $startInfo
    [void]$process.Start()
    $process.StandardInput.WriteLine($test.Input)
    $process.StandardInput.Close()
    $output = $process.StandardOutput.ReadToEnd()
    $errorOutput = $process.StandardError.ReadToEnd()
    $process.WaitForExit()
    $actual = @($output.TrimEnd() -split '\r?\n')
    $checks = 0
    $testFailed = $false

    if ($process.ExitCode -eq 0) {
      $checks++
    } else {
      $testFailed = $true
      Write-Output "  FAIL: program exit code was $($process.ExitCode), expected 0."
    }

    if ($actual.Count -eq $test.Expected.Count) {
      $checks++
    } else {
      $testFailed = $true
      Write-Output "  FAIL: expected 5 output lines, received $($actual.Count)."
    }

    for ($i = 0; $i -lt $test.Expected.Count; $i++) {
      if ($i -lt $actual.Count -and $actual[$i] -ceq $test.Expected[$i]) {
        $checks++
      } else {
        $testFailed = $true
        $actualLine = if ($i -lt $actual.Count) { $actual[$i] } else { '<missing>' }
        Write-Output "  FAIL: expected '$($test.Expected[$i])', received '$actualLine'."
      }
    }

    if ($testFailed) {
      $failedTests++
      Write-Output "a=$($test.Input): FAIL ($checks/7 checks passed)"
      if ($errorOutput) { Write-Output $errorOutput.TrimEnd() }
    } else {
      Write-Output "a=$($test.Input): PASS ($checks/7 checks passed)"
    }
    $successfulChecks += $checks
    $process.Dispose()
  }
} catch {
  $setupFailed = $true
  Write-Output "Test setup failed: $($_.Exception.Message)"
} finally {
  if ($pushedLocation) { Pop-Location }
  $resolvedTempDir = [System.IO.Path]::GetFullPath($tempDir)
  if ($resolvedTempDir.StartsWith($tempRoot, [System.StringComparison]::OrdinalIgnoreCase) -and (Test-Path -LiteralPath $resolvedTempDir)) {
    Remove-Item -LiteralPath $resolvedTempDir -Recurse -Force
  } elseif (Test-Path -LiteralPath $resolvedTempDir) {
    Write-Output 'Refusing to remove a temporary directory outside the system temp folder.'
    $setupFailed = $true
  }
}

if ($setupFailed) { $testsPassed = 0 } else { $testsPassed = $tests.Count - $failedTests }
Write-Output "Tests passed: $testsPassed of $($tests.Count)"
Write-Output "Successful checks: $successfulChecks of $totalChecks"
if ($setupFailed -or $failedTests -gt 0 -or $successfulChecks -ne $totalChecks) { exit 1 }
exit 0

