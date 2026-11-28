local moduletable = {}

function moduletable.buildThingWithFactory(vehicle_plant, armthingname, corethingname)
    local unit_name = nil
    if(me.side_name == "ARM") then
        unit_name = armthingname
    end
    if(me.side_name == "CORE") then
        unit_name = corethingname
    end
    vehicle_plant:queue(unit_name)
end

function moduletable.buildThingWithVehiclePlant(vehicle_plant, armthingname, corethingname)
    moduletable.buildThingWithFactory(vehicle_plant, armthingname, corethingname)
end


function moduletable.buildTank(vehicle_plant)
    moduletable.buildThingWithVehiclePlant(vehicle_plant,"ARMFLASH", "CORGATOR")
end

function moduletable.buildAntiSwarm(vehicle_plant)
    moduletable.buildThingWithVehiclePlant(vehicle_plant, "ARMFLASH", "CORLEVLR")
end

function moduletable.buildMediumTank(vehicle_plant)
    moduletable.buildThingWithVehiclePlant(vehicle_plant,"ARMSTUMP", "CORRAID")
end

return moduletable