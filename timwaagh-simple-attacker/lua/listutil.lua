local moduletable = {}

--should put any remaining elements into the last list
--makes amount amount of lists and divides the list among them
function moduletable.splitlists(list, amount)
    if amount == 0 then
        return {}
    end
    local listoflists = {}
    if #list < amount then
        for i = 1, i == amount do
            local listi = {}
            if i < #list then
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

return moduletable