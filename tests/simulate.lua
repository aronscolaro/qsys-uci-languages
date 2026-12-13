-- Run with Lua 5.3 from qsys-uci-languages.
local file = "UCI Languages.qplug"
local function eq(actual, expected)
    assert(actual == expected, ("expected %s, got %s"):format(tostring(expected), tostring(actual)))
end
local function includes(value, part) assert(value:find(part, 1, true), value .. " / " .. part) end
local function loadScript(path, env)
    setmetatable(env, { __index = _G })
    assert(loadfile(path, "t", env))()
end
local design = {}
loadScript(file, design)
local function props(count, mode)
    return { ["Botões"] = { Value = count }, ["Tipo dos botões"] = { Value = mode or "Trigger" } }
end
local function host(count, mode, saved)
    local p = props(count, mode)
    local c, data, timers, actionWrites, failOnce = {}, {}, {}, {}, {}
    for _, def in ipairs(design.GetControls(p)) do
        local key = def.Name
        local v = { String = (saved or {})[key] or def.DefaultValue or "", Boolean = false, Value = 0 }
        data[key] = v
        c[key] = setmetatable({}, {
            __index = v,
            __newindex = function(_, aspect, value)
                if failOnce[key] and aspect == "String" then
                    failOnce[key] = nil
                    error("simulated storage error")
                end
                if key:match("^B%d%d%d$") and aspect ~= "Legend" then
                    actionWrites[#actionWrites + 1] = key .. "." .. aspect
                end
                v[aspect] = value
            end
        })
    end
    local h = { c = c, data = data, actionWrites = actionWrites, p = p, failOnce = failOnce }
    local timer = { CallAfter = function(fn, delay)
        assert(delay > 0)
        timers[#timers + 1] = fn
    end }
    function h.drain()
        local i = 1
        while timers[i] do
            assert(i <= 2000, "timer loop")
            timers[i]()
            i = i + 1
        end
        timers = {}
    end
    function h.event(name, value)
        if value ~= nil then data[name].String = value end
        assert(c[name].EventHandler, name) (c[name])
    end
    function h.saved()
        local out = { Language = c.Language.String }
        for key, control in pairs(c) do if key:match("^Catalog") then out[key] = control.String end end
        return out
    end
    loadScript(file, { Controls = c, Properties = p, Timer = timer })
    return h
end
for _, n in ipairs({ 1, 32, 64, 65, 256, 512 }) do
    for _, mode in ipairs({ "Trigger", "Toggle", "Momentary" }) do
        local p = props(n, mode)
        local defs, visible = {}, {}
        for _, d in ipairs(design.GetControls(p)) do
            assert(not defs[d.Name], "duplicate " .. d.Name)
            defs[d.Name] = d
        end
        local pages = design.GetPages(p)
        eq(#pages, 2 + math.ceil(n / 64))
        for number = 1, #pages do
            p.page_index = { Value = number }
            local layout, graphics = design.GetControlLayout(p)
            local widgets = {}
            local width, height = table.unpack(graphics[1].Size)
            local creditTop, credits, layers = nil, 0, {}
            local function bounds(v)
                local x, y = table.unpack(v.Position)
                local w, h = table.unpack(v.Size)
                assert(x >= 0 and x + w <= width and y >= 0 and y + h <= height and w > 0 and h > 0)
                return x, y, x + w, y + h
            end
            for _, g in ipairs(graphics) do
                bounds(g)
                if g.ZOrder and g.ZOrder ~= 0 then
                    assert(not layers[g.ZOrder], "duplicate graphic order")
                    layers[g.ZOrder] = true
                end
                if g.Type == "Label" and g.Text == "Developed by Aron Scolaro - aronscolaro.com  |  GPLv3" then
                    credits = credits + 1
                    creditTop = g.Position[2]
                end
            end
            eq(credits, 1)
            for key, v in pairs(layout) do
                assert(defs[key], "undefined " .. key)
                if v.Style ~= "None" then
                    local x, y, r, b = bounds(v)
                    assert(b <= creditTop, key .. " overlaps the author credit")
                    for _, other in ipairs(widgets) do
                        assert(r <= other[1] or x >= other[3] or b <= other[2] or y >= other[4], key .. " overlaps " .. other[5])
                    end
                    widgets[#widgets + 1], visible[key] = { x, y, r, b, key }, true
                end
                if key:match("^B%d%d%d$") then
                    eq(v.Legend, nil)
                    eq(v.ButtonStyle, mode)
                    eq(v.UnlinkOffColor, true)
                    if n <= 32 then assert(v.Size[1] >= 200, "allow space for translated labels") end
                    eq(defs[key].ButtonType, mode)
                    eq(defs[key].PinStyle, mode == "Trigger" and "Output" or "Both")
                end
            end
        end
        for key in pairs(defs) do
            if not key:match("^Catalog") and not key:match("^Caption") then assert(visible[key], "missing widget " .. key) end
        end
    end
end

local h = host(512, "Toggle")
local c, event = h.c, h.event
h.drain()
eq(c.B001.Legend, "Compartilhar tela")
eq(c.B512.Legend, "B512")
eq(c.Selected.String, "Botão B001")
includes(c.Summary.String, "511 livres")
includes(c.Summary.String, "1 completo   ·")
eq(c.Range.String, "1 resultado")
event("Export")
eq(c.ExportStatus.String, "1 registro pronto para copiar.")
eq(c.Filter.String, "Em uso")
eq(#c.Results.Choices, 1)
event("Language", "English")
event("Language", "Español")
event("Language", "Português")
h.drain()
eq(c.B001.Legend, "Compartilhar tela")
event("Language", "XX")
eq(c.Language.String, "Português")
event("Search", "REUNIÃO")
eq(#c.Results.Choices, 1)
event("Search", "reuniao")
eq(#c.Results.Choices, 1)
event("Filter", "Todos")
event("Search", "B512")
eq(c.Selected.String, "Botão B512")
event("EditGroup", "  Palco  ")
event("EditPT", "Câmera do palco")
event("EditEN", "Stage camera")
event("Search", "camera do PALCO")
eq(#c.Results.Choices, 1)
event("GroupFilter", "Grupo · Palco")
event("Filter", "Pendentes")
eq(#c.Results.Choices, 1)
event("Language", "Español")
h.drain()
eq(c.B512.Legend, "Câmera do palco")
includes(c.Preview.String, "ES → PT")
event("EditES", "Cámara del escenario")
eq(#c.Results.Choices, 0)
eq(c.Selected.String, "Botão B512")
includes(c.Preview.String, "Cámara del escenario")
eq(c.Caption512.String, "Cámara del escenario")
event("Search", "nenhum resultado")
eq(c.Selected.String, "Nenhum botão")
eq(c.EditPT.IsDisabled, true)
event("Free")
eq(c.Selected.String, "Botão B002")
event("Filter", "Completos")
eq(#c.Results.Choices, 2)
event("Export")
includes(c.SheetOutput.String, "B512\tPalco")
assert(not c.SheetOutput.String:find("B002", 1, true))

local header = "ID\tGrupo\tPT\tEN\tES"
local function importTable(value)
    event("SheetInput", value)
    event("Check")
    eq(c.Apply.IsDisabled, false)
    event("Apply")
    eq(c.Apply.IsDisabled, true)
end
-- Designer can strip tabs on paste. Test both CSV dialects and reject ambiguous spaces.
do
    local sheet = host(32, "Trigger")
    sheet.drain()
    sheet.event("SheetInput", "ID Grupo PT EN ES\nB002 Sala Menu Menu Menú")
    sheet.event("Check")
    eq(sheet.c.Apply.IsDisabled, true)
    sheet.event("SheetInput", '\239\187\191ID;Grupo;PT;EN;ES\r\nB002;Reunião;"Câmera; perto";Camera;Cámara')
    sheet.event("Check")
    eq(sheet.c.Apply.IsDisabled, false)
    sheet.event("Apply")
    eq(sheet.c.B002.Legend, "Câmera; perto")
    sheet.event("SheetInput", '"ID","Grupo","PT","EN","ES"\nB003,Sala,"Ligar, agora",Start,Encender')
    sheet.event("Check")
    eq(sheet.c.Apply.IsDisabled, false)
    sheet.event("Apply")
    eq(sheet.c.B003.Legend, "Ligar, agora")
    sheet.event("SheetInput", "ID;Grupo;PT;EN;ES\nB003;Sala;Editar;Edit;Editar\nB003;Sala;B;B;B")
    sheet.event("Check")
    eq(sheet.c.Apply.IsDisabled, true)
    eq(sheet.c.B003.Legend, "Ligar, agora")
end
-- Externally captured native feedback must survive edits and language changes.
h.data.B001.Boolean = true
local previous = c.Catalog01.String
for _, invalid in ipairs({
    header .. "\nB001\tx\twould replace\tEnglish\tSpanish\nB513\tx\ta\tb\tc",
    header .. "\nB001\tx\ta\tb\tc\nB001\tx\td\te\tf",
    header .. "\nB001\tx\tmissing\tfield",
    header .. '\nB001\tx\t"unclosed\tb\tc',
    header .. '\nB001\tx\t"closed"bad\tb\tc',
    "Wrong header\nB001\tx\ta\tb\tc"
}) do
    event("SheetInput", invalid)
    event("Check")
    eq(c.Apply.IsDisabled, true)
    eq(c.Catalog01.String, previous)
end
local complex = '\239\187\191' .. header .. '\r\nB010\tVídeo\t"Texto\tcom aba"\t"Say ""yes"""\t"Línea 1\nLínea 2"\r\nB009\t\t\tEnglish only\t'
importTable(complex)
eq(c.B010.Legend, "Línea 1\nLínea 2")
eq(c.B009.Legend, "English only")
event("Search", "B010")
event("Filter", "Todos")
event("Export")
includes(c.SheetOutput.String, '"Texto\tcom aba"')
includes(c.SheetOutput.String, '"Say ""yes"""')
includes(c.SheetOutput.String, '"Línea 1\nLínea 2"')
event("SheetInput", c.SheetOutput.String)
event("Check")
eq(c.Apply.IsDisabled, true)
includes(c.SheetStatus.String, "0 botões mudam")
event("Search", "B001")
event("SheetInput", header .. "\nB001\tOutra sala\tMudaria\tWould change\tCambiaría")
event("Check")
eq(c.Apply.IsDisabled, false)
event("EditPT", "Edição posterior")
eq(c.Apply.IsDisabled, true)
event("Apply")
eq(c.EditPT.String, "Edição posterior")

local big = { header }
for i = 512, 1, -1 do
    big[#big + 1] = string.format("B%03d\tSala %02d\tAção %d\tAction %d\tAcción %d", i, math.ceil(i / 16), i, i, i)
end
local bank1, bank2, caption1 = c.Catalog01.String, c.Catalog02.String, c.Caption001.String
event("SheetInput", table.concat(big, "\r\n"))
event("Check")
h.failOnce.Catalog02 = true
event("Apply")
eq(c.Catalog01.String, bank1)
eq(c.Catalog02.String, bank2)
eq(c.Caption001.String, caption1)
includes(c.SheetStatus.String, "restaurados")
importTable(table.concat(big, "\r\n"))
eq(c.B001.Boolean, true)
eq(#h.actionWrites, 0)
includes(c.Summary.String, "512 completos")
event("Language", "English")
event("Language", "Português")
event("Language", "Español")
h.drain()
for i = 1, 512 do
    eq(c[string.format("B%03d", i)].Legend, "Acción " .. i)
    eq(c[string.format("Caption%03d", i)].String, "Acción " .. i)
end
eq(c.B001.Boolean, true)
eq(#h.actionWrites, 0)
event("Search", "acao")
includes(c.Range.String, "1–12 de 512")
event("Next")
includes(c.Range.String, "13–24")
event("Previous")
includes(c.Range.String, "1–12")
event("GroupFilter", "Grupo · Sala 32")
includes(c.Range.String, "de 16")
eq(c.Free.IsDisabled, true)
event("Filter", "Pendentes")
eq(#c.Results.Choices, 0)
-- Shrink inside a bank, edit a still-visible record, then restore the full capacity.
local small = host(3, "Toggle", h.saved())
small.drain()
eq(small.c.Language.String, "Español")
small.event("Search", "B002")
small.event("EditEN", "Changed while small")
local restored = host(512, "Toggle", small.saved())
restored.drain()
restored.event("Language", "English")
restored.drain()
eq(restored.c.B001.Legend, "Action 1")
eq(restored.c.B002.Legend, "Changed while small")
eq(restored.c.B016.Legend, "Action 16")
eq(restored.c.B512.Legend, "Action 512")
-- Localized content from the optional UCI Toolbox bridge never replaces an action handler.
local taps = 0
local original = function() taps = taps + 1 end
local buttons = { B001 = { Boolean = true, EventHandler = original }, B512 = { EventHandler = original } }
local named = { Caption001 = { String = "Um" }, Caption512 = { String = "Quinientos doce" } }
loadScript("vincular-botoes.lua", { Controls = buttons, Component = {
    New = function(name) eq(name, "IdiomasSala") return named end,
    GetControls = function() return { { Name = "Caption001" }, { Name = "Caption088" }, { Name = "Caption512" }, { Name = "B001" } } end
} })
eq(buttons.B001.Legend, "Um")
eq(buttons.B512.Legend, "Quinientos doce")
named.Caption001.String = "One"
named.Caption001.EventHandler()
eq(buttons.B001.Legend, "One")
eq(buttons.B001.Boolean, true)
eq(buttons.B001.EventHandler, original)
eq(taps, 0)
buttons.B001.EventHandler()
eq(taps, 1)
local damaged = host(32, "Trigger", { Catalog01 = 'B001\t"broken' })
local raw = damaged.c.Catalog01.String
eq(damaged.c.EditPT.IsDisabled, true)
damaged.event("SheetInput", header .. "\nB001\tx\ta\tb\tc")
damaged.event("Check")
eq(damaged.c.Apply.IsDisabled, true)
eq(damaged.c.Catalog01.String, raw)
loadScript("vincular-botoes.lua", { Controls = {}, Component = { New = function() error("missing") end } })
print("PASS: layout and pins, search and pagination, 3 languages, fallbacks, 512 IDs, bulk edits, persistence, action isolation, UCI adapter.")
return { host = host, design = design }
