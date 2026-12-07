rom.gui.add_imgui(function()
    local windowFlags = rom.ImGuiWindowFlags and rom.ImGuiWindowFlags.AlwaysAutoResize or 0
    if rom.ImGui.Begin("Weapon Model Override Menu", windowFlags) then
        DrawMenu()
        rom.ImGui.End()
    end
end)

rom.gui.add_to_menu_bar(function()
    if rom.ImGui.BeginMenu("Weapon Model Override Menu") then
        DrawMenu()
        rom.ImGui.EndMenu()
    end
end)

ConfigRead = game.DeepCopyTable(config)

local weaponDisplayOrder = {
    "WeaponStaffSwing",
    "WeaponDagger",
    "WeaponTorch",
    "WeaponAxe",
    "WeaponLob",
    "WeaponSuit",
}

function DrawMenu()
    local value, selected = rom.ImGui.Checkbox("Enabled", ConfigRead.enabled)
    if selected then
        ConfigRead.enabled = value
        config.enabled = value
        if not value then
            game.ApplyAllTraitWeapons(game.CurrentRun.Hero)
        else
            mod.SwapWeaponMesh()
        end
    end
    for _, weaponName in pairs(weaponDisplayOrder) do
        local swapMap = ConfigRead[weaponName]
        -- rom.ImGui.Text(game.GetDisplayName(weaponName))
        for orig, value in pairs(swapMap) do
            rom.ImGui.Text(mod.WeaponModelDisplayNameMap[orig] .. ": "); rom.ImGui.SameLine()
            if rom.ImGui.BeginCombo("###"..mod.WeaponModelDisplayNameMap[orig], mod.AspectModelDisplayNameMap[swapMap[orig]]) then
                for _, model in ipairs(mod.ModelData[weaponName].ModelSets[orig]) do
                    if rom.ImGui.Selectable(mod.AspectModelDisplayNameMap[model], model == swapMap[orig]) then
                        swapMap[orig] = model
                        config[weaponName][orig] = model
                        mod.SwapWeaponMesh()
                        rom.ImGui.SetItemDefaultFocus()
                    end
                end
                rom.ImGui.EndCombo()
            end
        end
        rom.ImGui.Separator()
    end
end