param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("check-system-dep", "install-python-dep", "compile", "stubgen", "test", "wheel")]
    [string]$Task
)

$ErrorActionPreference = "Stop"

function Test-Command {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Name
    )

    return $null -ne (Get-Command $Name -ErrorAction SilentlyContinue)
}

function Require-Command {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Name,
        [Parameter(Mandatory = $true)]
        [string]$Message
    )

    if (-not (Test-Command -Name $Name)) {
        throw $Message
    }
}

function Invoke-Uv {
    param(
        [Parameter(ValueFromRemainingArguments = $true)]
        [string[]]$Arguments
    )

    & uv @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "uv command failed: uv $($Arguments -join ' ')"
    }
}

function Assert-SystemDependencies {
    Require-Command -Name "uv" -Message "uv not found. Install uv first: https://docs.astral.sh/uv/"
    Require-Command -Name "nvcc" -Message "nvcc not found. Install the CUDA toolkit and make sure nvcc is on PATH."
    Require-Command -Name "cmake" -Message "cmake not found. Install CMake and make sure it is on PATH."

    try {
        $cl = Get-Command "cl.exe" -ErrorAction Stop
        Write-Host "Using MSVC host compiler at $($cl.Source)"
    } catch {
        throw "cl.exe not found. Run this script from a Visual Studio Developer PowerShell with MSVC C++ build tools installed."
    }
}

switch ($Task) {
    "check-system-dep" {
        Assert-SystemDependencies
    }
    "install-python-dep" {
        Assert-SystemDependencies
        Invoke-Uv sync
    }
    "compile" {
        Assert-SystemDependencies
        Invoke-Uv pip install scikit-build-core nanobind ninja cmake
        Invoke-Uv sync --no-default-groups --group build
        Invoke-Uv pip install -ve . --no-build-isolation
    }
    "stubgen" {
        Assert-SystemDependencies
        Invoke-Uv run --group build -m nanobind.stubgen -m mach._cuda_impl -O src/mach/
    }
    "test" {
        Assert-SystemDependencies
        Invoke-Uv run --group test --group array --group compare pytest tests -v -s --benchmark-disable --save-output
    }
    "wheel" {
        Assert-SystemDependencies
        Invoke-Uv build
    }
}
