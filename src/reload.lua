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
            return suffix
        end
    end
end

function BuildModelDataTable()
    for traitName, traitData in pairs(game.TraitSetData.Aspects) do
        if traitData.ReplacementGrannyModels then
            local weaponName = traitData.RequiredWeapon
            mod.ModelData[weaponName] = mod.ModelData[weaponName] or {}
            mod.ModelData[weaponName].ModelSets = mod.ModelData[weaponName].ModelSets or {}
            for orig, new in pairs(traitData.ReplacementGrannyModels) do
                local suffix = getDisplaySuffix(new)
                local displayName = game.GetDisplayName({ Text = traitName })
                mod.ModelData[weaponName].ModelSets[orig] = mod.ModelData[weaponName].ModelSets[orig] or {}
                if not game.Contains(mod.ModelData[weaponName].ModelSets[orig], new) then
                    table.insert(mod.ModelData[weaponName].ModelSets[orig], new)
                end
                mod.AspectModelDisplayNameMap[new] = displayName
                if orig == new then -- base aspects
                    mod.WeaponModelDisplayNameMap[new] = suffix
                end
            end
        end
    end
end

if game.CurrentRun and game.CurrentRun.Hero then
    BuildModelDataTable()
end


local modelExtraData = {
    WeaponTorch = {
        ModelKeyOverrides = {
            WeaponTorchR_Mesh = "WeaponTorchR_Supay_Mesh",
            WeaponTorchL_Mesh = "WeaponTorchL_Supay_Mesh",
        },
        SwapAnimationData = {
            SupayTorchFlameRight = {
                WeaponTorchR_Mesh = "MelTorchFlameRight",
                WeaponTorchR_Eos_Mesh = "EosTorchFlameRight",
                WeaponTorchR_Moros_Mesh = "MorosTorchFlameRight",
                WeaponTorchR_Supay_Mesh = "Reverse"
            },
            SupayTorchFlameLeft = {
                WeaponTorchL_Mesh = "MelTorchFlameLeft",
                WeaponTorchL_Eos_Mesh = "EosTorchFlameLeft",
                WeaponTorchL_Moros_Mesh = "MorosTorchFlameLeft",
                WeaponTorchL_Supay_Mesh = "Reverse"
            },
        }
    }
}

function mod.ApplyAllTraitWeapons(hero)
    for k, traitData in pairs( hero.Traits ) do
		if traitData.ReplacementGrannyModels ~= nil then
			for originalModel, attachmentModel in pairs(traitData.ReplacementGrannyModels) do
				Original_SetThingProperty({ Property = "GrannyAlternateModelAttachment", Value = attachmentModel, OriginalAttachmentModel = originalModel, DestinationId = hero.ObjectId })
			end
		end
	end

    for weaponName, data in pairs(modelExtraData) do
        for _, modelKey in pairs(data.ModelKeyOverrides or {}) do
            Original_SetThingProperty({ Property = "GrannyAlternateModelAttachment", Value = modelKey, OriginalAttachmentModel = modelKey, DestinationId = hero.ObjectId })
        end
        for originalAnim, _ in pairs(data.SwapAnimationData or {}) do
            game.SwapAnimation({Name = originalAnim, Reverse = true})
        end
    end

    for key, value in pairs(game.SessionMapState[_PLUGIN.guid .. "FusionAnimSwaps"] or {}) do
        game.SwapAnimation({Name = key, Reverse = true})
    end
    game.SessionMapState[_PLUGIN.guid .. "FusionAnimSwaps"] = nil
end

function mod.SwapWeaponMesh()
    if ConfigRead.enabled then
        mod.ApplyAllTraitWeapons(game.CurrentRun.Hero)
        for weaponName, modelSwapData in pairs(ConfigRead) do
            if type(modelSwapData) == "table" and modelSwapData.Enabled then
                local replacementGrannyModels = modelSwapData.ReplacementGrannyModels
                if weapon_fusion and ConfigRead.weapon_fusion_compat then
                    replacementGrannyModels = mod.GetWeaponFusionReplacementModels(weaponName) or replacementGrannyModels
                end
                for key, value in pairs(replacementGrannyModels) do
                    Original_SetThingProperty({
                        Property = "GrannyAlternateModelAttachment",
                        Value = value,
                        OriginalAttachmentModel = key,
                        DestinationId = game.CurrentRun.Hero.ObjectId,
                    })
                    local extraAttachemntModel = ArrayGet(modelExtraData, {weaponName, "ModelKeyOverrides", key})
                    if extraAttachemntModel then
                        Original_SetThingProperty({
                            Property = "GrannyAlternateModelAttachment",
                            Value = value,
                            OriginalAttachmentModel = extraAttachemntModel,
                            DestinationId = game.CurrentRun.Hero.ObjectId,
                        })
                    end
                    local swapAnimationData = ArrayGet(modelExtraData, {weaponName, "SwapAnimationData"})
                    for originalAnim, replacementMap in pairs(swapAnimationData or {}) do
                        if replacementMap[value] then
                            game.SwapAnimation({Name = originalAnim, DestinationName = replacementMap[value], Reverse = replacementMap[value] == "Reverse"})
                        end
                    end
                end
                if weapon_fusion and ConfigRead.weapon_fusion_compat then
                    local swapAnimations = mod.GetWeaponFusionSwapAnimationData(weaponName)
                    for key, value in pairs(swapAnimations or {}) do
                        game.SwapAnimation({Name = key, DestinationName = value, Reverse = value == "Reverse"})
                        game.SessionMapState[_PLUGIN.guid .. "FusionAnimSwaps"] = game.SessionMapState[_PLUGIN.guid .. "FusionAnimSwaps"] or {}
                        game.SessionMapState[_PLUGIN.guid .. "FusionAnimSwaps"][key] = true
                    end
                end
            end
        end
    end
