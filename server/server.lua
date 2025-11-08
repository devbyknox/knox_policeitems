ESX = exports["es_extended"]:getSharedObject()

local sessionTokens = {}

function generateSessionToken()
    local charset = {}
    for i = 48, 57 do table.insert(charset, string.char(i)) end
    for i = 65, 90 do table.insert(charset, string.char(i)) end
    for i = 97, 122 do table.insert(charset, string.char(i)) end
    math.randomseed(os.time() + math.random(100000))
    local token = ""
    for i = 1, 12 do
        token = token .. charset[math.random(1, #charset)]
    end
    return token
end

RegisterNetEvent('knox_policeitems:server:startSession', function(token)
    local _source = source
    sessionTokens[_source] = token
end)

RegisterNetEvent('knox_policeitems:server:endSession', function()
    local _source = source
    sessionTokens[_source] = nil
end)

RegisterNetEvent('knox_policeitems:returnItem', function(itemName, token)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if not sessionTokens[_source] or sessionTokens[_source] ~= token then
        DropPlayer(_source, "Good try, try it next time.")
        return
    end
    
    local newToken = generateSessionToken()
    sessionTokens[_source] = newToken
    TriggerClientEvent('knox_policeitems:client:setSessionToken', _source, newToken)
    
    if xPlayer then
        exports.ox_inventory:AddItem(_source, itemName, 1)
    end
end)