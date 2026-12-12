$ErrorActionPreference = 'Stop'

$luau = Join-Path $PSScriptRoot '..\..\xxx\.tools\luau\luau.exe'
$functional = Join-Path $PSScriptRoot 'functional_input.luau'
if (-not (Test-Path -LiteralPath $luau -PathType Leaf)) {
    throw "FAIL: Luau runtime missing for functional input checks: $luau"
}
& $luau $functional
if ($LASTEXITCODE -ne 0) {
    throw 'FAIL: functional input model checks'
}
Write-Output 'PASS: functional input model checks'

function Read-Source([string] $Path) {
    return Get-Content -LiteralPath (Join-Path $PSScriptRoot "..\$Path") -Raw
}

function Assert-Contains([string] $Text, [string] $Pattern, [string] $Message) {
    if ($Text -notmatch $Pattern) {
        throw "FAIL: $Message"
    }
    Write-Output "PASS: $Message"
}

function Assert-File([string] $Path, [string] $Message) {
    if (-not (Test-Path -LiteralPath (Join-Path $PSScriptRoot "..\$Path") -PathType Leaf)) {
        throw "FAIL: $Message"
    }
    Write-Output "PASS: $Message"
}

function Get-FunctionBody([string] $Text, [string] $FunctionName) {
    $escaped = [regex]::Escape($FunctionName)
    $match = [regex]::Match($Text, "(?ms)^function\s+$escaped\b(?<body>.*?)(?=^function\s|\z)")
    if (-not $match.Success) {
        throw "FAIL: function $FunctionName not found"
    }
    return $match.Groups['body'].Value
}

$config = Read-Source 'src/utility/configManager.lua'
$toggle = Read-Source 'src/components/toggle.lua'
$slider = Read-Source 'src/components/slider.lua'
$dropdown = Read-Source 'src/components/dropdown.lua'
$keybind = Read-Source 'src/components/keybind.lua'
$autocomplete = Read-Source 'src/components/autocomplete.lua'
$checkboxGroup = Read-Source 'src/components/checkboxGroup.lua'
$priorityList = Read-Source 'src/components/priorityList.lua'
$radioGroup = Read-Source 'src/components/radioGroup.lua'
$console = Read-Source 'src/components/console.lua'
$input = Read-Source 'src/components/input.lua'
$instance = Read-Source 'src/utility/instance.lua'
$window = Read-Source 'src/components/window.lua'
$focusNavigator = Read-Source 'src/utility/focusNavigator.lua'
$paragraph = Read-Source 'src/components/paragraph.lua'
$example = Read-Source 'example.lua'
$runtime = Read-Source 'src/utility/runtime.lua'
$inputModel = Read-Source 'src/utility/inputModel.lua'
$inputDiagnostics = Read-Source 'src/utility/inputDiagnostics.lua'
$uiDiagnostics = Read-Source 'src/utility/uiDiagnostics.lua'
$themeStudio = Read-Source 'src/components/themeStudio.lua'
$init = Read-Source 'src/init.lua'
$utilityInit = Read-Source 'src/utility/init.lua'
$autoloadEnabled = Get-FunctionBody $config 'configManager:SetAutoloadEnabled'
$autoloadConfig = Get-FunctionBody $config 'configManager:SetAutoloadConfig'
$reloadProfile = Get-FunctionBody $config 'configManager:ReloadProfile'
$dropdownRefresh = Get-FunctionBody $dropdown 'dropdown:Refresh'

