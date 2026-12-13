-- Entry script. It must return one table of hooks; a missing hook is
-- skipped, so delete the ones you do not need.
--
-- Globals: `game` (the match, read-only), `me` (this seat), `brain`
-- (random, timers, chat, sites), and `units`, `weapons`, `features`.
-- Orders given in a hook take effect on the next tick.
--
-- Do not call this table `brain`: that would shadow the global `brain`.
local cp = require("computations")
local ut = require("unittypes")
local bu = require("buildunits")
local li = require("listutil")
local mn = require("mental_notebook")
local mi = require("misc")
local modproperties = require("modproperties")

local firstStep = true
local commander = nil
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
local fleeingUnits = {}

local lastcellx = 0
local lastcellz = 0
local lastcellwaterx = 0
local lastcellwaterz = 0
local xbuilddirection = 1
local zbuilddirection = 1
local xwaterbuilddirection = 1
local zwaterbuilddirection = 1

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

local targetPlayerCompositionByUnitType = {}
local amountOfAA = 0

local debugChat = true -- tools/pack.ps1 sets this to false in the published package

local dangerZones = {}
local defensiveZones = {}

local stepfunctionRunning = false
local hooks = {}

local non_land_map = nil
local unit_limit = 250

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

local function determineClosestMetalSpot(builder, building_name, list_of_metal_spots)
    local buildercellpos = cp.worldpostocellpos(builder.position.x, builder.position.z) 
    table.sort(list_of_metal_spots, function (a, b) return cp.distsquared_in_cells(a, {cx=buildercellpos.x, cz=buildercellpos.z}) < cp.distsquared_in_cells(b, {cx=buildercellpos.x, cz=buildercellpos.z}) end) 
    local the_spot = nil 
    for _, spot in ipairs(list_of_metal_spots) do
        if(brain.site(building_name, spot.cx, spot.cz)) then
            the_spot = spot
            break
        end
    end
    return the_spot
end

local function buildMetalExtractorWith(builder)
    local building_name = ut.determinemetalextractorname()
    local the_spot = determineClosestMetalSpot(builder, building_name, metal_spots)
    if the_spot ~= nil then
        local cx_placed, cz_placed, xplaced, zplaced = brain.place(building_name, cellpostoworldposwhenplacingbuilding(the_spot.cx, the_spot.cz, building_name), 200)
        if( cx_placed ~= the_spot.cx or cz_placed ~= the_spot.cz) then
            debugPrint("discepancy between what site() returned and what place() returned")
            debugPrint("Warning: buildMetalExtractorWith placed " .. building_name .. " at " .. cx_placed .. ", " .. cz_placed .. " instead of " .. the_spot.cx .. ", " .. the_spot.cz)
        end
        debugPrint("building metal extractor at " .. xplaced .. ", " .. zplaced)
        return builder:build(building_name, {x=xplaced, z=zplaced})
    else
        debugPrint("Could not find a place to build " .. building_name)
        return false
    end
end

local function buildUnderWaterMetalExtractorWith(builder)
    local building_name = ut.determineunderwatermetalextractorname()
    local the_spot = determineClosestMetalSpot(builder, building_name, underwater_metal_spots)
    if the_spot ~= nil then
        local cx_placed, cz_placed, xplaced, zplaced = brain.place(building_name, cellpostoworldposwhenplacingbuilding(the_spot.cx, the_spot.cz, building_name), 200) 
        if( cx_placed ~= the_spot.cx or cz_placed ~= the_spot.cz) then
           debugPrint("discepancy between what site() returned and what place() returned") debugPrint("Warning: buildMetalExtractorWith placed " .. building_name .. " at " .. cx_placed .. ", " .. cz_placed .. " instead of " .. the_spot.cx .. ", " .. the_spot.cz)
        end
        debugPrint("building underwater metal extractor at " .. xplaced .. ", " .. zplaced)
        return builder:build(building_name, {x=xplaced, z=zplaced})
    else
        debugPrint("Could not find a place to build " .. building_name)
        return false
    end
end



