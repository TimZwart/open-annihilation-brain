local moduletable = {}

moduletable.mental_notebook = {}

local function updateentry(entry)
    if not entry.unit.position then
        entry.lastseen = me.tick 
        entry.lastknownposition = entry.unit.position
    end
end

function moduletable.update ()
    for _, unit in ipairs(me.seen) do
        if unit.type ~= nil then -- some times something is still in seen but already we cant see it anymore because the engine is ahead of lua, in that case unit.type and some other fields will be nil
            local isinnotebook = false
            for _, entry in ipairs(moduletable.mental_notebook) do
                if entry.unit == unit then
                    isinnotebook = true
                    updateentry(entry)
                    break
                end
            end
            if not isinnotebook then
                table.insert(moduletable.mental_notebook, {unit=unit, owner=unit.owner, typename=unit.type.name, lastknownposition=unit.position, lastseen=me.tick})
            end
        end
    end
end

function moduletable.updateunitdestroyed(unit)
    for i, entry in ipairs(moduletable.mental_notebook) do
        if entry.unit == unit then
            table.remove(moduletable.mental_notebook, i)
        end
    end
end

return moduletable