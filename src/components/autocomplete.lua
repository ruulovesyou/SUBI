--!strict
-- src/components/autocomplete.lua
-- Autocomplete Input with debounced local suggestions and generation-based stale cancellation

local utility = script.Parent.Parent.utility
local instance = require(utility.instance)
local runtime = require(utility.runtime)
local componentRow = require(utility.componentRow)
local inputModel = require(utility.inputModel)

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
        return inputModel.filterSuggestions(raw, q, maxResults)
    end

    local optionPool: { TextButton } = {}
    local optionSelections: { [TextButton]: string } = {}
    local lastRenderKey = ""
    local suppressRender = false
    local selectionPending = false

    local function hideSuggestions()
        suggestionsList.Visible = false
        lastRenderKey = ""
        if rowMeta.controlSlot.Parent ~= rowMeta.bottomRow then
            rowMeta.bottomRow.Visible = false
        end
    end

    local function renderSuggestions()
        if suppressRender then return end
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

        local renderKey = query .. "\0" .. table.concat(matches, "\0")
        if renderKey == lastRenderKey and suggestionsList.Visible then
            return
        end
        lastRenderKey = renderKey

        for index, suggestion in ipairs(matches) do
            local option = optionPool[index]
            if not option then
                option = instance.create("TextButton", {
                    Name = "Suggestion_" .. tostring(index),
                    Text = "",
                    Font = Enum.Font.Gotham,
                    TextSize = 11,
                    TextColor3 = tb:get("text"),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    AutoButtonColor = false,
                    BackgroundColor3 = tb:get("hover"),
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 26),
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
                option.MouseButton1Down:Connect(function()
                    local selected = optionSelections[option]
                    if not selected then return end
                    selectionPending = true
                    suppressRender = true
                    reg:set(flag, selected)
                    box.Text = selected
                    suppressRender = false
                    hideSuggestions()
                    box:ReleaseFocus()
                    task.defer(function() selectionPending = false end)
                end)
                optionPool[index] = option
            end
            option.Text = suggestion
            optionSelections[option] = suggestion
            option.LayoutOrder = index
            option.Visible = true
        end
        for index = #matches + 1, #optionPool do
            optionPool[index].Visible = false
        end

        if rowMeta.controlSlot.Parent ~= rowMeta.bottomRow then
            rowMeta.bottomRow.Visible = true
        end
        suggestionsList.Visible = true
    end

    local function hideUnusedOptions()
        for _, child in ipairs(suggestionsList:GetChildren()) do
            if child:IsA("GuiButton") then child.Visible = false end
        end
    end

    box:GetPropertyChangedSignal("Text"):Connect(renderSuggestions)
    box.Focused:Connect(renderSuggestions)

    box.FocusLost:Connect(function()
        reg:set(flag, box.Text)
        task.defer(function()
            if not selectionPending then
                hideSuggestions()
                hideUnusedOptions()
            end
        end)
    end)

    if runtime.UserInputService then
        instance.own(rowMeta.row, runtime.UserInputService.InputBegan:Connect(function(input)
            if input.KeyCode == Enum.KeyCode.Escape and box:IsFocused() then
                hideSuggestions()
                box:ReleaseFocus()
            end
        end))
    end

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
    return self
end

return autocomplete
