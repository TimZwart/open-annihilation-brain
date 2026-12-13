local moduletable = {}

--should put any remaining elements into the last list
--makes amount amount of lists and divides the list among them
function moduletable.splitlists(list, amount)
    if amount == 0 then
        return {}
    end
    local listoflists = {}
    if #list < amount then
        for i = 1, amount do
            local listi = {}
            if i <= #list then
                table.insert(listi, list[i])
            end
            table.insert(listoflists, listi)
        end
        return listoflists
    end
    for i, elem in ipairs(list) do
        local listnumbertoaddto = (i-1) // ( #list//amount ) + 1
        listnumbertoaddto = math.min(amount, listnumbertoaddto)
        if #listoflists < listnumbertoaddto then
            table.insert(listoflists, {})
        end
        table.insert(listoflists[listnumbertoaddto], elem)
    end
    return listoflists
end

function moduletable.flatten(list) -- order not guaranteed
    local flattened = {}
    for _, elem in pairs(list) do
        if type(elem) == "table" then
            local innerflattened = moduletable.flatten(elem)
            for _, subelem in ipairs(innerflattened) do
                table.insert(flattened, subelem)
            end
        else
            table.insert(flattened, elem)
        end
    end
    return flattened
end
function moduletable.isOneOutOfList(elem, theList)
    if elem == nil then
        return nil -- this should not happen, returning nil so it crashes soon
    end
    for i=1,#theList do -- prevents cutting the loop short when a nil is encountered
        local ithElem = theList[i]
        if elem == ithElem then
            return true
        end
    end
    return false
end

return moduletable