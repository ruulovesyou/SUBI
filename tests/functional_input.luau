local inputModel = require("../src/utility/inputModel")

local function expect(label, actual, expected)
    assert(actual == expected, label .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual))
end

expect("ASCII password mask", inputModel.maskPassword("secret"), "••••••")
expect("UTF-8 password mask", inputModel.maskPassword("päss"), "••••")

local nextValue = inputModel.reconcileMaskedEdit("secret", "••••••", "••X••••", 3, 3, 4, 4)
expect("password middle insertion", nextValue, "seXcret")

nextValue = inputModel.reconcileMaskedEdit("secret", "••••••", "•••••", 4, 4, 3, 3)
expect("password middle deletion", nextValue, "seret")

nextValue = inputModel.reconcileMaskedEdit("päss", "••••", "•X••", 2, 3, 3, 3)
expect("password UTF-8 replacement", nextValue, "pXss")

local suggestions = inputModel.filterSuggestions({ "alpha", "Alpine", "beta", "alphabet" }, "AL", 3)
expect("autocomplete ordering", table.concat(suggestions, ","), "alpha,Alpine,alphabet")

print("functional input model checks passed")
