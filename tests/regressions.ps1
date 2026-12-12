$ErrorActionPreference = 'Stop'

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
$searchPortal = Read-Source 'src/components/searchPortal.lua'
$checkboxGroup = Read-Source 'src/components/checkboxGroup.lua'
$priorityList = Read-Source 'src/components/priorityList.lua'
$radioGroup = Read-Source 'src/components/radioGroup.lua'
$imageViewer = Read-Source 'src/components/imageViewer.lua'
$group = Read-Source 'src/components/group.lua'
$popover = Read-Source 'src/components/popover.lua'
$drag = Read-Source 'src/utility/drag.lua'
$panelManager = Read-Source 'src/utility/panelManager.lua'
$button = Read-Source 'src/components/button.lua'
$updatesModal = Read-Source 'src/components/updatesModal.lua'
$updateManager = Read-Source 'src/utility/updateManager.lua'
$updateManager = Read-Source 'src/utility/updateManager.lua'
$console = Read-Source 'src/components/console.lua'
$input = Read-Source 'src/components/input.lua'
$instance = Read-Source 'src/utility/instance.lua'
$window = Read-Source 'src/components/window.lua'
$focusNavigator = Read-Source 'src/utility/focusNavigator.lua'
$paragraph = Read-Source 'src/components/paragraph.lua'
$example = Read-Source 'example.lua'
$runtime = Read-Source 'src/utility/runtime.lua'
$themeStudio = Read-Source 'src/components/themeStudio.lua'
$input = Read-Source 'src/components/input.lua'
$instance = Read-Source 'src/utility/instance.lua'
$window = Read-Source 'src/components/window.lua'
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
Assert-Contains $input 'TextEditable\s*=\s*true' 'text input is explicitly editable'
Assert-Contains $input 'Active\s*=\s*true' 'text input captures focus'
Assert-Contains $input 'Interactable\s*=\s*true' 'text input accepts interaction'
Assert-Contains $instance 'if not props or props.Interactable == nil' 'all TextBoxes accept interaction by default'
Assert-Contains $instance 'if inst:IsA\("GuiObject"\)[\s\S]{0,220}inst.Interactable = true' 'all GuiObject ancestors accept interaction by default'
Assert-Contains $window 'Name = "SearchInput"[\s\S]{0,700}Interactable\s*=\s*true' 'search input accepts interaction'
Assert-Contains $window 'Interactable\s*=\s*true' 'window root accepts interaction'
Assert-Contains $input 'Name = "FieldInput"[\s\S]{0,500}TextButton' 'input pill is a focusable button'
Assert-Contains $input 'fieldButton\.MouseButton1Click' 'input pill captures focus'
Assert-Contains $input 'Focused:Connect[\s\S]{0,300}setDisplayText\(rawBuffer\)' 'password reveals raw text while editing'
Assert-Contains $input 'FocusLost:Connect[\s\S]{0,450}passwordHidden' 'password masks only after focus is lost'
Assert-Contains $popover 'blockMainFrame' 'external search dimming does not disable the main frame'
Assert-Contains $popover 'local blockMainFrame[\s\S]{0,180}win\._mainFrame\.Interactable\s*=\s*not blockMainFrame' 'popover assignment is parser-safe Luau'
Assert-Contains $popover 'local onOutside = self\._externalOnOutside' 'popover close captures external cleanup'
Assert-Contains $searchPortal 'resBtn\.MouseButton1Down' 'search result activates before FocusLost'
if ($searchPortal -match 'initScope:delay\(0\.15') { throw 'FAIL: search close delays direct input handoff' } else { Write-Output 'PASS: search closes without handoff delay' }
Assert-Contains $searchPortal 'CanvasPosition' 'search keyboard navigation scrolls highlighted rows'
Assert-Contains $searchPortal 'task\.defer' 'search activation waits for layout updates'
Assert-Contains $dropdown 'body\.CanvasPosition\s*=\s*Vector2\.zero' 'dropdown filtering resets scroll'
Assert-Contains $autocomplete 'win\._popover' 'autocomplete uses popup interaction state'
if ([regex]::Matches($autocomplete, 'parentGroup\._registerElement').Count -ne 0) { throw 'FAIL: autocomplete registers twice' } else { Write-Output 'PASS: autocomplete has no duplicate registration' }
Assert-Contains $group 'CreateImageViewer[\s\S]{0,250}self:_registerElement' 'image viewer registers through group'
Assert-Contains $drag 'onMove:\s*\(\(Vector2\)\s*->\s*\(\)\)\?' 'drag supports move callbacks'
Assert-Contains $panelManager 'onMove\s*=\s*function' 'panel drag consumes move callbacks'
Assert-Contains $config 'SetDockPreference' 'dock preferences persist'
Assert-Contains $priorityList 'AbsolutePosition\.Y' 'priority list snapshots row positions'
Assert-Contains $button 'instance\.setDisabled\(rowMeta\.row,\s*true\)' 'disabled buttons update interaction state on init'
if ($updateManager -match 'â€¢' -or $updatesModal -match 'â€¢' -or $window -match 'â€¢') { throw 'FAIL: mojibake bullet remains' } else { Write-Output 'PASS: mojibake bullets removed' }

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
Assert-File 'liveupdate.md' 'live update payload exists'
$liveUpdate = Read-Source 'liveupdate.md'
Assert-Contains $liveUpdate '^version:\s*\d+\.\d+' 'live update payload has a valid version'
Assert-Contains $liveUpdate 'Input and Search Reliability' 'live update payload describes current fixes'
Assert-Contains $updateManager 'DEFAULT_URL\s*=\s*"https://raw\.githubusercontent\.com/ruulovesyou/SUBI/refs/heads/main/liveupdate\.md"' 'update checker uses canonical main payload URL'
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
Assert-Contains $example 'ruulovesyou/SUBI/7b27f18/main\.lua"\s*,\s*true' 'example uses the verified main bundle with executor caching enabled'
if ($example -match 'os\.time\(\)') { throw 'FAIL: example adds an unnecessary timestamp to the requested loader' } else { Write-Output 'PASS: example uses the requested direct loader URL' }
if ($example -match 'readfile|SUBUI_LOCAL_BUNDLE|SubUI loader failed|request\s*=|syn\.') { throw 'FAIL: example contains loader abstractions or fallbacks' } else { Write-Output 'PASS: example has no loader abstractions or fallbacks' }
Assert-Contains $example 'SubUI:CreateWindow' 'example uses the public CreateWindow API'
foreach ($category in @('Basics','Inputs','Selections','Layout','Feedback','Window Management','Configuration','Diagnostics')) {
    Assert-Contains $example ([regex]::Escape($category)) "example includes $category category"
}
foreach ($doc in @('README.md','AGENTS.md','CHANGELOG.md','BACKLOG.md','docs/GETTING_STARTED.md','docs/API.md','docs/COMPONENTS.md','docs/CONFIGURATION.md','docs/THEMES.md','docs/COMPATIBILITY.md','docs/QA_REPORT.md')) {
    Assert-File $doc "documentation file $doc exists"
}

Write-Output 'All static regression contracts passed.'