Assert-Contains $autoloadEnabled 'self:Flush\(\)' 'autoload enable flushes pending saves'
Assert-Contains $autoloadConfig 'self:Flush\(\)' 'autoload target flushes pending saves'
Assert-Contains $toggle 'persist\s*=\s*props\.Persist\s*~=\s*false\s*and\s*props\.persist\s*~=\s*false' 'toggle forwards persistence'
Assert-Contains $slider 'persist\s*=\s*props\.Persist\s*~=\s*false\s*and\s*props\.persist\s*~=\s*false' 'slider forwards persistence'
Assert-Contains $dropdown 'persist\s*=\s*props\.Persist\s*~=\s*false\s*and\s*props\.persist\s*~=\s*false' 'dropdown forwards persistence'
Assert-Contains $dropdownRefresh 'force\s*=\s*true' 'dropdown refresh can force changed selections'
Assert-Contains $keybind 'captureClickSuppressed' 'keybind capture suppresses the initiating click'
Assert-Contains $reloadProfile 'silentCallback\s*=\s*false' 'explicit reload invokes callbacks'
Assert-Contains $autocomplete 'GetPropertyChangedSignal\("Text"\)' 'autocomplete refreshes suggestions while typing'
Assert-Contains $autocomplete 'SuggestionsList' 'autocomplete renders a suggestion list'
Assert-Contains $autocomplete 'instance\.own\(rowMeta\.row,\s*reg:on\(flag' 'autocomplete unregisters registry listener on destroy'
Assert-Contains $checkboxGroup 'instance\.own\(rowMeta\.row,\s*reg:on\(flag' 'checkbox group unregisters registry listener on destroy'
Assert-Contains $priorityList 'instance\.own\(rowMeta\.row,\s*reg:on\(flag' 'priority list unregisters registry listener on destroy'
Assert-Contains $radioGroup 'instance\.own\(rowMeta\.row,\s*reg:on\(flag' 'radio group unregisters registry listener on destroy'
if ($console -match '\(row\s*::\s*any\)\._lines\s*=') { throw 'FAIL: console stores state on Roblox Frame instance' } else { Write-Output 'PASS: console does not store state on Roblox Frame instance' }
Assert-Contains $console 'table\.concat\(rawLines' 'console copy uses closure-owned line buffer'
Assert-Contains $instance 'IsA\("TextBox"\)' 'instance helper recognizes TextBox controls'
Assert-Contains $instance 'TextEditable\s*=\s*true' 'instance helper enables editable TextBox controls'
Assert-Contains $instance 'Active\s*=\s*true' 'instance helper enables TextBox focus acquisition'
Assert-Contains $paragraph 'TextEditable\s*=\s*false' 'read-only TextBox remains non-editable'
Assert-Contains $input 'displayedBuffer' 'password input tracks displayed and raw text separately'
Assert-Contains $input 'CursorPosition' 'password input handles cursor-position edits'
Assert-Contains $input 'explicitPersist\s*~=\s*false' 'text inputs persist unless explicitly disabled'
if ($input -match 'boxFrame\s*=\s*instance\.create\("TextButton"') { throw 'FAIL: editable input field is wrapped by a TextButton' } else { Write-Output 'PASS: editable input field has no button hitbox wrapper' }
if ([regex]::Matches($autocomplete, 'parentGroup\._registerElement').Count -ne 0) { throw 'FAIL: autocomplete registers twice' } else { Write-Output 'PASS: autocomplete has no duplicate registration' }
Assert-Contains $inputModel 'reconcileMaskedEdit' 'password edits use shared reconciliation model'
Assert-Contains $inputDiagnostics 'GetFocusedTextBox' 'input diagnostics records focused TextBox state'
Assert-Contains $inputDiagnostics 'Window\.InputBegan' 'input diagnostics records window input'
Assert-Contains $inputDiagnostics 'AbsolutePosition' 'input diagnostics records hitbox geometry'
Assert-Contains $inputDiagnostics 'Interactable' 'input diagnostics records interaction state'
Assert-Contains $uiDiagnostics 'inputTrace' 'diagnostics report includes input trace'
if ($example -match 'Sensitive input.*callback\("Sensitive input"\)') { throw 'FAIL: sensitive example callback exposes value' } else { Write-Output 'PASS: sensitive example callback is redacted' }
if ([regex]::Matches($input, 'componentSettings\.open\(').Count -ne 1) { throw 'FAIL: input settings popup opens exactly once' } else { Write-Output 'PASS: input settings popup opens exactly once' }
Assert-Contains $window 'GetFocusedTextBox' 'global shortcuts inspect focused TextBox state'
Assert-Contains $window 'focusedTextBox\s+and\s+focusedTextBox\s+~=\s+searchBox' 'global shortcuts avoid stealing TextBox focus'
Assert-Contains $window 'ReleaseFocus' 'hidden or disabled controls release TextBox focus'
Assert-Contains $focusNavigator 'GetFocusedTextBox' 'gamepad navigation respects native TextBox focus'
Assert-Contains $example 'Multiline\s*=\s*true' 'example demonstrates multiline input'
Assert-Contains $example 'Input\s*=\s*{' 'example demonstrates modal input'
Assert-Contains $runtime 'function runtime\.checkPresentationCapability' 'runtime capability check exists'
Assert-Contains $themeStudio 'tokens\s*=\s*draft' 'theme studio persists edited tokens'
Assert-Contains $config 'function configManager:SetCustomTheme' 'config manager persists custom themes'

