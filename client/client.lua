local spawnedProps = {}

local sessionToken = nil
local sessionActive = false

function generateSessionToken()
    local charset = {}
    for i = 48, 57 do table.insert(charset, string.char(i)) end
    for i = 65, 90 do table.insert(charset, string.char(i)) end
    for i = 97, 122 do table.insert(charset, string.char(i)) end
    math.randomseed(GetGameTimer())
    local token = ""
    for i = 1, 12 do
        token = token .. charset[math.random(1, #charset)]
    end
    return token
end

RegisterNetEvent('knox_policeitems:client:setSessionToken', function(newToken)
    sessionToken = newToken
end)

function startPoliceItemsSession()
    if not sessionActive then
        sessionToken = generateSessionToken()
        TriggerServerEvent('knox_policeitems:server:startSession', sessionToken)
        sessionActive = true
    end
end

function endPoliceItemsSession()
    if sessionActive then
        TriggerServerEvent('knox_policeitems:server:endSession')
        sessionActive = false
        sessionToken = nil
    end
end

local function loadModel(model)
    local modelHash = joaat(model)
    if not HasModelLoaded(modelHash) then
        RequestModel(modelHash)
        while not HasModelLoaded(modelHash) do
            Wait(10)
        end
    end
    return modelHash
end

local function getPositionInFrontOfPlayer(distance)
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    local rad = math.rad(heading)
    local forwardX = math.sin(rad) * -1.0
    local forwardY = math.cos(rad) * 1.0
    return vector3(coords.x + forwardX * distance, coords.y + forwardY * distance, coords.z - 0.9)
end

local function spawnProp(itemData)
    local ped = PlayerPedId()
    local modelHash = loadModel(itemData.prop)
    local coords = getPositionInFrontOfPlayer(2.0)
    local heading = GetEntityHeading(ped)
    
    local prop = CreateObject(modelHash, coords.x, coords.y, coords.z, true, true, true)
    SetEntityHeading(prop, heading)
    PlaceObjectOnGroundProperly(prop)
    FreezeEntityPosition(prop, true)
    SetEntityCollision(prop, true, true)
    
    local propId = #spawnedProps + 1
    spawnedProps[propId] = {
        entity = prop,
        item = itemData.item,
        label = itemData.label,
        isSpikestrips = itemData.item == 'spikestrips',
        lastHitVehicles = {}
    }
    
    exports.ox_target:addLocalEntity(prop, {
        {
            name = 'pickup_' .. propId,
            label = 'Take',
            icon = 'fas fa-hand',
            onSelect = function()
                local propData = spawnedProps[propId]
                if not propData then return end
                
                lib.requestAnimDict('pickup_object')
                local success = lib.progressBar({
                    duration = 2000,
                    label = 'You take ' .. propData.label .. '...',
                    useWhileDead = false,
                    canCancel = false,
                    disable = {
                        car = true,
                        move = true,
                        combat = true
                    },
                    anim = {
                        dict = 'pickup_object',
                        clip = 'pickup_low'
                    }
                })
                
                if success then
                    if DoesEntityExist(propData.entity) then
                        DeleteEntity(propData.entity)
                    end
                    exports.ox_target:removeLocalEntity(propData.entity)
                    spawnedProps[propId] = nil
                    
                    TriggerServerEvent('knox_policeitems:returnItem', propData.item, sessionToken)
                end
            end
        }
    })
    
    SetModelAsNoLongerNeeded(modelHash)
end

AddEventHandler('ox_inventory:usedItem', function(itemName, slot, metadata)
    for _, itemData in ipairs(Config.PoliceItems) do
        if itemData.item == itemName then
            startPoliceItemsSession()
            lib.requestAnimDict('pickup_object')
            local success = lib.progressBar({
                duration = 3000,
                label = itemData.progressBar,
                useWhileDead = false,
                canCancel = false,
                disable = {
                    car = true,
                    move = true,
                    combat = true
                },
                anim = {
                    dict = 'pickup_object',
                    clip = 'pickup_low'
                }
            })
            
            if success then
                spawnProp(itemData)
            end
            
            break
        end
    end
end)

CreateThread(function()
    while true do
        Wait(100)
        for propId, propData in pairs(spawnedProps) do
            if propData.isSpikestrips and DoesEntityExist(propData.entity) then
                local propCoords = GetEntityCoords(propData.entity)
                local vehicles = GetGamePool('CVehicle')
                
                for _, vehicle in ipairs(vehicles) do
                    if DoesEntityExist(vehicle) and IsEntityAVehicle(vehicle) then
                        local vehicleCoords = GetEntityCoords(vehicle)
                        local distance = #(propCoords - vehicleCoords)
                        local vehicleSpeed = GetEntitySpeed(vehicle)
                        local vehicleNetId = NetworkGetNetworkIdFromEntity(vehicle)
                        local lastHitTime = propData.lastHitVehicles[vehicleNetId] or 0
                        local currentTime = GetGameTimer()
                        
                        if distance < 2.5 and vehicleSpeed > 0.5 and (currentTime - lastHitTime) > 1000 then
                            SetVehicleTyreBurst(vehicle, 0, true, 1000.0)
                            SetVehicleTyreBurst(vehicle, 1, true, 1000.0)
                            SetVehicleTyreBurst(vehicle, 2, true, 1000.0)
                            SetVehicleTyreBurst(vehicle, 3, true, 1000.0)
                            SetVehicleTyreBurst(vehicle, 4, true, 1000.0)
                            SetVehicleTyreBurst(vehicle, 5, true, 1000.0)
                            SetVehicleTyreBurst(vehicle, 6, true, 1000.0)
                            SetVehicleTyreBurst(vehicle, 7, true, 1000.0)
                            
                            PlaySoundFromCoord(-1, "Tyre_Burst", vehicleCoords.x, vehicleCoords.y, vehicleCoords.z, "CAR_STUNT_SOUNDSET", false, 20.0, false)
                            
                            propData.lastHitVehicles[vehicleNetId] = currentTime
                        end
                    end
                end
            end
        end
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        endPoliceItemsSession()
        for _, propData in pairs(spawnedProps) do
            if DoesEntityExist(propData.entity) then
                exports.ox_target:removeLocalEntity(propData.entity)
                DeleteEntity(propData.entity)
            end
        end
        spawnedProps = {}
    end
end)