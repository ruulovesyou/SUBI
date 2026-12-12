--!strict
-- src/components/autocomplete.lua
-- Autocomplete Input with debounced local suggestions and generation-based stale cancellation

local utility = script.Parent.Parent.utility
local instance = require(utility.instance)
local componentRow = require(utility.componentRow)

local autocomplete = {}
autocomplete.__index = autocomplete

function autocomplete.new(parentGroup: any, props: { [string]: any }?)
    local p = props or {}
    local win = parentGroup._window
    local tb = win._themeBinder
    local reg = win._registry
    local flag = p.Flag or p.flag or ("auto_" .. tostring(math.random(1000, 9999)))
    local title = tostring(p.Title or p.title or "Autocomplete")
    local suggestionsProp = p.Suggestions or p.suggestions or {}
    local maxResults = if typeof(p.MaxResults) == "number" then math.max(1, math.floor(p.MaxResults)) else 8
    local cb = p.Callback or p.callback

    reg:register({ flag = flag, type = "string", default = tostring(p.Default or p.default or ""), persist = p.Persist ~= false and p.persist ~= false })

    local rowMeta = componentRow.create(win, parentGroup._container, p, { flag = flag, title = title })
    local box = instance.create("TextBox", {
        Name = "AutocompleteBox",
        Size = UDim2.new(1, 0, 0, 28),
        Text = tostring(reg:get(flag) or ""),
        PlaceholderText = tostring(p.Placeholder or "Type to search..."),
        TextSize = 12,
        ZIndex = 2,
        ClearTextOnFocus = false,
        BorderSizePixel = 0,
        Parent = rowMeta.controlSlot,
    }) :: TextBox
    instance.corner(box, 6)
    tb:bind(box, "BackgroundColor3", "input")
    tb:bind(box, "TextColor3", "text")

    local suggestionsList = instance.create("Frame", {
        Name = "SuggestionsList",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = tb:get("pop"),
        BorderSizePixel = 0,
        ZIndex = 3,
        Visible = false,
        Parent = rowMeta.bottomRow,
    }) :: Frame
    instance.corner(suggestionsList, 6)
    instance.padding(suggestionsList, 4, 4, 4, 4)
    instance.list(suggestionsList, { Padding = UDim.new(0, 2) })
    tb:bind(suggestionsList, "BackgroundColor3", "pop")

    local gen = 0
    local function querySuggestions(q: string): { string }
        gen += 1
        local myGen = gen
        local raw = if typeof(suggestionsProp) == "function" then suggestionsProp(q) else suggestionsProp
        if myGen ~= gen or typeof(raw) ~= "table" then
            return {}
        end
        local out = {}
        local ql = string.lower(q)
        for _, item in ipairs(raw) do
            local s = tostring(item)
            if ql == "" or string.find(string.lower(s), ql, 1, true) then
                table.insert(out, s)
                if #out >= maxResults then break end
            end
        end
        return out
    end

    local function hideSuggestions()
        suggestionsList.Visible = false
        if rowMeta.controlSlot.Parent ~= rowMeta.bottomRow then
            rowMeta.bottomRow.Visible = false
        end
        for _, child in ipairs(suggestionsList:GetChildren()) do
            if child:IsA("GuiObject") then child:Destroy() end
        end
    end

    local function renderSuggestions()
        for _, child in ipairs(suggestionsList:GetChildren()) do
            if child:IsA("GuiObject") then child:Destroy() end
        end

        local query = box.Text
        if query == "" then
            hideSuggestions()
            return
        end

        local matches = querySuggestions(query)
        if #matches == 0 then
            hideSuggestions()
            return
        end

        for index, suggestion in ipairs(matches) do
            local option = instance.create("TextButton", {
                Name = "Suggestion_" .. tostring(index),
                Text = suggestion,
                Font = Enum.Font.Gotham,
                TextSize = 11,
                TextColor3 = tb:get("text"),
                TextXAlignment = Enum.TextXAlignment.Left,
                AutoButtonColor = false,
                BackgroundColor3 = tb:get("hover"),
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 26),
                LayoutOrder = index,
                ZIndex = 4,
                Parent = suggestionsList,
            }) :: TextButton
            instance.corner(option, 4)
            instance.padding(option, 0, 8, 0, 8)
            tb:bind(option, "TextColor3", "text")
            tb:bind(option, "BackgroundColor3", "hover")
            option.MouseEnter:Connect(function()
                option.BackgroundTransparency = 0
            end)
            option.MouseLeave:Connect(function()
                option.BackgroundTransparency = 1
            end)
            option.MouseButton1Click:Connect(function()
                reg:set(flag, suggestion)
                box.Text = suggestion
                hideSuggestions()
                box:ReleaseFocus()
            end)
        end

        suggestionsList.Visible = true
        if rowMeta.controlSlot.Parent ~= rowMeta.bottomRow then
            rowMeta.bottomRow.Visible = true
        end
    end

    box:GetPropertyChangedSignal("Text"):Connect(renderSuggestions)
    box.Focused:Connect(renderSuggestions)

    box.FocusLost:Connect(function()
        reg:set(flag, box.Text)
    end)

    instance.own(rowMeta.row, reg:on(flag, function(val, old, meta)
        box.Text = tostring(val or "")
        if cb and not (meta and meta.silentCallback) then
            pcall(cb, val, old)
        end
    end))

    local self = setmetatable({
        _flag = flag,
        _row = rowMeta.row,
        _window = win,
        _query = querySuggestions,
    }, autocomplete)
    function self:Set(v: any) reg:set(flag, tostring(v or "")) end
    function self:Get(): string return tostring(reg:get(flag) or "") end
    function self:GetSuggestions(q: string): { string } return querySuggestions(q) end
    function self:SetVisible(vis: boolean) rowMeta.row.Visible = vis == true end
    function self:Destroy() pcall(function() rowMeta.row:Destroy() end) end
    parentGroup:_registerElement(self, flag, title, "Autocomplete", p)
    return self
end

return autocomplete
