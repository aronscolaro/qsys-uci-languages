-- SPDX-License-Identifier: GPL-3.0-only
-- Developed by Aron Scolaro
-- Opcional. Acrescente este bloco ao Script da UCI para usar botões existentes da UCI Toolbox.
do
    local codeName = "IdiomasSala"
    local aliases = {
        -- B001 = "BtnCompartilhar",
        -- B042 = "BtnSilenciar",
    }
    local found, plugin, controls = pcall(function()
        return Component.New(codeName), Component.GetControls(codeName)
    end)
    if not found or not plugin or not controls or next(controls) == nil then
        print("UCI Languages: confira o Code Name e o Script Access do componente " .. codeName)
    else
        for _, definition in pairs(controls) do
            local number = definition.Name:match("^Caption(%d%d%d)$")
            if number then
                local id = "B" .. number
                local targetName = aliases[id] or id
                local ok, button = pcall(function() return Controls[targetName] end)
                if ok and button then
                    local caption = plugin[definition.Name]
                    local function syncLegend()
                        button.Legend = caption.String
                    end
                    if pcall(syncLegend) then
                        caption.EventHandler = syncLegend
                    else
                        print("UCI Languages: confira a legenda do botão " .. targetName)
                    end
                elseif aliases[id] then
                    print("UCI Languages: confira o Control Name " .. targetName .. " associado a " .. id)
                end
            end
        end
    end
end
