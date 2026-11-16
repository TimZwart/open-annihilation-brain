-- Entry script. It must return one table of hooks; a missing hook is
-- skipped, so delete the ones you do not need.
--
-- Globals: `game` (the match, read-only), `me` (this seat), `brain`
-- (random, timers, chat, sites), and `units`, `weapons`, `features`.
-- Orders given in a hook take effect on the next tick.
--
-- Do not call this table `brain`: that would shadow the global `brain`.
local computations = require("computations")
local firstStep = true
local commander = nil
local futureIdleEnergyBalance = 25
local futureIdleMetalBalance = 1
local amountOfShipyards = 0
local amountOfAdvShipyards = 0
local amountOfVehiclePlants = 0
local amountOfAdvVehiclePlants = 0
local ownPlayerInfo = nil
local targetPlayerInfo = nil
local energyFactor = 1
local wavefactor = 1
local initial_attack_wave_size = 4

local lastcellx = 0
local lastcellz = 0
local xbuilddirection = 1
local zbuilddirection = 1
local tanks = 0
local numComs = 0
local numAdvCons = 0
local numConships = 0
local numAdvConsSubs = 0
local numCruisers = 0
local numMissileships = 0
local numBattleships = 0
local lospermanent = false

local metal_spots = nil
local underwater_metal_spots = {}

local decisionalreadyplannedforcommander = false

local targetPlayerComposition = {lighttanks=0, anti_swarm=0, mediumtanks=0, combat_aircraft=0}
local amountOfAA = 0

local debugChat = true -- tools/pack.ps1 sets this to false in the published package
local stepfunctionRunning = false
local hooks = {}

local non_land_map = nil

local function debugPrint(text)
    if debugChat then
        brain.say(text)
    end
    print(text)
end

local function cellpostoworldposwhenplacingbuilding (cx, cz, building_name)
    local building_record = units[building_name]
    return {x=cx*16+building_record.footprintx*8, z=cz*16+building_record.footprintz*8}
end
local function israndomstartpositions()
    if targetPlayerInfo ~= nil then
        return targetPlayerInfo.start_x == nil
    else
        debugPrint("targetPlayerInfo is still nil, do not call israndomstartpositions until it is set")
        return nil
    end
end
local function buildMetalExtractorWith(builder)
    local buildlist = game.build_list(builder.type)
    local building_name = nil
    if(me.side_name == "ARM") then
        building_name = "ARMMEX"
    end
    if (me.side_name == "CORE") then
        building_name = "CORMEX"
    end
    local buildercellpos = computations.worldpostocellpos(builder.position.x, builder.position.z)
    table.sort(metal_spots, function (a, b) return computations.square(a.cx - buildercellpos.x) + computations.square(a.cz - buildercellpos.z) < computations.square(b.cx - buildercellpos.x) + computations.square(b.cz - buildercellpos.z) end)
    local the_spot = nil
    for _, spot in ipairs(metal_spots) do
        if(brain.site(building_name, spot.cx, spot.cz)) then
            the_spot = spot
            break
        end
    end
    if the_spot ~= nil then
        local cx_placed, cz_placed, xplaced, zplaced = brain.place(building_name, cellpostoworldposwhenplacingbuilding(the_spot.cx, the_spot.cz, building_name), 200)
        if( cx_placed ~= the_spot.cx or cz_placed ~= the_spot.cz) then
            debugPrint("discepancy between what site() returned and what place() returned")
            debugPrint("Warning: buildMetalExtractorWith placed " .. building_name .. " at " .. cx_placed .. ", " .. cz_placed .. " instead of " .. the_spot.cx .. ", " .. the_spot.cz)
        end
        return builder:build(building_name, {x=xplaced, z=zplaced})
    else
        debugPrint("Could not find a place to build " .. building_name)
        return false
    end
end

