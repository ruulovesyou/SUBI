--!strict
-- Pure input-state helpers shared by TextBox components and functional tests.

local inputModel = {}

local MASK = "\u{2022}"

local function splitText(value: string): { string }
    local chars = {}
    local ok = pcall(function()
        for _, codepoint in utf8.codes(value) do
            table.insert(chars, utf8.char(codepoint))
        end
    end)
    if not ok then
        table.clear(chars)
        for index = 1, #value do
            table.insert(chars, value:sub(index, index))
        end
    end
    return chars
end

local function appendRange(target: { string }, source: { string }, first: number, last: number)
    for index = first, last do
        local value = source[index]
        if value ~= nil then
            table.insert(target, value)
        end
    end
end

function inputModel.maskPassword(value: string): string
    return string.rep(MASK, #splitText(value))
end

-- Reconcile a masked TextBox edit without exposing or corrupting the raw value.
-- The displayed buffer is one mask character per raw codepoint. Native edits
-- therefore map cleanly through the common prefix/suffix around the edit.
function inputModel.reconcileMaskedEdit(
    rawValue: string,
    previousDisplayed: string,
    nextDisplayed: string,
    previousCursorPosition: number?,
    previousSelectionStart: number?,
    cursorPosition: number?,
    selectionStart: number?
): string
    local rawChars = splitText(rawValue)
    local previousChars = splitText(previousDisplayed)
    local nextChars = splitText(nextDisplayed)

    if #previousChars ~= #rawChars then
        return rawValue
    end

    local oldCursor = math.clamp(previousCursorPosition or (#previousChars + 1), 1, #previousChars + 1)
    local oldSelection = math.clamp(previousSelectionStart or oldCursor, 1, #previousChars + 1)
    local selectionFirst = math.min(oldCursor, oldSelection)
    local selectionLast = math.max(oldCursor, oldSelection)
    local removedStart = selectionFirst
    local removedCount = selectionLast - selectionFirst

    if removedCount == 0 then
        local currentCursor = math.clamp(cursorPosition or oldCursor, 1, #nextChars + 1)
        local lengthDelta = #previousChars - #nextChars
        removedCount = math.max(0, lengthDelta)
        if removedCount > 0 then
            -- A moved caret means Backspace removed the codepoints immediately
            -- before it; an unchanged caret means Delete removed them after it.
            removedStart = if currentCursor < oldCursor then currentCursor else oldCursor
        else
            removedStart = oldCursor
        end
    end

    local insertedCount = math.max(0, #nextChars - (#previousChars - removedCount))
    local nextEditFirst = math.clamp(removedStart, 1, #nextChars + 1)
    local nextEditLast = nextEditFirst + insertedCount - 1
    local inserted = {}
    if nextEditFirst <= nextEditLast then
        for index = nextEditFirst, nextEditLast do
            local char = nextChars[index]
            if char ~= MASK then
                table.insert(inserted, char)
            end
        end
    end

    local result = {}
    appendRange(result, rawChars, 1, removedStart - 1)
    for _, char in ipairs(inserted) do
        table.insert(result, char)
    end
    appendRange(result, rawChars, removedStart + removedCount, #rawChars)
    return table.concat(result)
end

function inputModel.filterSuggestions(source: any, query: string, maxResults: number?): { string }
    local out = {}
    if typeof(source) ~= "table" then
        return out
    end

    local normalized = string.lower(query or "")
    local limit = math.max(1, math.floor(maxResults or 8))
    for _, item in ipairs(source) do
        local value = tostring(item)
        if normalized == "" or string.find(string.lower(value), normalized, 1, true) then
            table.insert(out, value)
            if #out >= limit then
                break
            end
        end
    end
    return out
end

return inputModel