local function findplaceforbuilding(builder, building_name, runtankcanmoveoutofplantcheck, unittypetocheck, iswater)
    local lastcellxcopy = lastcellx
    local lastcellzcopy = lastcellz
    local xbuilddirectioncopy = xbuilddirection
    local zbuilddirectioncopy = zbuilddirection
    if iswater then
        lastcellxcopy = lastcellwaterx
        lastcellzcopy = lastcellwaterz
        xbuilddirectioncopy = xwaterbuilddirection
        zbuilddirectioncopy = zwaterbuilddirection
    end
    local building_record = units[building_name]
    local resultFromSite = nil
    if (building_record ~= nil) then
        local loopcounter = 0
        local placeInCellsX = nil
        local placeInCellsZ = nil
        repeat
            if loopcounter > 400 then
                debugPrint("Could not find a place to build " .. building_name)
                return nil
            end
            placeInCellsX = lastcellxcopy+(ownPlayerInfo.start_x:floor() - 10)//16
            placeInCellsZ = lastcellzcopy+(ownPlayerInfo.start_z:floor() - 10)//16
            if xbuilddirectioncopy > 0 and game.map.width - placeInCellsX < 10 then
                xbuilddirectioncopy = -1
            end
            if xbuilddirectioncopy < 0 and placeInCellsX < 10 then
                xbuilddirectioncopy = 1
            end
            if zbuilddirectioncopy > 0 and game.map:height() - placeInCellsZ < 10 then
                zbuilddirectioncopy = -1
            end
            if zbuilddirectioncopy < 0 and placeInCellsZ < 10 then
                zbuilddirectioncopy = 1
            end
            if loopcounter % 2 == 0 then
                lastcellxcopy = lastcellxcopy + xbuilddirectioncopy * 4 -- allow some spacing, not guaranteed because we have to use .place to get the final build place
            else
                lastcellzcopy = lastcellzcopy + zbuilddirectioncopy * 4 
            end
            loopcounter = loopcounter + 1
            resultFromSite = brain.site(building_record, placeInCellsX, placeInCellsZ) and (not runtankcanmoveoutofplantcheck or game.map:passable(unittypetocheck, placeInCellsX, placeInCellsZ+building_record.footprintz*2) == 3) -- check the cell under it so that vehhicles can leave a plant if needed
            for _, dangerzone in ipairs(dangerZones) do
                if cp.distsquared(cp.cellposcentretoworldpos(placeInCellsX, placeInCellsZ), dangerzone) < cp.square(dangerzone.range) then
                    resultFromSite = false
                    break
                end
            end
        until resultFromSite
        return {resultFromSite=resultFromSite, placeInCellsX=placeInCellsX, placeInCellsZ=placeInCellsZ, lastcellx=lastcellxcopy, lastcellz=lastcellzcopy, xbuilddirection=xbuilddirectioncopy, zbuilddirection=zbuilddirectioncopy}
    else
        return nil
    end
end

local function buildGenericThingWithBuilder(builder, buildingname, runtankcanmoveoutofplantcheck, unittypetocheck)
    local building_name = buildingname
    local iswater = ut.iswater(building_name)
    local resultfromfind = findplaceforbuilding(builder, building_name, runtankcanmoveoutofplantcheck, unittypetocheck, iswater)
    if resultfromfind == nil then
        return false
    end
    local placeInCellsX= resultfromfind.placeInCellsX
    local placeInCellsZ = resultfromfind.placeInCellsZ
    debugPrint(builder.type.unitname .. " building " .. building_name)
    if iswater then
        lastcellwaterx = resultfromfind.lastcellx
        lastcellwaterz = resultfromfind.lastcellz
        xwaterbuilddirection = resultfromfind.xbuilddirection
        zwaterbuilddirection = resultfromfind.zbuilddirection
    else
        debugPrint("changing lastcellx ".. lastcellx .. " to " .. resultfromfind.lastcellx)
        debugPrint("changing lastcellz ".. lastcellz .. " to " .. resultfromfind.lastcellz)
        lastcellx=resultfromfind.lastcellx
        lastcellz=resultfromfind.lastcellz -- so we do not search these cells again as we already likely covered them all in buildings
        xbuilddirection=resultfromfind.xbuilddirection
        zbuilddirection=resultfromfind.zbuilddirection
    end
    local _, _, xplaced, zplaced = brain.place(building_name, cellpostoworldposwhenplacingbuilding(placeInCellsX, placeInCellsZ, building_name), 200)
    -- under taucp it does not build and we want to find out why
    debugPrint("returns from brain.place xplaced ".. tostring(xplaced) .. "zplaced" .. tostring(zplaced))
    local retval = builder:build(building_name, {x=xplaced, z=zplaced})
    debugPrint("return value from builder:build ".. tostring(retval))
    if not retval then
        debugPrint("reasons orders were refused ")
        for reason, order_count in pairs(brain.order_counts("match")) do
            debugPrint(reason .." - " .. order_count)
        end
    end
    return retval
end


local function buildThingWithBuilder(builder, buildingname, runtankcanmoveoutofplantcheck)
    return buildGenericThingWithBuilder(builder, buildingname, runtankcanmoveoutofplantcheck, ut.determineCommanderName())
end