end

local weaponFusionModelData = {
    WeaponSuit = {
        Primary = {
            WeaponSuitL_Base_Mesh = true,
            WeaponSuitR_Base_Mesh = true,
        },
        Secondary = {
            WeaponSuitB_Base_Mesh = true,
        }
    },
    WeaponTorch = {
        Secondary = {
            WeaponTorchR_Mesh = true,
            WeaponTorchL_Mesh = true,
        },
        Primary = {}
    },
    WeaponDagger = {
        Primary = {
            WeaponDaggerA_Mesh = true,
        },
        Secondary = {
            WeaponDaggerB_Mesh = true,
        }
    }
}

function mod.GetWeaponFusionReplacementModels(weaponName)
    local currentPrimaryAspect = game.GameState.LastWeaponUpgradeName[weaponName]
    if currentPrimaryAspect and weaponFusionModelData[weaponName] then
        local trait_1 = game.TraitData[currentPrimaryAspect]
        local currentSecondaryAspect = trait_1["zerp-WeaponFusion" .. "SecondaryAspect"]
        if currentSecondaryAspect then
            local trait_2 = game.TraitData[string.gsub(currentSecondaryAspect, "_Secondary", "")]
            if weaponName == trait_2.RequiredWeapon then
                local result = {}
                for key, _ in pairs(weaponFusionModelData[weaponName].Primary) do
                    result[key] = trait_1.ReplacementGrannyModels[key]
                end
                for key, _ in pairs(weaponFusionModelData[weaponName].Secondary) do
                    result[key] = trait_2.ReplacementGrannyModels[key]
                end
                return result
            end
        end
    end
end

local weaponFusionSwapAnimData = {
    WeaponTorch = {
        Secondary = {},
        Primary = {
            TorchSpecialDurationAspect = {
                MelTorchFlameRight = "Reverse",
                EosTorchFlameRight = "MelTorchFlameRight",
                MorosTorchFlameRight = "MelTorchFlameRight",
                SupayTorchFlameRight = "MelTorchFlameRight",
                MelTorchFlameLeft = "Reverse",
                EosTorchFlameLeft = "MelTorchFlameLeft",
                MorosTorchFlameLeft = "MelTorchFlameLeft",
                SupayTorchFlameLeft = "MelTorchFlameLeft",
            },
            TorchSprintRecallAspect = {
                MelTorchFlameRight = "EosTorchFlameRight",
                EosTorchFlameRight = "Reverse",
                MorosTorchFlameRight = "EosTorchFlameRight",
                SupayTorchFlameRight = "EosTorchFlameRight",
                MelTorchFlameLeft = "EosTorchFlameLeft",
                EosTorchFlameLeft = "Reverse",
                MorosTorchFlameLeft = "EosTorchFlameLeft",
                SupayTorchFlameLeft = "EosTorchFlameLeft",
            },
            TorchDetonateAspect = {
                MelTorchFlameRight = "MorosTorchFlameRight",
                EosTorchFlameRight = "MorosTorchFlameRight",
                MorosTorchFlameRight = "Reverse",
                SupayTorchFlameRight = "MorosTorchFlameRight",
                MelTorchFlameLeft = "MorosTorchFlameLeft",
                EosTorchFlameLeft = "MorosTorchFlameLeft",
                MorosTorchFlameLeft = "Reverse",
                SupayTorchFlameLeft = "MorosTorchFlameLeft",
            },
            TorchAutofireAspect = {
                MelTorchFlameRight = "SupayTorchFlameRight",
                EosTorchFlameRight = "SupayTorchFlameRight",
                MorosTorchFlameRight = "SupayTorchFlameRight",
                SupayTorchFlameRight = "Reverse",
                MelTorchFlameLeft = "SupayTorchFlameLeft",
                EosTorchFlameLeft = "SupayTorchFlameLeft",
                MorosTorchFlameLeft = "SupayTorchFlameLeft",
                SupayTorchFlameLeft = "Reverse",
            },
        }
    }
}

function mod.GetWeaponFusionSwapAnimationData(weaponName)
    local currentPrimaryAspect = game.GameState.LastWeaponUpgradeName[weaponName]
    if currentPrimaryAspect and weaponFusionSwapAnimData[weaponName] then
        local trait_1 = game.TraitData[currentPrimaryAspect]
        local currentSecondaryAspect = trait_1["zerp-WeaponFusion" .. "SecondaryAspect"]
        if currentSecondaryAspect then
            local trait_2 = game.TraitData[string.gsub(currentSecondaryAspect, "_Secondary", "")]
            if weaponName == trait_2.RequiredWeapon then
                local result = {}
                game.OverwriteTableKeys(result, weaponFusionSwapAnimData[weaponName].Primary[trait_1.Name])
                game.OverwriteTableKeys(result, weaponFusionSwapAnimData[weaponName].Secondary[trait_2.Name])
                return result
            end
        end
    end
end