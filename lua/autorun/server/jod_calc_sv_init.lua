local ANTI_RCE_KEY_WORDS_TO_ESTABLISH_SECURE_CALC_SHORT_FOR_CALCULATOR_BTW = {
    "and",
    "or",
    "do",
    "end",
    "then",
    "if",
    "while",
    "else",
    "break",
    "continue",
    "goto",
    "local",
    "function",
    "::",
    "=",
    "true",
    "false",
    ";",
    ",",
    "!",
    "not",
}

local CALC_ENV = {}
for k, v in pairs( math ) do
    CALC_ENV[string.lower(k)] = v
end

local TRIG_FUNCS = {
    "sin",
    "cos",
    "tan",
    "asin",
    "acos",
    "atan",
    "atan2",
}

local DEGREE_CONVERSION = math.pi / 180

hook.Add("PlayerSay", "JOD_Calc_Command", function(ply, text)

    if ply:GetInfoNum("jod_calc_enable", 1) == 0 then return end

    local text = string.Trim(string.Replace(string.lower(text), " ", ""))

    for _, v in ipairs(ANTI_RCE_KEY_WORDS_TO_ESTABLISH_SECURE_CALC_SHORT_FOR_CALCULATOR_BTW) do
        if string.find(text, v, 1, true) then
            return
        end
    end

    if ply:GetInfoNum("jod_calc_degree_mode", 0) == 1 then
        for _, v in pairs(TRIG_FUNCS) do
            text = string.Replace(text, v .. "(", v .. "(" .. DEGREE_CONVERSION .. "*")
        end
    end
    
    local calc = CompileString("return " .. text, "JodCalcRunCalc", false)

    if not isfunction(calc) then return end

    setfenv(calc, CALC_ENV)

    local success, output = pcall(calc)

    if success and output ~= nil then
        if ply:GetInfoNum("jod_calc_show_input", 0) == 1 then
            ply:PrintMessage(HUD_PRINTTALK, "Calculation Input: " .. tostring(text))
        end
        ply:PrintMessage(HUD_PRINTTALK, "Calculation Result: " .. tostring(math.Round(output, 4)))
        return ""
    end

end)