local function buildUnderWaterMetalExtractorWith(builder)
    local buildlist = game.build_list(builder.type)
    local building_name = nil
    if(me.side_name == "ARM") then
        building_name = "ARMUWMEX"
    end
    if (me.side_name == "CORE") then
         building_name = "CORUWMEX"
    end
    local buildercellpos = computations.worldpostocellpos(builder.position.x, builder.position.z) 
    table.sort(underwater_metal_spots, function (a, b) return computations.square(a.cx - buildercellpos.x) + computations.square(a.cz - buildercellpos.z) < computations.square(b.cx - buildercellpos.x) + computations.square(b.cz - buildercellpos.z) end) 
    local the_spot = nil 
    for _, spot in ipairs(underwater_metal_spots) do
        if(brain.site(building_name, spot.cx, spot.cz)) then
            the_spot = spot
            break
        end
    end
    if the_spot ~= nil then
        local cx_placed, cz_placed, xplaced, zplaced = brain.place(building_name, cellpostoworldposwhenplacingbuilding(the_spot.cx, the_spot.cz, building_name), 200) 
        if( cx_placed ~= the_spot.cx or cz_placed ~= the_spot.cz) then
           debugPrint("discepancy between what site() returned and what place() returned") debugPrint("Warning: buildMetalExtractorWith placed " .. building_name .. " at " .. cx_placed .. ", " .. cz_placed .. " instead of " .. the_spot.cx .. ", " .. the_spot.cz)
        end
        return builder:build(building_name, {x=xplaced, z=zplaced})
    else
        debugPrint("Could not find a place to build " .. building_name)
        return false
    end
end

local function buildGenericThingWithBuilder(builder, armthingname, corethingname, runtankcanmoveoutofplantcheck, unittypetocheck)
    local buildlist = game.build_list(builder.type)
    local building_name = nil
    if(me.side_name == "ARM") then
        building_name = armthingname
    end
    if (me.side_name == "CORE") then
        building_name = corethingname
    end

    local building_record = nil
    for _, buildable in ipairs(buildlist) do
        if(buildable.unitname == building_name) then
            building_record = buildable
        end
    end
    if (building_record ~= nil) then
        local loopcounter = 0
        local placeInCellsX = nil
        local placeInCellsZ = nil
        repeat
            if loopcounter > 400 then
                debugPrint("Could not find a place to build " .. building_name)
                return false
            end
            placeInCellsX = lastcellx+(ownPlayerInfo.start_x:floor() - 10)//16 
            placeInCellsZ = lastcellz+(ownPlayerInfo.start_z:floor() - 10)//16
            if xbuilddirection > 0 and game.map.width - placeInCellsX < 10 then
                xbuilddirection = -1
            end
            if xbuilddirection < 0 and placeInCellsX < 10 then
                xbuilddirection = 1
            end
            if zbuilddirection > 0 and game.map:height() - placeInCellsZ < 10 then
                zbuilddirection = -1
            end
            if zbuilddirection < 0 and placeInCellsZ < 10 then
                zbuilddirection = 1
            end
            if loopcounter % 2 == 0 then
                lastcellx = lastcellx + xbuilddirection * 4 -- allow some spacing, not guaranteed because we have to use .place to get the final build place
            else
                lastcellz = lastcellz + zbuilddirection * 4 
            end
            loopcounter = loopcounter + 1
            local resultFromSite = brain.site(building_record, placeInCellsX, placeInCellsZ) and (not runtankcanmoveoutofplantcheck or game.map:passable(unittypetocheck, placeInCellsX, placeInCellsZ+building_record.footprintz*2) == 3) -- check the cell under it so that vehhicles can leave a plant if needed
        until resultFromSite
        local _, _, xplaced, zplaced = brain.place(building_record, cellpostoworldposwhenplacingbuilding(placeInCellsX, placeInCellsZ, building_name), 200)
        return builder:build(building_record, {x=xplaced, z=zplaced})
    else
        return false
    end
end

local function buildThingWithBuilder(builder, armthingname, corethingname, runtankcanmoveoutofplantcheck)
    return buildGenericThingWithBuilder(builder, armthingname, corethingname, runtankcanmoveoutofplantcheck, "CORGOL")
end

local function buildSolar(builder)
    local started_building = buildThingWithBuilder(builder, "ARMSOLAR", "CORSOLAR", false)
    if started_building then
        futureIdleEnergyBalance = futureIdleEnergyBalance + 20 -- this is the energy production of a solar
    end
    return started_building
end

local function buildMetalMaker(builder)
    local started_building = buildThingWithBuilder(builder, "ARMMAKR", "CORMAKR")
    if started_building then
        futureIdleEnergyBalance = futureIdleEnergyBalance - 60 -- this is the energy cost of a metal maker
        futureIdleMetalBalance = futureIdleMetalBalance + 1 -- this is the metal production of a metal maker
    end
    return started_building
