--!strict
-- Bounded, redacted TextBox interaction telemetry for live diagnostics.

local runtime = require(script.runtime)

local inputDiagnostics = {}
local MAX_RECORDS = 128

local function readProperty(target: any, property: string, fallback: any): any
    local ok, value = pcall(function() return target[property] end)
    return if ok then value else fallback
end

local function textLength(target: TextBox): number
    local value = readProperty(target, "Text", "")
    if typeof(value) ~= "string" then return 0 end
    return utf8.len(value) or #value
end

local function geometry(target: GuiObject?): { [string]: any }?
    if not target then return nil end
    local pos = readProperty(target, "AbsolutePosition", Vector2.zero)
    local size = readProperty(target, "AbsoluteSize", Vector2.zero)
    return {
        x = if typeof(pos) == "Vector2" then math.round(pos.X) else 0,
        y = if typeof(pos) == "Vector2" then math.round(pos.Y) else 0,
        width = if typeof(size) == "Vector2" then math.round(size.X) else 0,
        height = if typeof(size) == "Vector2" then math.round(size.Y) else 0,
        zIndex = readProperty(target, "ZIndex", 0),
        visible = readProperty(target, "Visible", false) == true,
        active = readProperty(target, "Active", false) == true,
        interactable = readProperty(target, "Interactable", nil),
    }
end

function inputDiagnostics.new(window: any, debugLogging: boolean?): any
    local self = {
        _window = window,
        _records = {} :: { any },
        _connections = {} :: { any },
        _attached = setmetatable({}, { __mode = "k" }) :: { [Instance]: boolean },
        _debugLogging = debugLogging == true,
        _sequence = 0,
    }

    local function record(eventName: string, box: TextBox?, label: string?, input: InputObject?)
        self._sequence += 1
        local uis = runtime.UserInputService
        local focused = if uis and uis.GetFocusedTextBox then uis:GetFocusedTextBox() else nil
        local pop = window._popover
        local main = window._mainFrame
        local recordValue = {
            sequence = self._sequence,
            event = eventName,
            label = label or (if box then box.Name else "window"),
            textLength = if box then textLength(box) else nil,
            focused = box ~= nil and focused == box,
            focusedTextBox = if focused then focused.Name else nil,
            inputType = if input then tostring(readProperty(input, "UserInputType", "unknown")) else nil,
            keyCode = if input then tostring(readProperty(input, "KeyCode", "unknown")) else nil,
            box = geometry(box),
            row = if box and box.Parent and box.Parent:IsA("GuiObject") then geometry(box.Parent) else nil,
            overlay = {
                mainInteractable = if main then readProperty(main, "Interactable", nil) else nil,
                searchVisible = window._searchPop and window._searchPop.Visible == true or false,
                externalDimmed = pop and pop._externalDimTrans ~= nil or false,
                popoverDepth = pop and #pop._stack or 0,
                closingDepth = pop and #pop._closing or 0,
                menuVisible = pop and pop._menu and pop._menu.Visible == true or false,
                modalVisible = pop and pop._activeModal ~= nil or false,
            },
        }
        table.insert(self._records, recordValue)
        if #self._records > MAX_RECORDS then
            table.remove(self._records, 1)
        end

        if self._debugLogging then
            runtime.log(string.format(
                "[SubUI InputTrace] %s label=%s len=%d focused=%s z=%s interactable=%s",
                eventName,
                recordValue.label,
                recordValue.textLength or 0,
                tostring(recordValue.focused),
                tostring(recordValue.box and recordValue.box.zIndex or "nil"),
                tostring(recordValue.box and recordValue.box.interactable or "nil")
            ), window._gui)
        end
    end

    function self:attach(box: TextBox, label: string?, _sensitive: boolean?)
        if not box or self._attached[box] then return end
        self._attached[box] = true
        local function connect(signal: any, eventName: string, inputArg: boolean?)
            if not signal or typeof(signal.Connect) ~= "function" then return end
            local conn = signal:Connect(function(value: any)
                record(eventName, box, label, if inputArg then value else nil)
            end)
            table.insert(self._connections, conn)
        end
        connect(box.Focused, "Focused")
        connect(box.FocusLost, "FocusLost")
        connect(box.InputBegan, "InputBegan", true)
        connect(box:GetPropertyChangedSignal("Text"), "TextChanged")
        connect(box:GetPropertyChangedSignal("CursorPosition"), "CursorChanged")
    end

    function self:scan()
        local root = window._gui or window._mainFrame
        if not root then return end
        local descendants = root:GetDescendants()
        for _, descendant in ipairs(descendants) do
            if descendant:IsA("TextBox") then
                self:attach(descendant, descendant.Name, false)
            end
        end
    end

    function self:recordWindowInput(input: InputObject)
        record("Window.InputBegan", nil, "window", input)
    end

    function self:clear()
        table.clear(self._records)
    end

    function self:snapshot(): { any }
        local copy = {}
        for _, item in ipairs(self._records) do
            table.insert(copy, item)
        end
        return copy
    end

    function self:SetEnabled(enabled: boolean)
        self._debugLogging = enabled == true
    end

    function self:Destroy()
        for _, conn in ipairs(self._connections) do
            pcall(function() conn:Disconnect() end)
        end
        table.clear(self._connections)
        table.clear(self._records)
        self._attached = setmetatable({}, { __mode = "k" }) :: any
    end

    if runtime.UserInputService then
        table.insert(self._connections, runtime.UserInputService.InputBegan:Connect(function(input)
            self:recordWindowInput(input)
        end))
    end
    return self
end

return inputDiagnostics
