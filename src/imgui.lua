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
    local value, selected = rom.ImGui.Checkbox("Global Toggle", ConfigRead.enabled)
    if selected then
        ConfigRead.enabled = value
        config.enabled = value
        if not value then
            game.ApplyAllTraitWeapons(game.CurrentRun.Hero)
        else
            mod.SwapWeaponMesh()
        end
    end

    if weapon_fusion then
        value, selected = rom.ImGui.Checkbox("Weapon Fusion integration", ConfigRead.weapon_fusion_compat)
        if selected then
            ConfigRead.weapon_fusion_compat = value
            config.weapon_fusion_compat = value
            mod.SwapWeaponMesh()
        end
    end

    for _, weaponName in pairs(weaponDisplayOrder) do
        rom.ImGui.Separator()
        local enabled = ConfigRead[weaponName].Enabled
        local swapMap = ConfigRead[weaponName].ReplacementGrannyModels
        -- rom.ImGui.Text(game.GetDisplayName(weaponName))

        value, selected = rom.ImGui.Checkbox(game.GetDisplayName({Text = weaponName}), enabled)
        if selected then
            ConfigRead[weaponName].Enabled = value
            config[weaponName].Enabled = value
            if not value then
                game.ApplyAllTraitWeapons(game.CurrentRun.Hero)
            else
                mod.SwapWeaponMesh()
            end
        end

        for orig, _ in pairs(swapMap) do
            if mod.WeaponModelDisplayNameMap[orig] then
                rom.ImGui.Text(mod.WeaponModelDisplayNameMap[orig] .. ": "); rom.ImGui.SameLine()
            end
            if rom.ImGui.BeginCombo("###".. orig, mod.AspectModelDisplayNameMap[swapMap[orig]]) then
                for _, model in ipairs(mod.ModelData[weaponName].ModelSets[orig]) do
                    if rom.ImGui.Selectable(mod.AspectModelDisplayNameMap[model], model == swapMap[orig]) then
                        swapMap[orig] = model
                        config[weaponName].ReplacementGrannyModels[orig] = model
                        mod.SwapWeaponMesh()
                        rom.ImGui.SetItemDefaultFocus()
                    end
                end
                rom.ImGui.EndCombo()
            end
        end
    end
end