end

local function buildThingWithFactory(vehicle_plant, armthingname, corethingname)
    local buildlist = game.build_list(vehicle_plant.type)
    local unit_name = nil
    if(me.side_name == "ARM") then
        unit_name = armthingname
    end
    if(me.side_name == "CORE") then
        unit_name = corethingname
    end
    vehicle_plant:queue(unit_name)
end

local function buildThingWithVehiclePlant(vehicle_plant, armthingname, corethingname)
    buildThingWithFactory(vehicle_plant, armthingname, corethingname)
end

local function buildVehiclePlant(builder)
    local started_building = buildThingWithBuilder(builder, "ARMVP", "CORVP", true)
    if started_building then
        amountOfVehiclePlants = amountOfVehiclePlants + 1
    end
    return started_building
end

local function buildShipyard(builder)
    local started_building = buildGenericThingWithBuilder(builder, "ARMSY", "CORSY", true, "ARMBATS")
    if started_building then
        amountOfShipyards = amountOfShipyards + 1
    end
    return started_building
end

local function buildTank(vehicle_plant)
    buildThingWithVehiclePlant(vehicle_plant,"ARMFLASH", "CORGATOR")
end

local function buildAntiSwarm(vehicle_plant)
    buildThingWithVehiclePlant(vehicle_plant, "ARMFLASH", "CORLEVLR")
end

local function buildMediumTank(vehicle_plant)
    buildThingWithVehiclePlant(vehicle_plant,"ARMSTUMP", "CORRAID")
end

local function buildCons(vehicle_plant)
    buildThingWithVehiclePlant(vehicle_plant,"ARMCV", "CORCV")
    numComs = numComs + 1
end

local function computetargetcoordinates()
    local targetx = nil
    local targetz = nil
    if israndomstartpositions() then 
        for _, otherunit in ipairs(me.seen) do
            if otherunit.owner == targetPlayerInfo.player then
                targetx = otherunit.position.x
                targetz = otherunit.position.z
                break
            end
        end
        if targetx == nil then
            debugPrint("could not find a target for tanks, attacking the edge of the map")
            local farthestdistance = 0
            local farthest_starting_point = {x=ownPlayerInfo.start_x, z=ownPlayerInfo.start_z}
            local startx = ownPlayerInfo.start_x
            local startz = ownPlayerInfo.start_z
            for _, start in ipairs(game.map:starts()) do
                local distance = computations.square((startx - start.x)) + computations.square((startz - start.z))
                if distance:tonumber() > farthestdistance then
                    farthestdistance = distance:tonumber()
                    farthest_starting_point = {x=start.x, z=start.z}
                end
            end
            targetx = farthest_starting_point.x
            targetz = farthest_starting_point.z
        end
    else
        targetx = targetPlayerInfo.start_x
        targetz = targetPlayerInfo.start_z
    end
    return targetx, targetz    
end

local function isenemycommanderseen()
    for _, otherunit in ipairs(me.seen) do
        if otherunit.owner == targetPlayerInfo.player and isOneOutOfTwoTypes("ARMCOM", "CORCOM") then
            return true
        end
    end
    return false
end



local function step()
    if firstStep then
        debugPrint("Hello world!")
        firstStep = false
        if commander == nil then 
            commander = me:units()[1] -- outside of campaign scenarios and odd mods / mutators commander is going to be the only unit at the start. we assume death commander is game ends setting for now -- we also assume a two player game because otherwise a commander could die and a new unit of ours could occupy its place in the 'slots' list
        end
        for _, playerInfo in ipairs(me:players()) do
            if playerInfo.player == me.player then
                ownPlayerInfo = playerInfo
            else
                if not playerInfo.allied and playerInfo.alive then 
                    targetPlayerInfo = playerInfo
                end
            end
        end
        lospermanent = isenemycommanderseen()
        local targetx, targetz = computetargetcoordinates()
        local reachable = game.map:reachable({x=ownPlayerInfo.start_x, z=ownPlayerInfo.start_z}, {x=targetx, z=targetz}, "CORGOL")
        if reachable == nil then
            debugPrint("it cant be determined whether were on a land map")
        end
        non_land_map = reachable == false
        if non_land_map then
            debugPrint("non land map detected, the ai cannot really play on these maps")
        end
        metal_spots = game.map:metal_spots()
        if metal_spots == nil then
            debugPrint("No metal spots found on map, this is weird. Likely a bug.")
        else
            local land_metal_spots = {}
            for _, metal_spot in ipairs(metal_spots) do
                local lowheight, highheight = game.map:heights(metal_spot.cx, metal_spot.cz)
                if highheight > game.map.sea_level then
                    table.insert(land_metal_spots, metal_spot)
                else
                    table.insert(underwater_metal_spots, metal_spot)
                end
            end
            metal_spots = land_metal_spots
        end
        buildSolar(commander)
    end
