game.OnAnyLoad{function ()
   mod.SwapWeaponMesh()
end}

Original_SetThingProperty = game.SetThingProperty

modutil.mod.Path.Wrap("SetThingProperty", function (base, args)
    Original_SetThingProperty = base
    base(args)
    if args.Property == "GrannyAlternateModelAttachment" and args.DestinationId == game.CurrentRun.Hero.ObjectId then
        mod.SwapWeaponMesh()
    end
end)