local function buildFloatingMetalMaker(builder)
    local building_name = ut.determinefloatingmetalmakername()
    if building_name then
        return buildGenericThingWithBuilder(builder, building_name, false, ut.determineCommanderName())
    end
    return false
end
local function buildSolar(builder)
    return buildThingWithBuilder(builder, ut.determinesolarcollectorname(), false)
end

local function buildMetalMaker(builder)
    local started_building = buildThingWithBuilder(builder, ut.determinemetalmakername(), false)
    return started_building
end

local function buildVehiclePlant(builder)
    local started_building = buildThingWithBuilder(builder, ut.determinevehicleplantname(), true)
    if started_building then
        amountOfVehiclePlants = amountOfVehiclePlants + 1
    end
    return started_building
end

local function buildShipyard(builder)
    local started_building = buildGenericThingWithBuilder(builder, ut.determineshipyardname(), true, ut.determinedestroyername()) -- would prefer to use the largest ship but ta zero does not have a battleship
    if started_building then
        amountOfShipyards = amountOfShipyards + 1
    end
    return started_building
end

local function getweaponrange(weapon)
    return weapons[weapon].range
end

local function getmaxweaponrange(unit)
    local weapon1 = unit.type.weapon1
    local weapon2 = unit.type.weapon2
    local weapon3 = unit.type.weapon3
    local maxrange = 0
    if weapon1 ~= nil and weapon1 ~= "" then
        maxrange = getweaponrange(weapon1)
    end 
    if weapon2 ~= nil and weapon2 ~= "" then
        local range = getweaponrange(weapon2)
        if range > maxrange then
            maxrange = range
        end
    end
    if weapon3 ~= nil and weapon3 ~= "" then
        local range = getweaponrange(weapon3)
        if range > maxrange then
            maxrange = range
        end
    end
    return maxrange
end

local function trypositionsnear(unit, position)
    if game.map:reachable(unit, position, unit.type) then
        return true
    end
    local positiontotry = {x=position.x-getmaxweaponrange(unit), z=position.z}
    if game.map:reachable(unit, positiontotry, unit.type) then
        return true
    end
    local positiontotry = {x=position.x+getmaxweaponrange(unit), z=position.z}
    if game.map:reachable(unit, positiontotry, unit.type) then
        return true
    end
    local positiontotry = {x=position.x, z=position.z+getmaxweaponrange(unit)}
    if game.map:reachable(unit, positiontotry, unit.type) then
        return true
    end
    local positiontotry = {x=position.x, z=position.z-getmaxweaponrange(unit)}
    if game.map:reachable(unit, positiontotry, unit.type) then
        return true
    end
    return false
end

local function putreachabletargetsintable(ourunits, targets)
    local reachabletargets = {}
    for _, position in ipairs(targets) do
        local reachable = true
        for _, unit in ipairs(ourunits) do
            if not trypositionsnear(unit, position) then
                reachable = false
            end
        end
        if reachable then
            table.insert(reachabletargets, position)
        end
    end
    return reachabletargets
end

local function addunittotargettables(owner, typename, strategictargets, targets, position)
    if owner == targetPlayerInfo.player then
        if ut.isresourcebuildingname(typename) then
            table.insert(strategictargets, position)
        end
        -- debugPrint("added something to targets table")
        table.insert(targets, position)
    end
end

local function findtargetunits(ourunits)
    local targets = {}
    local strategictargets = {}
    if lospermanent then 
        if #me.seen == 0 then
            debugPrint("los permamnent but we see no units weird")
        end
        for _, otherunit in ipairs(me.seen) do
            if otherunit.type ~= nil then --perhaps can be nil for units that recently died
                debugPrint("me.seen is not completely empty")
                addunittotargettables(otherunit.owner, otherunit.type.unitname, strategictargets, targets, otherunit.position)
            end
        end
    else
        for _, entry in ipairs(mn.mental_notebook) do
            addunittotargettables(entry.owner, entry.typename, strategictargets, targets, entry.lastknownposition)
        end
    end
    if #strategictargets > 0 then
        targets = strategictargets -- if there are resource buildings those become targets
    end
    local weaktargets = {}
    for _, position in ipairs(strategictargets) do
        local positionasnumber = cp.positiontonumber(position)
        local isweak = true
        for _, dangerZone in ipairs(dangerZones) do
            if cp.distsquared(positionasnumber, dangerZone) < cp.square(dangerZone.range) then
                isweak = false
                break
            end
        end
        if isweak then
            table.insert(weaktargets, position)
        end
    end
    local reachabletargets = putreachabletargetsintable(ourunits, weaktargets)
    if #reachabletargets > 0 then
        return reachabletargets, true
    end
    reachabletargets = putreachabletargetsintable(ourunits, targets)
    if #reachabletargets > 0 then
        return reachabletargets, false
    end
    return targets, false
    
    -- for all enemy units
    -- if metal extractor or moho
    -- if solar or other energy building
    -- if commander and we have a lot of units
    -- if reachable by our units
    -- if outside of danger zones
    -- else just pick one lol