end

local function energydifference()
    return me.energy_produced:tonumber() - me.energy_requested:tonumber()
end

local function metaldifference()
    return me.metal_produced:tonumber() - me.metal_requested:tonumber()
end

local function buildLevel1Econ(builder)
    local started_building_metal_producer = false
    if energydifference() > 4 * energyFactor then
        local mex_build_started = buildMetalExtractorWith(builder)
        started_building_metal_producer = mex_build_started
        if not mex_build_started and energydifference() > 60 * energyFactor then -- at this point this is the actual engergy balance because the builder is idle and we waited 60 ticks for the energy balance to update. if we are still above 60 then we can build a metal maker
            debugPrint("building maker bc energydifference is " .. energydifference())
            started_building_metal_producer = buildMetalMaker(builder)
        end
    end
    if not started_building_metal_producer then
        debugPrint("building solar bc energydifference is " .. energydifference())
        return buildSolar(builder)
    end
    return started_building_metal_producer
end

local function buildLevel1WaterEcon(builder)
    local started_building_metal_producer = false
    if energydifference() > 4 * energyFactor then
        local mex_build_started = buildUnderWaterMetalExtractorWith(builder)
        started_building_metal_producer = mex_build_started
        if not mex_build_started and energydifference() > 60 * energyFactor then -- at this point this is the actual engergy balance because the builder is idle and we waited 60 ticks for the energy balance to update. if we are still above 60 then we can build a metal maker
            debugPrint("building maker bc energydifference is " .. energydifference())
            started_building_metal_producer = buildFloatingMetalMaker(builder)
        end
    end
    if not started_building_metal_producer then
        debugPrint("building solar bc energydifference is " .. energydifference())
        return buildGenericThingWithBuilder(builder, "ARMTIDE", "CORTIDE")
    end
    return started_building_metal_producer
end

local function buildLevel1LandOrWater(builder)
    local started_building_metal_producer = false
    if energydifference() > 4 * energyFactor then
        local distance_mex = determineDistanceForMetalExtractor(builder)
        local distance_underwater_mex = determineDistanceForUnderwaterMetalExtractor(builder)
        if distance_mex < 1.3*distance_underwater_mex then
            started_building_metal_producer = buildMetalExtractorWith(builder)
        else
            started_building_metal_producer = buildUnderWaterMetalExtractorWith(builder)
        end
    end
    if not started_building_metal_producer then
        local distance_tidal_gen = determineDistanceForTidalGenerator(builder)
        local distance_solar_collector = determineDistanceForSolarCollector(builder)
        if distance_solar_collector > distance_tidal_gen then
            return buildSolar(builder)
        else
            return buildGenericThingWithBuilder(builder, "ARMTIDE", "CORTIDE")
        end
    end
end

local function onComIdleAndEnergyBalanceUpdated()
    if not commander.alive then
        return
    end
    decisionalreadyplannedforcommander = false
    local started_building = false
    if metaldifference() > 5 and amountOfVehiclePlants + amountOfShipyards == 0 then
        if non_land_map then
            started_building = buildShipyard(commander)
            if started_building then
                energyFactor = 1.1
            end
        else
            started_building = buildVehiclePlant(commander)
            if started_building then
                energyFactor = 1.1
            end
        end
    end
    if not started_building and metaldifference() > 5 * ( 1 + amountOfVehiclePlants + amountOfShipyards) and energydifference() > 10 then
        if not non_land_map or amountOfVehiclePlants == 0 and amountOfShipyards >= 2 then
            started_building = buildVehiclePlant(commander)
        else
            started_building = buildShipyard(commander)
        end
    end
    if not started_building then
        started_building = buildLevel1Econ(commander)
    end
    if not started_building then
        brain.after(60, onComIdleAndEnergyBalanceUpdated) -- try again after a sec
    end