foreach ($component in @('themeStudio','checkboxGroup','autocomplete','container','imageViewer','priorityList','radioGroup')) {
    Assert-Contains $init ([regex]::Escape("$component")) "public component $component is exported"
}

foreach ($utility in @('panelManager','updateManager','focusNavigator','componentDescriptor','uiDiagnostics','inputModality','units')) {
    Assert-Contains $utilityInit ([regex]::Escape("$utility")) "utility $utility is exported"
}

Assert-File 'scripts/build.ps1' 'standalone build script exists'
Assert-File 'dist/SubUI.lua' 'standalone distribution exists'
Assert-File 'main.lua' 'root executor entrypoint exists'
Assert-File 'example.lua' 'developer example exists'
$dist = Read-Source 'dist/SubUI.lua'
$main = Read-Source 'main.lua'
Assert-Contains $dist 'local function __require' 'distribution owns its module loader'
Assert-Contains $main 'local function __require' 'root entrypoint owns its module loader'
if ($dist -match 'require\(script') { throw 'FAIL: distribution has external script require calls' } else { Write-Output 'PASS: distribution has no external script require calls' }
if ($dist -match 'test04') { throw 'FAIL: distribution references legacy repository' } else { Write-Output 'PASS: distribution has no legacy repository references' }
if ($main -match 'require\(script') { throw 'FAIL: root entrypoint has external script require calls' } else { Write-Output 'PASS: root entrypoint has no external script require calls' }
$distNormalized = (Get-Content -LiteralPath (Join-Path $PSScriptRoot '..\dist\SubUI.lua') -Raw) -replace "`r`n", "`n"
$mainNormalized = (Get-Content -LiteralPath (Join-Path $PSScriptRoot '..\main.lua') -Raw) -replace "`r`n", "`n"
if ($distNormalized -ne $mainNormalized) { throw 'FAIL: root entrypoint differs from distribution' } else { Write-Output 'PASS: root entrypoint matches distribution' }
if ($example -match 'require\(script') { throw 'FAIL: example has external script require calls' } else { Write-Output 'PASS: example has no external script require calls' }
Assert-Contains $example 'loadstring' 'example uses loadstring initialization'
Assert-Contains $example 'loadstring\(game:HttpGet\(' 'example uses direct executor initialization'
Assert-Contains $example 'ruulovesyou/SUBI/dev/main\.lua\?t=' 'example uses the live dev bundle with cache busting'
Assert-Contains $example '\.\.\s*tostring\(os\.time\(\)\)' 'example uses timestamp cache busting'
if ($example -match 'readfile|SUBUI_LOCAL_BUNDLE|SubUI loader failed|request\s*=|syn\.') { throw 'FAIL: example contains loader abstractions or fallbacks' } else { Write-Output 'PASS: example has no loader abstractions or fallbacks' }
Assert-Contains $example 'SubUI:CreateWindow' 'example uses the public CreateWindow API'
foreach ($category in @('Basics','Inputs','Selections','Layout','Feedback','Window Management','Configuration','Diagnostics')) {
    Assert-Contains $example ([regex]::Escape($category)) "example includes $category category"
}
foreach ($doc in @('README.md','AGENTS.md','CHANGELOG.md','BACKLOG.md','docs/GETTING_STARTED.md','docs/API.md','docs/COMPONENTS.md','docs/CONFIGURATION.md','docs/THEMES.md','docs/COMPATIBILITY.md','docs/QA_REPORT.md')) {
    Assert-File $doc "documentation file $doc exists"
}

Write-Output 'All static regression contracts passed.'
