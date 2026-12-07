mod.ModelData = {}

mod.AspectModelDisplayNameMap = {}

mod.WeaponModelDisplayNameMap = {}

mod.PrefixSuffixMap = {
    WeaponTorchR = "Right",
    WeaponTorchL = "Left",
    WeaponSuitR = "Right",
    WeaponSuitL = "Left",
    WeaponSuitB = "Base",
    WeaponDaggerA = "Sickle",
    WeaponDaggerB = "Dagger",
}

local function getDisplaySuffix(modelName)
    for prefix, suffix in pairs(mod.PrefixSuffixMap) do
        if string.find(modelName, prefix) then
            return " - " .. suffix
        end
    end
    return ""
end

function BuildModelDataTable()
    for traitName, traitData in pairs(game.TraitSetData.Aspects) do
        local weaponName = traitData.RequiredWeapon
        mod.ModelData[weaponName] = mod.ModelData[weaponName] or {}
        mod.ModelData[weaponName][traitName] = game.DeepCopyTable(traitData.ReplacementGrannyModels)
        mod.ModelData[weaponName].ModelSets = mod.ModelData[weaponName].ModelSets or {}
        for orig, new in pairs(traitData.ReplacementGrannyModels) do
            local suffix = getDisplaySuffix(new)
            local displayName = game.GetDisplayName({ Text = traitName })
            mod.ModelData[weaponName].ModelSets[orig] = mod.ModelData[weaponName].ModelSets[orig] or {}
            table.insert(mod.ModelData[weaponName].ModelSets[orig], new)
            mod.AspectModelDisplayNameMap[new] = displayName
            if orig == new then -- base aspects
                mod.WeaponModelDisplayNameMap[new] = game.GetDisplayName({ Text = weaponName }) .. suffix
            end
        end
    end
end

if game.CurrentRun and game.CurrentRun.Hero then
    BuildModelDataTable()
end

function mod.SwapWeaponMesh()
    if ConfigRead.enabled then
        for _, modelSwapData in pairs(config) do
            if type(modelSwapData) == "table" then
                for key, value in pairs(modelSwapData) do
                    Original_SetThingProperty({
                        Property = "GrannyAlternateModelAttachment",
                        Value = value,
                        OriginalAttachmentModel = key,
                        DestinationId = game.CurrentRun.Hero.ObjectId,
                    })
                end
            end
        end
    end
end