end

local function onConsIdleAndEnergyBalanceUpdated(con)
    if not con.alive then
        return
    end
    local started_building = false
    if targetPlayerComposition.combat_aircraft > amountOfAA and (me.metal > 10 and me.energy > 100 or metaldifference()>1 and energydifference()>2) then
        started_building = buildThingWithBuilder(con, "ARMRL", "CORRL")
        amountOfAA = amountOfAA + 1
    end
    if not started_building and amountOfAdvVehiclePlants == 0 and metaldifference() > 5 and energydifference() > 10 or me.metal:tonumber() > 600 and me.energy:tonumber() > 1200 then
        started_building = buildThingWithBuilder(con, "ARMAVP", "CORAVP")
        if started_building then
            amountOfAdvVehiclePlants = amountOfAdvVehiclePlants + 1
        end
    end
    if not started_building then
        debugPrint("not building adv vehicle plant bc energydifference is " .. energydifference())
        debugPrint(" and metaldifference is " .. metaldifference())
        debugPrint(" and me.metal is " .. me.metal:tonumber())
        debugPrint(" and me.energy is " .. me.energy:tonumber())
        debugPrint(" and amountOfAdvVehiclePlants is " .. amountOfAdvVehiclePlants)
        started_building = buildLevel1Econ(con)
    end
    if not started_building then
        brain.after(60, function() onConsIdleAndEnergyBalanceUpdated(con) end) -- try again after a sec
    end
end

local function onConShipIdleAndEnergyBalanceUpdated(conship)
    if not conship.alive then
        return
    end
    local started_building = false
    if targetPlayerComposition.combat_aircraft > amountOfAA and (me.metal > 10 and me.energy > 100 or metaldifference()>1 and energydifference()>2) then
        started_building = buildThingWithBuilder(conship, "ARMFRT", "CORFRT")
        amountOfAA = amountOfAA + 1
    end
    if not started_building and amountOfAdvShipyards == 0 and metaldifference() > 5 and energydifference() > 10 or me.metal:tonumber() > 600 and me.energy:tonumber() > 1200 then
        started_building = buildGenericThingWithBuilder(conship, "ARMASY", "CORASY", true, "ARMBATS")
        if started_building then
            amountOfAdvShipyards= amountOfAdvShipyards + 1
        end
    end
    if not started_building then
        debugPrint("not building adv vehicle plant bc energydifference is " .. energydifference())
        debugPrint(" and metaldifference is " .. metaldifference())
        debugPrint(" and me.metal is " .. me.metal:tonumber())
        debugPrint(" and me.energy is " .. me.energy:tonumber())
        debugPrint(" and amountOfAdvShipyards is " .. amountOfAdvShipyards)
        started_building = buildLevel1WaterEcon(conship)
    end
    if not started_building then
        brain.after(60, function() onConShipIdleAndEnergyBalanceUpdated(conship) end) -- try again after a sec
    end
end

local function onVehiclePlantIdleAndEnergyBalanceUpdated(vehicle_plant)
    if(vehicle_plant.alive == false) then
        return
    end
    if metaldifference() > 5 and energydifference() > 10 or me.metal:tonumber() > 300 and me.energy:tonumber() > 600 then
        if me.metal_produced:tonumber() > 11 + 10*numComs then
            buildCons(vehicle_plant)
        elseif targetPlayerComposition.lighttanks > targetPlayerComposition.anti_swarm and targetPlayerComposition.lighttanks > targetPlayerComposition.mediumtanks then
            buildAntiSwarm(vehicle_plant)
        elseif targetPlayerComposition.mediumtanks > targetPlayerComposition.lighttanks and targetPlayerComposition.mediumtanks > targetPlayerComposition.anti_swarm then
            buildTank(vehicle_plant)
        else
            buildMediumTank(vehicle_plant)
        end

    else
        debugPrint("not building tank bc energydifference is " .. energydifference() .. " and metaldifference is " .. metaldifference() .. " and me.metal is " .. me.metal:tonumber() .. " and me.energy is " .. me.energy:tonumber())
        brain.after(300, function() onVehiclePlantIdleAndEnergyBalanceUpdated(vehicle_plant) end) -- wait a second to see if the energy balance changes before we build something
    end
