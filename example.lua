-- SubUI v2 Component Explorer
-- Executor entry point. It supports an injected local bundle, readfile, and GitHub fallback.

local globalEnv = if type(getgenv) == "function" then getgenv() else _G
local REMOTE_BUNDLE_URL = "https://raw.githubusercontent.com/ruulovesyou/SUBI/dev/main.lua"
local LOCAL_BUNDLE_NAMES = { "SubUI.lua", "Sub_UIv2/dist/SubUI.lua", "SUBI/dist/SubUI.lua" }

local function compile(source: string, chunkName: string)
    local loader = loadstring or load
    assert(type(loader) == "function", "This executor does not expose loadstring/load")
    local fn, err = loader(source, chunkName)
    assert(fn, tostring(err))
    return fn()
end

local function readLocalBundle(): string?
    if type(globalEnv.SUBUI_LOCAL_BUNDLE) == "string" then
        return globalEnv.SUBUI_LOCAL_BUNDLE
    end
    if type(readfile) ~= "function" then
        return nil
    end
    for _, filename in ipairs(LOCAL_BUNDLE_NAMES) do
        local ok, body = pcall(readfile, filename)
        if ok and type(body) == "string" and #body > 0 then
            return body
        end
    end
    return nil
end

local function fetchRemote(url: string): string
    local function responseBody(response: any): string?
        if type(response) ~= "table" or type(response.Body) ~= "string" then
            return nil
        end
        local status = tonumber(response.StatusCode)
        if response.Success == false or (status and (status < 200 or status >= 300)) then
            return nil
        end
        return response.Body
    end

    if type(globalEnv.request) == "function" then
        local ok, response = pcall(globalEnv.request, { Url = url, Method = "GET" })
        local body = if ok then responseBody(response) else nil
        if body then return body end
    end
    local synLib = rawget(_G, "syn")
    if synLib and type(synLib.request) == "function" then
        local ok, response = pcall(synLib.request, { Url = url, Method = "GET" })
        local body = if ok then responseBody(response) else nil
        if body then return body end
    end
    assert(game and type(game.HttpGet) == "function", "No executor HTTP client is available")
    local ok, body = pcall(function() return game:HttpGet(url, true) end)
    if ok and type(body) == "string" and #body > 0 then return body end
    local okFallback, fallbackBody = pcall(function() return game:HttpGet(url) end)
    assert(okFallback and type(fallbackBody) == "string" and #fallbackBody > 0, "SubUI HTTP request returned no source")
    return fallbackBody
end

local function loadSubUI()
    local override = globalEnv.SUBUI_LOCAL_BUNDLE
    if type(override) == "string" and #override > 0 then
        return compile(override, "@SubUI-local-override")
    end

    local remoteOk, remoteResult = pcall(function()
        return compile(fetchRemote(REMOTE_BUNDLE_URL .. "?t=" .. tostring(os.time())), "@SubUI-remote")
    end)
    if remoteOk and type(remoteResult) == "table" then
        return remoteResult
    end

    local localSource = readLocalBundle()
    if localSource then
        local localOk, localResult = pcall(function() return compile(localSource, "@SubUI-local-file") end)
        if localOk and type(localResult) == "table" then
            return localResult
        end
        error("SubUI loader failed. Remote: " .. tostring(remoteResult) .. ". Local bundle also failed.")
    end
    error("SubUI loader failed. Remote: " .. tostring(remoteResult) .. ". No local bundle was found.")
end

local SubUI = loadSubUI()
local components = assert(SubUI.Components, "SubUI.Components is unavailable")
local window = SubUI:CreateWindow({
    Title = "SubUI v2 Component Explorer",
    Theme = "Obsidian",
    ConfigFolder = "SubUI",
    ConfigName = "component-explorer",
    ToggleKey = "RightShift",
})

local function announce(message: string)
    window:Notify({ Title = "Component Explorer", Content = message, Duration = 2.5, Icon = "info" })
end

local function callback(label: string)
    return function(value: any, oldValue: any)
        announce(label .. ": " .. tostring(value) .. " (was " .. tostring(oldValue) .. ")")
    end
end

-- Basics: primitive controls, callbacks, descriptions, status dots, settings, and button variants.
local basics = window:CreateTab({ Title = "Basics", Icon = "sliders-horizontal" })
local primitive = basics:CreateGroup({ Title = "Primitive controls", Icon = "toggle-right" })
primitive:CreateParagraph({
    Title = "SubUI v2 Component Explorer",
    Text = "Every section is an executable API example. Change controls, inspect flags, and use the management tabs.",
})
primitive:CreateToggle({
    Flag = "basicToggle",
    Title = "Toggle",
    Description = "Persisted boolean with callback and status dot",
    Default = true,
    StatusDot = true,
    Callback = callback("Toggle"),
})
primitive:CreateCheckbox({
    Flag = "basicCheckbox",
    Title = "Checkbox",
    Default = false,
    Callback = callback("Checkbox"),
})
primitive:CreateSegmented({
    Flag = "basicSegment",
    Title = "Segmented",
    Options = { "One", "Two", "Three" },
    Default = "One",
    Callback = callback("Segmented"),
})
primitive:CreateNested({ Title = "Nested variants", Tabs = { "General", "Advanced" } })
primitive:CreateButton({
    Flag = "basicButton",
    Title = "Button",
    ButtonText = "Run callback",
    Callback = function() announce("Button callback fired") end,
})
primitive:CreateButton({
    Flag = "destructiveButton",
    Title = "Destructive button",
    ButtonText = "Confirm action",
    Destructive = true,
    Confirm = { Title = "Confirm", Text = "Run the destructive callback?" },
    Callback = function() announce("Confirmed destructive callback") end,
})
primitive:CreateText({ Title = "Text alias", Text = "CreateText delegates to CreateParagraph." })
primitive:CreateDivider({})

-- Inputs: text, number, stepper, validation, sensitivity, sliders, color, and keybind callbacks.
local inputs = window:CreateTab({ Title = "Inputs", Icon = "keyboard" })
local inputGroup = inputs:CreateGroup({ Title = "Input variants", Icon = "text-cursor-input" })
local textInput = inputGroup:CreateInput({
    Flag = "textInput",
    Title = "Text input",
    Mode = "text",
    Placeholder = "Type text",
    Default = "hello",
    Callback = callback("Text input"),
})
inputGroup:CreateInput({
    Flag = "numberInput",
    Title = "Number input",
    Mode = "number",
    Default = 12,
    Min = 0,
    Max = 100,
    Step = 1,
    Validate = function(value)
        local number = tonumber(value)
        return number ~= nil and number >= 0, "Enter a non-negative number"
    end,
    Callback = callback("Number input"),
})
inputGroup:CreateInput({
    Flag = "stepperInput",
    Title = "Stepper input",
    Mode = "stepper",
    Default = 5,
    Min = 0,
    Max = 20,
    Step = 1,
    Callback = callback("Stepper"),
})
inputGroup:CreateInput({
    Flag = "sensitiveInput",
    Title = "Sensitive input",
    Sensitive = true,
    Password = true,
    Persist = false,
    Callback = callback("Sensitive input"),
})
local slider = inputGroup:CreateSlider({
    Flag = "volume",
    Title = "Slider",
    Description = "Range, step, unit, settings, and persistence",
    Min = 0,
    Max = 100,
    Step = 5,
    Unit = "%",
    Default = 50,
    Settings = { { Type = "toggle", Flag = "volumeBoost", Title = "Boost", Default = false } },
    Callback = callback("Slider"),
})
local dualSlider = inputGroup:CreateDual({
    Flag = "range",
    Title = "Dual slider",
    Min = 0,
    Max = 100,
    Step = 1,
    Unit = "ms",
    Default = { 20, 80 },
    Callback = callback("Dual slider"),
})
local color = inputGroup:CreateColorPicker({
    Flag = "accentColor",
    Title = "Color picker",
    Default = "#55A6FF",
    Callback = callback("Color picker"),
    OnAlphaChanged = function(alpha) announce("Alpha: " .. tostring(alpha)) end,
})
local keybind = inputGroup:CreateKeybind({
    Flag = "actionKey",
    Title = "Keybind",
    Default = { key = "F", mode = "Hold" },
    OnActivated = function() announce("Keybind activated") end,
    Callback = callback("Keybind"),
})
inputGroup:CreateButton({
    Title = "Exercise input methods",
    ButtonText = "Set / Get / Error",
    Callback = function()
        textInput:Set("updated by button")
        textInput:SetError(nil)
        slider:Set(75)
        dualSlider:Set({ 25, 90 })
        color:Set("#FFAA55", 0.8)
        announce("Input Set/Get methods exercised")
    end,
})

-- Selections: single/multi choices and the integrated data-driven controls.
local selections = window:CreateTab({ Title = "Selections", Icon = "list-checks" })
local selectionGroup = selections:CreateGroup({ Title = "Selection components", Icon = "list-filter" })
local dropdown = selectionGroup:CreateDropdown({
    Flag = "singleChoice",
    Title = "Dropdown",
    Options = { "Alpha", "Beta", "Gamma" },
    Default = "Alpha",
    Placeholder = "Choose one",
    Callback = callback("Dropdown"),
})
local multi = selectionGroup:CreateMulti({
    Flag = "multiChoice",
    Title = "Multi-select dropdown",
    Options = { "Red", "Green", "Blue" },
    Default = { "Red", "Blue" },
    Callback = callback("Multi-select"),
})
local autocomplete = selectionGroup:CreateAutocomplete({
    Flag = "autocomplete",
    Title = "Autocomplete",
    Suggestions = { "alpha", "beta", "gamma", "delta" },
    Default = "alpha",
    Callback = callback("Autocomplete"),
})
local checkboxGroup = selectionGroup:CreateCheckboxGroup({
    Flag = "checkboxGroup",
    Title = "Checkbox group",
    Options = {
        { Id = "logs", Title = "Logs" },
        { Id = "metrics", Title = "Metrics" },
        { Id = "traces", Title = "Traces" },
    },
    Default = { "logs" },
    Callback = callback("Checkbox group"),
})
local radioGroup = selectionGroup:CreateRadioGroup({
    Flag = "radioGroup",
    Title = "Radio group",
    Options = {
        { Id = "compact", Title = "Compact" },
        { Id = "comfortable", Title = "Comfortable" },
    },
    Default = "compact",
    AllowNone = true,
    Callback = callback("Radio group"),
})
local priority = selectionGroup:CreatePriorityList({
    Flag = "priority",
    Title = "Priority list",
    Items = {
        { Id = "first", Title = "First" },
        { Id = "second", Title = "Second" },
        { Id = "third", Title = "Third" },
    },
    Default = { "first", "second", "third" },
    Callback = callback("Priority list"),
})
selectionGroup:CreateButton({
    Title = "Refresh and inspect selections",
    ButtonText = "Refresh / GetSuggestions",
    Callback = function()
        dropdown:Refresh({ "Alpha", "Delta", "Gamma" })
        multi:Refresh({ "Red", "Blue" })
        announce("Autocomplete suggestions: " .. table.concat(autocomplete:GetSuggestions("a"), ", "))
        announce("Selected: " .. tostring(radioGroup:Get()))
        priority:Set(priority:Get())
        checkboxGroup:Set(checkboxGroup:Get())
    end,
})

-- Layout: containers, grid, display, image placeholder, and console methods.
local layout = window:CreateTab({ Title = "Layout", Icon = "layout-grid" })
local layoutGroup = layout:CreateGroup({ Title = "Containers and display", Icon = "panel-top" })
local stack = layoutGroup:CreateContainer({
    Name = "HorizontalStack",
    Direction = "Horizontal",
    Gap = 8,
    Align = "Center",
    Overflow = "Clip",
})
stack:CreateStatus({ Flag = "stackStatus", Title = "Stack status", Default = "Ready" })
stack:CreateStat({ Flag = "stackStat", Title = "Stack stat", Default = 42, Format = function(v) return tostring(v) .. " pts" end })
local grid = layoutGroup:CreateGrid({ Name = "ControlGrid", MinCellWidth = 150, MaxColumns = 3, CellHeight = 38, Gap = 6 })
grid:CreateToggle({ Flag = "gridOne", Title = "Grid one", Default = true })
grid:CreateToggle({ Flag = "gridTwo", Title = "Grid two", Default = false })
grid:CreateCheckbox({ Flag = "gridThree", Title = "Grid three", Default = true })
local progress = layoutGroup:CreateProgress({
    Flag = "progress",
    Title = "Progress",
    Range = { 0, 100 },
    Default = 35,
    Text = "Loading",
    Format = function(value, minValue, maxValue) return string.format("%d/%d", value, maxValue) end,
})
local image = layoutGroup:CreateImageViewer({
    Title = "Image viewer",
    Asset = "",
    Height = 120,
    MinZoom = 1,
    MaxZoom = 3,
})
local console = layoutGroup:CreateConsole({
    Flag = "console",
    Title = "Console",
    Follow = true,
    Timestamps = true,
    MaxLines = 30,
})
console:Info("Console initialized")
console:Success("All layout components mounted")
layoutGroup:CreateButton({
    Title = "Exercise layout methods",
    ButtonText = "Update display",
    Callback = function()
        progress:Set(80)
        progress:SetRange(0, 120)
        progress:SetText("Updated")
        progress:SetIndeterminate(false)
        image:SetZoom(2)
        console:Append("append", "log")
        console:Warn("warning")
        console:Error("error")
        console:Clear()
        console:Log("log after clear")
        announce("Progress, image zoom, and console methods exercised")
    end,
})

-- Feedback: notifications, modal/popover APIs, theme studio, and compatibility exports.
local feedback = window:CreateTab({ Title = "Feedback", Icon = "message-square" })
local feedbackGroup = feedback:CreateGroup({ Title = "Feedback and overlays", Icon = "bell" })
feedbackGroup:CreateButton({
    Title = "Notification",
    ButtonText = "Notify",
    Callback = function() window:Notify({ Title = "Notice", Content = "Notification component", Icon = "bell", Duration = 4 }) end,
})
feedbackGroup:CreateButton({
    Title = "Confirm popover",
    ButtonText = "Confirm",
    Callback = function() window:Confirm("Confirm", "Popover confirmation component", function() announce("Confirmed") end) end,
})
feedbackGroup:CreateButton({
    Title = "Modal",
    ButtonText = "Open modal",
    Callback = function()
        local modal = window:CreateModal({
            Title = "Modal component",
            Body = "This uses the public Window:CreateModal API.",
            Icon = "layers",
            Width = 280,
            Input = {
                Placeholder = "Optional value",
                Validate = function(value) return value ~= "", "Value is required" end,
            },
            OnConfirm = function(value) announce("Modal confirmed: " .. tostring(value)) end,
            OnCancel = function() announce("Modal cancelled") end,
        })
        return modal
    end,
})
feedbackGroup:CreateButton({
    Title = "Theme Studio",
    ButtonText = "Open draft",
    Callback = function()
        local studio = window:OpenThemeStudio()
        local draft = studio:GetDraft()
        studio:SetToken("accent", draft.accent)
        studio:AuditContrast()
        studio:Cancel()
        announce("Theme Studio draft created, audited, and cancelled")
    end,
})
feedbackGroup:CreateParagraph({
    Title = "Exported components",
    Text = "Window, Tab, Group, ThemeStudio, Popover, Tooltip, Notification, and all control modules are available through SubUI.Components.",
})

-- Window Management: navigation, visibility, density, scale, themes, categories, and lifecycle.
local management = window:CreateTab({ Title = "Window Management", Icon = "panel-left" })
local managementGroup = management:CreateGroup({ Title = "Window methods", Icon = "settings-2" })
managementGroup:CreateButton({ Title = "Collapse", ButtonText = "SetCollapsed", Callback = function() window:SetCollapsed(true) end })
managementGroup:CreateButton({ Title = "Expand", ButtonText = "SetCollapsed", Callback = function() window:SetCollapsed(false) end })
managementGroup:CreateButton({ Title = "Density", ButtonText = "Compact", Callback = function() window:SetDensity("Compact") end })
managementGroup:CreateButton({ Title = "Touch mode", ButtonText = "Toggle", Callback = function() window:SetTouch(true) end })
managementGroup:CreateButton({ Title = "Scale", ButtonText = "Standard", Callback = function() window:SetScale(1) end })
managementGroup:CreateButton({ Title = "Theme", ButtonText = "ChangeTheme", Callback = function() window:ChangeTheme("Graphite") end })
managementGroup:CreateButton({ Title = "Visibility", ButtonText = "ToggleHide", Callback = function() window:ToggleHide() end })
managementGroup:CreateButton({ Title = "Navigate", ButtonText = "Basics", Callback = function() window:Navigate("Basics") end })
managementGroup:CreateButton({ Title = "Category alias", ButtonText = "CreateSection", Callback = function() window:CreateSection("Explorer") end })
managementGroup:CreateButton({ Title = "Detach", ButtonText = "Detach", Callback = function() window:Detach() end })
managementGroup:CreateButton({ Title = "Restore", ButtonText = "SetVisible", Callback = function() window:SetVisible(true) end })

-- Configuration: snapshots, flag APIs, persistence entry points, styles, and security helpers.
local configuration = window:CreateTab({ Title = "Configuration", Icon = "save" })
local configGroup = configuration:CreateGroup({ Title = "Configuration and flags", Icon = "database" })
configGroup:CreateButton({ Title = "Save", ButtonText = "SaveConfig", Callback = function() SubUI:SaveConfig() end })
configGroup:CreateButton({ Title = "Load", ButtonText = "LoadConfig", Callback = function() SubUI:LoadConfig() end })
configGroup:CreateButton({
    Title = "Snapshot / restore",
    ButtonText = "Exercise",
    Callback = function()
        local snapshot = window:Snapshot()
        window:SetFlag("basicToggle", false)
        window:Restore(snapshot)
        announce("Snapshot restored; current toggle is " .. tostring(window:GetFlag("basicToggle")))
    end,
})
configGroup:CreateButton({
    Title = "Styles",
    ButtonText = "Register style",
    Callback = function()
        SubUI:SetGlobalStyle({ Accent = "#55A6FF" })
        SubUI:SetComponentStyle("Toggle", { Height = 22 })
        SubUI:RegisterStyle("ExplorerStyle", { Accent = "#55A6FF" })
        SubUI:GetGlobalStyle()
        SubUI:GetComponentStyle("Toggle")
        SubUI:GetStyle("ExplorerStyle")
        announce("Style APIs exercised")
    end,
})
configGroup:CreateButton({
    Title = "Security",
    ButtonText = "Probe",
    Callback = function()
        SubUI:SetSecurityProfile("Balanced")
        SubUI:SetZeroAsset(true)
        SubUI:ProbeSecurityCapabilities(true)
        SubUI:GetSecurityDiagnostics(window)
        window:GetSecurityDiagnostics()
        window:AuditAssets()
        announce("Security and asset audit APIs exercised")
    end,
})
configGroup:CreateButton({
    Title = "Control state",
    ButtonText = "Visible / disabled",
    Callback = function()
        window:SetControlDisabled("basicToggle", true)
        window:SetControlVisible("basicToggle", true)
        window:Reset("basicToggle")
        window:On("basicToggle", callback("Window.On"))
        announce("Control visibility, disabled, reset, and On APIs exercised")
    end,
})

-- Diagnostics: diagnostics exports and the utility surface are deliberately reachable from one place.
local diagnostics = window:CreateTab({ Title = "Diagnostics", Icon = "wrench" })
local diagnosticsGroup = diagnostics:CreateGroup({ Title = "Diagnostics and utilities", Icon = "scan-search" })
diagnosticsGroup:CreateButton({
    Title = "Collect diagnostics",
    ButtonText = "Collect",
    Callback = function()
        local report = window:CollectDiagnostics({ Layout = true, Contrast = true, Resources = true })
        announce("Diagnostics collected: " .. tostring(report.layoutIssues and #report.layoutIssues or 0) .. " layout issues")
    end,
})
diagnosticsGroup:CreateButton({
    Title = "Export issue bundle",
    ButtonText = "Preview",
    Callback = function()
        local ok = window:ExportIssueBundle({ PreviewOnly = true })
        announce("Issue bundle preview: " .. tostring(ok))
    end,
})
diagnosticsGroup:CreateParagraph({
    Title = "Utility inventory",
    Text = "ConfigManager, ComponentDescriptor, FocusNavigator, InputModality, PanelManager, UIDiagnostics, Units, and UpdateManager are exported in SubUI.Utility.",
})

return window