end

local function assigntargetstounits(ourunits, targets)
    if #targets == 0 then
        return false
    end
    local listsofunitspertarget = li.splitlists(ourunits, #targets)
    for i, unitspertarget in ipairs(listsofunitspertarget) do
        local target = targets[i]
        for _, unit in ipairs(unitspertarget) do
            unit:move(target)
        end
    end
    return true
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
                local distance = cp.square((startx - start.x)) + cp.square((startz - start.z))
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

local function target(ourunits)
    local targets, isweak = findtargetunits(ourunits)
    if isweak then
        debugPrint("weak targets found dividing up units and going")
        assigntargetstounits(ourunits, targets)
    else
        -- no weak targets, so attack with everything
        local target = nil
        if #targets == 0 then
            debugPrint("no targets found targetting the old way")
            local targetx, targetz = computetargetcoordinates()
            target = {x=targetx, z=targetz}
        else
            local targetindex = math.random(1, #targets)
            target =targets[targetindex]
        end
        for _, unit in ipairs(ourunits) do
            unit:move(target)
        end
    end
end

local function updatedangerzones()
    dangerZones = {} -- just wipe it and rebuild
    for _, unit in ipairs(me.seen) do
        if unit.owner ~= nil and unit.owner ~= ownPlayerInfo.player and not me:allied(unit.owner) and unit.type.canattack then
            table.insert(dangerZones, {x=unit.position.x:tonumber(), z=unit.position.z:tonumber(), range=getmaxweaponrange(unit), unit=unit})
        end
    end
end

local function determineClosestSafeZone(position)
    local closest_distance = math.maxinteger
    local closestDefensiveZone = nil
    for _, safeZone in ipairs(defensiveZones) do
        local distsq = cp.distsquared(safeZone, position)
        if  distsq < closest_distance then
            closest_distance = distsq
            closestDefensiveZone = safeZone
        end
    end
    return closestDefensiveZone
end

local function ifclosetodangermovetosafety()
    -- for all own units
    for _, unit in ipairs(me:units()) do
        local isfleeing = false
        for _, fleeing in ipairs(fleeingUnits) do
            if fleeing.unit == unit then
                isfleeing = true
            end
        end
        if not isfleeing and ut.isConstructionUnit(unit) then
            for _, dangerZone in ipairs(dangerZones) do
                if cp.distsquared({x=unit.position.x:tonumber(), z=unit.position.z:tonumber()}, dangerZone) < cp.square(dangerZone.range) then
                    -- construction unit in a danger zone
                    local closestSafeZone = determineClosestSafeZone(cp.positiontonumber(unit.position))
                    if closestSafeZone ~= nil then
                        unit:move(cp.floorxz(closestSafeZone))
                        table.insert(fleeingUnits, {unit=unit, destinationZone=closestSafeZone})
                    else
                        local unitpos = cp.positiontonumber(unit.position)
                        -- flee in the opposite direction to the dangerzone
                        -- compute difference vector
                        local direction = cp.vectorminus(unitpos, dangerZone)
                        -- instersect the directional vector with the edge of the map
                        -- sla over als direction.x 0 is
                        -- unitpos.x + s * direction.x = 0
                        -- unitpos.x = - s *direction.x
                        -- -unitpos.x / direction.x = s -- een van de vier intersecties
                        local s1 
                        if direction.x == 0 then
                            s1 = -1
                        else
                            s1= -unitpos.x /direction.x
                        end
                        -- -unitpos.z / direction.z = s -- tweede
                        local s2 
                        if direction.z == 0 then
                            s2 = -1
                        else
                            s2= -unitpos.z /direction.z
                        end

                        local maxx = game.map.world_width
                        local maxz = game.map.world_height
                        local s3,s4
                        if direction.x == 0 then
                            s3 = -1
                        else
                            s3= (maxx - unitpos.x) /direction.x
                        end
                        if direction.z == 0 then
                            s4 = -1
                        else
                            s4= (maxz - unitpos.z) /direction.z
                        end
                        local positiveSs = {}
                        if s1 >= 0 then
                            table.insert(positiveSs, s1)
                        end
                        if s2 >= 0 then
                            table.insert(positiveSs, s2)
                        end
                        if s3 >= 0 then
                            table.insert(positiveSs, s3)
                        end
                        if s4 >= 0 then
                            table.insert(positiveSs, s4)
                        end
                        -- unitpos.x + s * direction.x = maxx
                        -- s*direction.x = maxx - unitspos.x
                        -- s = (maxx - unitpos.x) /direction.x --derde
                        -- s = (maxz - unitpos.z) /direction.z --vierde
                        -- neem de positieve twee en daarna het minimum voor de definitieve s
                        local s = math.huge
                        for _, si in ipairs(positiveSs) do
                            if si < s then
                                s = si
                            end
                        end
                        -- move naar unitpos + s * direction
                        local positiontomove = cp.vectorplus(unitpos, cp.scalarmul(s, direction))
                        unit:move(cp.floorxz(positiontomove))
                        table.insert(fleeingUnits, {unit=unit, destinationZone=positiontomove})
                    end
                    break
                end
            end
        end
    end
end


local function step()
    if firstStep then
        debugPrint("Hello world!")
        unit_limit = game.unit_limit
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
        lospermanent = mi.islospermanent()
        local targetx, targetz = computetargetcoordinates()
        local reachable = game.map:reachable({x=ownPlayerInfo.start_x, z=ownPlayerInfo.start_z}, {x=targetx, z=targetz}, ut.determinetankname())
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
        local buildlist = game.build_list(commander.type)
        debugPrint("printing commanders build list of " .. #buildlist .. "entries")
        for _, unitentry in ipairs(buildlist) do
            debugPrint(unitentry.unitname)
        end
        buildSolar(commander)
    end
    -- update danger zones
    -- danger zone is a coordinate and a radius
    -- if los permamnent its just around any enemy units that can shoot that it can see.
    updatedangerzones()
    mn.update()
    ifclosetodangermovetosafety()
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
            started_building_metal_producer = buildFloatingMetalMaker(builder) -- crashing bug function does not exist yet
        end
    end
    if not started_building_metal_producer then
        debugPrint("building solar bc energydifference is " .. energydifference())
        return buildGenericThingWithBuilder(builder, "ARMTIDE", "CORTIDE")
    end
    return started_building_metal_producer
end

local function distance_to_metal_spot(builder, spot)
    return cp.distsquared_in_cells(spot, cp.worldpostocellpos_respectsconvention(builder.position.x, builder.position.z))
end

local function determineDistanceForMetalExtractor(builder)
    local closest_spot = determineClosestMetalSpot(builder, ut.determinemetalextractorname(), metal_spots)
    if closest_spot == nil then
        return math.huge
    end
    return distance_to_metal_spot(builder, closest_spot)
end

local function determineDistanceForUnderwaterMetalExtractor(builder)
    local closest_spot = determineClosestMetalSpot(builder, ut.determineunderwatermetalextractorname(), underwater_metal_spots)
    if closest_spot == nil then
        return math.huge
    end
    return distance_to_metal_spot(builder, closest_spot)
end

local function determineDistanceForBuilding(builder, armbuildingname, corebuildingname) -- only for buildings placed according to the algo for generic base building
    local building_name = ut.determinename(armbuildingname, corebuildingname)
    local resultfromfind = findplaceforbuilding(builder, building_name, false, "XXX")
    if resultfromfind == nil then
        return math.maxinteger
    end
    return cp.distsquared_in_cells({cx=resultfromfind.placeInCellsX, cz=resultfromfind.placeInCellsZ}, cp.worldpostocellpos_respectsconvention(builder.position.x, builder.position.z))
end

local function determineDistanceForTidalGenerator(builder)
    return determineDistanceForBuilding(builder, "ARMTIDE", "CORTIDE")
end

local function determineDistanceForSolarCollector(builder)
    if game.mod.id == "taucp" then
        return determineDistanceForBuilding(builder, "AAISOLAR", "CAISOLAR")    
    end
    return determineDistanceForBuilding(builder, "ARMSOLAR", "CORSOLAR")    
end

local function buildLevel1LandOrWaterEco(builder)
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
        if distance_solar_collector < distance_tidal_gen then
            return buildSolar(builder)
        else
            return buildGenericThingWithBuilder(builder, ut.determinetidal)
        end
    end
    return started_building_metal_producer
end

local function keepFleeingIfIdleAndNotReachedDestination(unit)
    for index, fleeing in ipairs(fleeingUnits) do
        if fleeing.unit == unit then
            if cp.distsquared({x=unit.position.x:tonumber(), z=unit.position.z:tonumber()}, fleeing.destinationZone) > 1000 then
                unit:move(cp.floorxz(fleeing.destinationZone))
                return
            else
                table.remove(fleeingUnits, index)
            end
        end
    end
end

local function onComIdleAndEnergyBalanceUpdated()
    if not commander.alive then
        return
    end
    -- if fleeing, might turn idle if attacked, just keep fleeing
    keepFleeingIfIdleAndNotReachedDestination(commander)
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
    if not started_building and me:unit_count() <= 0.5*unit_limit and metaldifference() > 5 * ( 1 + amountOfVehiclePlants + amountOfShipyards) and energydifference() > 10 then
        if not non_land_map or amountOfVehiclePlants == 0 and amountOfShipyards >= 2 then
            started_building = buildVehiclePlant(commander)
        else
            started_building = buildShipyard(commander)
        end
    end
    if not started_building then
        if non_land_map then
            started_building = buildLevel1LandOrWaterEco(commander)
        else
            started_building = buildLevel1Econ(commander)
        end
    end
    if not started_building then
        brain.after(60, onComIdleAndEnergyBalanceUpdated) -- try again after a sec
    end
end

local function onConsIdleAndEnergyBalanceUpdated(con)
    if not con.alive then
        return
    end
    keepFleeingIfIdleAndNotReachedDestination(con)
    local started_building = false
    if targetPlayerComposition.combat_aircraft > amountOfAA and (me.metal > 10 and me.energy > 100 or metaldifference()>1 and energydifference()>2) then
        started_building = buildThingWithBuilder(con, ut.determinemissiletowername(), false)
        amountOfAA = amountOfAA + 1
    end
    local advVehiclePlantsmetaldifferencefactor = 5
    if non_land_map then
        advVehiclePlantsmetaldifferencefactor = 10
    end
    if not started_building and me:unit_count() < 0.5* unit_limit and (amountOfAdvVehiclePlants == 0 and metaldifference() > advVehiclePlantsmetaldifferencefactor * (1+amountOfAdvVehiclePlants+amountOfShipyards+amountOfAdvShipyards+amountOfVehiclePlants) and energydifference() > 10 or not non_land_map and me.metal:tonumber() > 600 and me.energy:tonumber() > 1200) then
        started_building = buildThingWithBuilder(con, ut.determineadvancedvehicleplantname(), true)
        if started_building then
            amountOfAdvVehiclePlants = amountOfAdvVehiclePlants + 1
        end
    end
    if not started_building then
        print("not building adv vehicle plant bc energydifference is " .. energydifference())
        print(" and metaldifference is " .. metaldifference())
        print(" and me.metal is " .. me.metal:tonumber())
        print(" and me.energy is " .. me.energy:tonumber())
        print(" and amountOfAdvVehiclePlants is " .. amountOfAdvVehiclePlants)
        started_building = buildLevel1Econ(con)
    end
    if not started_building then
        brain.after(60, function() onConsIdleAndEnergyBalanceUpdated(con) end) -- try again after a sec
    end
end

local function buildAdvShipyard(conship)
        local started_building = buildGenericThingWithBuilder(conship, "ARMASY", "CORASY", true, "ARMBATS")
        if started_building then
            amountOfAdvShipyards= amountOfAdvShipyards + 1
        end
        return started_building
end

local function onConShipIdleAndEnergyBalanceUpdated(conship)
    if not conship.alive then
        return
    end
    local buildlist = game.build_list(conship.type)
    debugPrint("printing construction ship build list of " .. #buildlist .. "entries")
    for _, unitentry in ipairs(buildlist) do
        debugPrint(unitentry.unitname)
    end

    keepFleeingIfIdleAndNotReachedDestination(conship)
    local started_building = false
    if (amountOfAA == 0 or targetPlayerComposition.combat_aircraft > amountOfAA) and (me.metal > 10 and me.energy > 100 or metaldifference()>1 and energydifference()>2) then
        --need at least one so we can retreat with cons units
        started_building = buildThingWithBuilder(conship, ut.determinefloatingmissiletowername(), false)
        if started_building then
            amountOfAA = amountOfAA + 1
        end
    end
    if not started_building and me:unit_count() < 0.5*unit_limit and
    (amountOfAdvShipyards == 0 or amountOfShipyards > 2*amountOfAdvShipyards ) and 
    ((metaldifference() > 5 and energydifference() > 10 or me.metal:tonumber() > 600) and me.energy:tonumber() > 1200 ) and modproperties.hasT2Naval() then
        started_building = buildAdvShipyard(conship)
    end
    if not started_building and metaldifference() > 4 and energydifference() > 10 and game.mod.id ~= "taucp" then
        started_building = buildShipyard(conship)
    end
    if not started_building then
        debugPrint("not building shipyard or adv shipyard bc energydifference is " .. energydifference())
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
        if me.metal_produced:tonumber() > 11 + 10*numComs and me:unit_count()<0.3*unit_limit then
            bu.buildThingWithFactory(vehicle_plant, bu.builderunittobuildgivenfactory(vehicle_plant, game.mod))
            numComs = numComs + 1
        elseif not non_land_map then
            if targetPlayerComposition.lighttanks > targetPlayerComposition.anti_swarm and targetPlayerComposition.lighttanks > targetPlayerComposition.mediumtanks then
                bu.buildAntiSwarm(vehicle_plant)
            elseif targetPlayerComposition.mediumtanks > targetPlayerComposition.lighttanks and targetPlayerComposition.mediumtanks > targetPlayerComposition.anti_swarm then
                bu.buildTank(vehicle_plant)
            else
                bu.buildMediumTank(vehicle_plant)
            end
        end
    else
        debugPrint("not building tank bc energydifference is " .. energydifference() .. " and metaldifference is " .. metaldifference() .. " and me.metal is " .. me.metal:tonumber() .. " and me.energy is " .. me.energy:tonumber())
        brain.after(300, function() onVehiclePlantIdleAndEnergyBalanceUpdated(vehicle_plant) end) -- wait a second to see if the energy balance changes before we build something
    end
end

local function onShipyardIdleAndEnergyBalanceUpdated(shipyard)
    if(shipyard.alive == false) then
        return
    end
    if amountOfShipyards <= 2 and lospermanent then
        bu.buildThingWithFactory(shipyard, ut.determinetypename(bu.unitroletobuildGivenfactory(targetPlayerComposition, shipyard, game.mod)))
        --buildscoutships(shipyard) -- cant really afford to have shipyards idle at all if they can see everything because you can get overwhelmed very easily. one vs two scouts can mean game over.
    elseif metaldifference() > 5 and energydifference() > 10 or me.metal:tonumber() > 300 and me.energy:tonumber() > 600 then
        if me:unit_count() < 0.3*unit_limit and metaldifference() > 11 + 12*numConships then
            bu.buildThingWithFactory(shipyard, bu.builderunittobuildgivenfactory(shipyard, game.mod))
            numConships = numConships + 1
        else
            bu.buildThingWithFactory(shipyard, ut.determinetypename(bu.unitroletobuildGivenfactory(targetPlayerComposition, shipyard, game.mod)))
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
        if me:unit_count() < 0.5*unit_limit and me.metal_produced:tonumber() > 11 + 10*numAdvConsSubs  then
            bu.buildThingWithFactory(shipyard, ut.determineadvancedconstructionshipname())
            numAdvConsSubs = numAdvConsSubs + 1
        else
            if numCruisers < 3*numBattleships + numMissileships then
                bu.buildThingWithFactory(shipyard, ut.determinedestroyername())
                numCruisers = numCruisers + 1
            elseif numMissileships < 2 * numBattleships  then
                bu.buildThingWithFactory(shipyard, ut.determinemissileshipname())
            else
                bu.buildThingWithFactory(shipyard, ut.determinebattleshipname())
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
        if me:unit_count() < 0.5*unit_limit and (not non_land_map and me.metal_produced:tonumber() > 25 + 10*numAdvCons or non_land_map and metaldifference() > 20+10*numAdvCons ) then
            buildAdvancedCons(vehicle_plant)
        elseif not non_land_map then
            buildThingWithAdvancedVehiclePlant(vehicle_plant,"ARMLATNK", "CORGOL")
        else
            buildThingWithAdvancedVehiclePlant(vehicle_plant, "ARMCROC", "CORSEAL")
        end
    else
        debugPrint("not building lvl 2 unit bc energydifference is " .. energydifference() .. " and metaldifference is " .. metaldifference() .. " and me.metal is " .. me.metal:tonumber() .. " and me.energy is " .. me.energy:tonumber())
        brain.after(300, function() onAdvancedVehiclePlantIdleAndEnergyBalanceUpdated(vehicle_plant) end) -- wait a second to see if the energy balance changes before we build something
    end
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

    if unit.type.unitname == ut.determinevehicleplantname() then
        brain.after(60, function() onVehiclePlantIdleAndEnergyBalanceUpdated(unit) end) -- wait a second to see if the energy balance changes before we build something
    end
    if unit.type.unitname == ut.determineadvancedvehicleplantname() then
        brain.after(60, function() onAdvancedVehiclePlantIdleAndEnergyBalanceUpdated(unit) end) -- wait a second to see if the energy balance changes before we build something
    end

    if unit.type.unitname == ut.determineshipyardname() then
        brain.after(60, function() onShipyardIdleAndEnergyBalanceUpdated(unit) end) -- wait a second to see if the energy balance changes before we build something
    end

    if unit.type.unitname == ut.determineadvancedshipyardname() then
        brain.after(60, function() onAdvShipyardIdleAndEnergyBalanceUpdated(unit) end) -- wait a second to see if the energy balance changes before we build something
    end

    if builder ~= nil and builder.alive and (builder.type.unitname == ut.determinevehicleplantname()) then
        brain.after(60, function() onVehiclePlantIdleAndEnergyBalanceUpdated(builder) end) -- wait a second to see if the energy balance changes before we build something
    end

    if builder ~= nil and builder.alive and (builder.type.unitname == ut.determineadvancedvehicleplantname()) then
        brain.after(60, function() onAdvancedVehiclePlantIdleAndEnergyBalanceUpdated(builder) end) -- wait a second to see if the energy balance changes before we build something
    end

    if builder ~= nil and builder.alive and (builder.type.unitname == ut.determineshipyardname()) then
        brain.after(60, function() onShipyardIdleAndEnergyBalanceUpdated(builder) end) -- wait a second to see if the energy balance changes before we build something
    end

    if builder ~= nil and builder.alive and (builder.type.unitname == ut.determineadvancedshipyardname()) then
        brain.after(60, function() onAdvShipyardIdleAndEnergyBalanceUpdated(builder) end) -- wait a second to see if the energy balance changes before we build something
    end

    if ut.isOneOutOfTwoTypes(unit, "ARMRL", "CORRL") or ut.isOneOutOfTwoTypes(unit, "ARMFRT", "CORFRT") then
        table.insert(defensiveZones, {x=unit.position.x:tonumber(), z=unit.position.z:tonumber(), range=getweaponrange(unit.type.weapon1), unit=unit})
    end

    if ut.isgroundcombatunit(unit) or ut.isnavalcombatunit(unit) then
        tanks = tanks + 1
        local attackunits = {}
        for _, tank in ipairs(me:units()) do
            if (ut.isgroundcombatunit(tank) or ut.isnavalcombatunit(tank)) and tank.finished then
                table.insert(attackunits, tank)
            end
        end
        if #attackunits > initial_attack_wave_size * wavefactor then
            wavefactor = wavefactor * 1.3
            target(attackunits)
        end
        if me:unit_count() > 0.9*unit_limit then
            target(attackunits)
        end
    end
end


-- kind is "weapon", "paralyze", "heal" or "environment".
function hooks.onUnitDamaged(unit, attacker, amount, kind)
end

-- Also fires for allies' deaths and seen enemies' deaths.
function hooks.onUnitDestroyed(unit, killer, wreck)
    local indextoremove = -1
    for i, defensiveZone in ipairs(defensiveZones) do
        if defensiveZone.unit == unit then
            -- remove from defensiveZones
            indextoremove = i
        end
    end
    if indextoremove ~= -1 then
        table.remove(defensiveZones, indextoremove)
    end
    for index, fleeing in ipairs(fleeingUnits) do
        if unit == fleeing.unit then
            table.remove(fleeingUnits, index)
        end
    end
    for index, dangerZone in ipairs(dangerZones) do
        if unit == dangerZone.unit then
            table.remove(dangerZones, index)
        end
    end
    mn.updateunitdestroyed(unit)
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
    if unit.type.unitname == ut.determineConstructionVehicleName() then
        brain.after(60, function() onConsIdleAndEnergyBalanceUpdated(unit) end) -- wait a second to see if the energy balance changes before we build something
    end
    if unit.type.unitname == ut.determineconstructionshipname() or unit.type.unitname == ut.determineConstructionSubmarineNames() then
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
        if li.isOneOutOfList(unit.type.unitname, ut.determinelighttanknames()) then
            targetPlayerComposition.lighttanks = targetPlayerComposition.lighttanks + 1
        elseif li.isOneOutOfList(unit.type.unitname, {"ARMWAR", "CORLEVLR"}) then
            targetPlayerComposition.anti_swarm = targetPlayerComposition.anti_swarm + 1
        elseif li.isOneOutOfList(unit.type.unitname, ut.determinetanknames()) then
            targetPlayerComposition.mediumtanks = targetPlayerComposition.mediumtanks + 1
        elseif ut.iscombataircraft(unit) then
            targetPlayerComposition.combat_aircraft = targetPlayerComposition.combat_aircraft + 1
        end
        targetPlayerCompositionByUnitType[unit.type.unitname] = (targetPlayerCompositionByUnitType[unit.type.unitname] or 0) + 1
    end
end

function hooks.onUnitLost(unit)
    if unit.owner == targetPlayerInfo.player then
        targetPlayerCompositionByUnitType[unit.type.unitname] = targetPlayerCompositionByUnitType[unit.type.unitname] - 1
    end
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