end

local function buildscoutships(shipyard)
    buildThingWithFactory(shipyard, "ARMPT", "CORPT")
end

local function onShipyardIdleAndEnergyBalanceUpdated(shipyard)
    if(shipyard.alive == false) then
        return
    end
    if amountOfShipyards <= 2 and lospermanent then
        buildscoutships(shipyard) -- cant really afford to have shipyards idle at all if they can see everything because you can get overwhelmed very easily. one vs two scouts can mean game over.
    elseif metaldifference() > 5 and energydifference() > 10 or me.metal:tonumber() > 300 and me.energy:tonumber() > 600 then
        if me.metal_produced:tonumber() > 11 + 10*numConships then
            buildThingWithFactory(shipyard, "ARMCS", "CORCS")
            numConships = numConships + 1
        else
            buildscoutships(shipyard)
        end
    else
        debugPrint("not building ship bc energydifference is " .. energydifference() .. " and metaldifference is " .. metaldifference() .. " and me.metal is " .. me.metal:tonumber() .. " and me.energy is " .. me.energy:tonumber())
        brain.after(300, function() onShipyardIdleAndEnergyBalanceUpdated(shipyard) end) -- wait a second to see if the energy balance changes before we build something
    end
end

local function onAdvShipyardIdleAndEnergyBalanceUpdated(shipyard)
    if(shipyard.alive == false) then
        return
    end
    if metaldifference() > 5 and energydifference() > 10 or me.metal:tonumber() > 300 and me.energy:tonumber() > 600 then
        if me.metal_produced:tonumber() > 11 + 10*numAdvConsSubs then
            buildThingWithFactory(shipyard, "ARMACSUB", "CORACSUB")
            numAdvConsSubs = numAdvConsSubs + 1
        else
            if numCruisers < 3*numBattleships + numMissileships then
                buildThingWithFactory(shipyard, "ARMCRUS", "CORCRUS")
                numCruisers = numCruisers + 1
            elseif numMissileships < 2 * numBattleships  then
                buildThingWithFactory(shipyard, "ARMMSHIP", "CORMSHIP")
            else
                buildThingWithFactory(shipyard, "ARMBATS", "CORBATS")
            end
        end
    else
        debugPrint("not building ship bc energydifference is " .. energydifference() .. " and metaldifference is " .. metaldifference() .. " and me.metal is " .. me.metal:tonumber() .. " and me.energy is " .. me.energy:tonumber())
        brain.after(300, function() onAdvShipyardIdleAndEnergyBalanceUpdated(shipyard) end) -- wait a second to see if the energy balance changes before we build something
    end
end

local function buildThingWithAdvancedVehiclePlant(vehicle_plant, armthingname, corethingname)
    local buildlist = game.build_list(vehicle_plant.type)
    local unit_name = nil
    if(vehicle_plant.type.unitname == "ARMAVP") then
        unit_name = armthingname
    end
    if (vehicle_plant.type.unitname == "CORAVP") then
        unit_name = corethingname
    end
    local unit_record = nil
    for _, buildable in ipairs(buildlist) do
        if(buildable.unitname == unit_name) then
            unit_record = buildable
        end
    end
    vehicle_plant:queue(unit_record)
end

local function buildAdvancedCons(vehicle_plant)
    buildThingWithAdvancedVehiclePlant(vehicle_plant,"ARMACV", "CORACV")
    numAdvCons = numAdvCons + 1
end

local function onAdvancedVehiclePlantIdleAndEnergyBalanceUpdated(vehicle_plant)
    if(vehicle_plant.alive == false) then
        return
    end
    if metaldifference() > 5 and energydifference() > 10 or me.metal:tonumber() > 400 and me.energy:tonumber() > 800 then
        if me.metal_produced:tonumber() > 25 + 10*numAdvCons then
            buildAdvancedCons(vehicle_plant)
        else
            buildThingWithAdvancedVehiclePlant(vehicle_plant,"ARMLATNK", "CORGOL")
        end
    else
        debugPrint("not building lvl 2 unit bc energydifference is " .. energydifference() .. " and metaldifference is " .. metaldifference() .. " and me.metal is " .. me.metal:tonumber() .. " and me.energy is " .. me.energy:tonumber())
        brain.after(300, function() onAdvancedVehiclePlantIdleAndEnergyBalanceUpdated(vehicle_plant) end) -- wait a second to see if the energy balance changes before we build something
    end
end
local function isOneOutOfTwoTypes(unit, armthingname, corethingname)
   return unit.type.unitname == armthingname or unit.type.unitname == corethingname
end

local function isgroundcombatunit(unit)
    return unit.type.unitname == "ARMFLASH" or unit.type.unitname == "CORGATOR" or unit.type.unitname == "ARMSTUMP" or unit.type.unitname == "CORRAID" or unit.type.unitname == "CORLEVLR" or unit.type.unitname == "ARMLATNK" or unit.type.unitname == "CORGOL"
end
local function isnavalcombatunit(unit)
    return isOneOutOfTwoTypes(unit, "ARMPT", "CORPT") or isOneOutOfTwoTypes(unit, "ARMBATS", "CORBATS") or isOneOutOfTwoTypes(unit, "ARMMSHIP", "CORMSHIP") or isOneOutOfTwoTypes(unit, "ARMCRUS", "CORCRUS")
end

-- Before the first tick. Return true, or a string the player sees as the
-- reason this brain does not fit the game.
function hooks.fits(game)
    return true
end

-- Before the first tick, and again after a saved game loads. `saved` is
-- what save() returned, or nil.
function hooks.start(game, me, saved)
    -- these guards are there for if start is called more than once other than from a saved game. conversations with llms insist this may happen
    if not stepfunctionRunning then
        stepfunctionRunning = true
        brain.every(30, step)
    end
end

-- Return plain data to keep in a saved game (no unit handles, functions
-- or metatables), or nothing.
function hooks.save()
end

-- Return text for the console's AI report, at most 64 KiB.
function hooks.report()
end

-- Own units ---------------------------------------------------------------

function hooks.onUnitCreated(unit, builder)
end


function hooks.onUnitFinished(unit, builder)
    if not unit.alive then
        return
    end
    if unit.type.unitname == "ARMVP" or unit.type.unitname == "CORVP" then
        brain.after(60, function() onVehiclePlantIdleAndEnergyBalanceUpdated(unit) end) -- wait a second to see if the energy balance changes before we build something
    end
    if unit.type.unitname == "ARMAVP" or unit.type.unitname == "CORAVP" then
        brain.after(60, function() onAdvancedVehiclePlantIdleAndEnergyBalanceUpdated(unit) end) -- wait a second to see if the energy balance changes before we build something
    end
    if isOneOutOfTwoTypes(unit, "ARMSY", "CORSY") then
        brain.after(60, function() onShipyardIdleAndEnergyBalanceUpdated(unit) end) -- wait a second to see if the energy balance changes before we build something
    end
    if isOneOutOfTwoTypes(unit, "ARMASY", "CORASY") then
        brain.after(60, function() onAdvShipyardIdleAndEnergyBalanceUpdated(unit) end) -- wait a second to see if the energy balance changes before we build something
    end

    if builder ~= nil and builder.alive and (builder.type.unitname == "ARMVP" or builder.type.unitname == "CORVP") then
        brain.after(60, function() onVehiclePlantIdleAndEnergyBalanceUpdated(builder) end) -- wait a second to see if the energy balance changes before we build something
    end
    if builder ~= nil and builder.alive and (builder.type.unitname == "ARMAVP" or builder.type.unitname == "CORAVP") then
        brain.after(60, function() onAdvancedVehiclePlantIdleAndEnergyBalanceUpdated(builder) end) -- wait a second to see if the energy balance changes before we build something
    end
    if builder ~= nil and builder.alive and isOneOutOfTwoTypes(builder, "ARMSY", "CORSY") then
        brain.after(60, function() onShipyardIdleAndEnergyBalanceUpdated(builder) end) -- wait a second to see if the energy balance changes before we build something
    end
    if builder ~= nil and builder.alive and isOneOutOfTwoTypes(builder, "ARMASY", "CORASY") then
        brain.after(60, function() onAdvShipyardIdleAndEnergyBalanceUpdated(builder) end) -- wait a second to see if the energy balance changes before we build something
    end

    if isgroundcombatunit(unit) or isnavalcombatunit(unit) then
        tanks = tanks + 1
        if tanks > initial_attack_wave_size * wavefactor then
            wavefactor = wavefactor * 1.3
            -- attack with tanks
            local targetx, targetz = computetargetcoordinates()
            for _, tank in ipairs(me:units()) do
                if (isgroundcombatunit(tank) or isnavalcombatunit(tank)) and tank.finished then
                    local x = targetx + math.random(-100, 100)
                    local z = targetz + math.random(-100, 100)
                    tank:move({x=x, z=z})
                end
            end
        end
    end
end

local function iscombataircraft(unit)
    return unit.type.unitname == "ARMBRAWL" or unit.type.unitname == "ARMHAWK" or unit.type.unitname == "ARMPNIX" or unit.type.unitname == "ARMFIG" or unit.type.unitname == "ARMSFIG" or unit.type.unitname == "CORVAMP" or unit.type.unitname == "CORVENG" or unit.type.unitname == "CORSHAD" or unit.type.unitname == "CORAPE" or unit.type.unitname == "CORHURC" or unit.type.unitname == "CORSFIG"
end

-- kind is "weapon", "paralyze", "heal" or "environment".
function hooks.onUnitDamaged(unit, attacker, amount, kind)
end

-- Also fires for allies' deaths and seen enemies' deaths.
function hooks.onUnitDestroyed(unit, killer, wreck)
end

function hooks.onUnitGiven(unit, old, from, to)
end

function hooks.onUnitIdle(unit)
    if not unit.alive then
        return
    end
    if unit == commander and not decisionalreadyplannedforcommander then
        decisionalreadyplannedforcommander = true
        brain.after(60, onComIdleAndEnergyBalanceUpdated) -- wait a second to see if the energy balance changes before we build something
    end
    if unit.type.unitname == "ARMCV" or unit.type.unitname == "CORCV" then
        brain.after(60, function() onConsIdleAndEnergyBalanceUpdated(unit) end) -- wait a second to see if the energy balance changes before we build something
    end
    if isOneOutOfTwoTypes(unit, "ARMCS", "CORCS") then
        brain.after(60, function() onConShipIdleAndEnergyBalanceUpdated(unit) end) -- wait a second to see if the energy balance changes before we build something
    end
    -- vehicle_plants do not become idle
end

-- result is "done" or "failed".
function hooks.onCommandDone(unit, order, result)
end

function hooks.onUnitLoaded(unit, carrier)
end

function hooks.onUnitUnloaded(unit, carrier)
end

function hooks.onPathFailed(unit)
end

-- Sight and radar ---------------------------------------------------------

function hooks.onUnitSeen(unit)
    if unit.owner == targetPlayerInfo.player then
        if unit.type.unitname == "ARMFLASH" or unit.type.unitname == "CORGATOR" then
            targetPlayerComposition.lighttanks = targetPlayerComposition.lighttanks + 1
        elseif unit.type.unitname == "ARMWAR" or unit.type.unitname == "CORLEVLR" then
            targetPlayerComposition.anti_swarm = targetPlayerComposition.anti_swarm + 1
        elseif unit.type.unitname == "ARMSTUMP" or unit.type.unitname == "CORRAID" then
            targetPlayerComposition.mediumtanks = targetPlayerComposition.mediumtanks + 1
        elseif iscombataircraft(unit) then
            targetPlayerComposition.combat_aircraft = targetPlayerComposition.combat_aircraft + 1
        end
    end
end

function hooks.onUnitLost(unit)
end

function hooks.onRadarContact(contact)
end

function hooks.onRadarLost(contact)
end

-- Players -----------------------------------------------------------------

function hooks.onAllianceChanged(player, allied)
end

function hooks.onPlayerDefeated(player)
    if player == targetPlayerInfo.player then
        debugPrint("Target player defeated, selecting new target")
        for _, playerInfo in ipairs(me:players()) do
            if playerInfo ~= targetPlayerInfo and playerInfo.alive and not playerInfo.allied then
                targetPlayerInfo = playerInfo
                break
            end
        end
    end
end

-- to is "all", "allies", "enemies" or "me".
function hooks.onChat(from, text, to)
end

-- The end of every turn. 30 ticks is one second.
function hooks.onTick(tick)
end

return hooks
