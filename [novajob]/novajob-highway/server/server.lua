local QBCore = exports['qb-core']:GetCoreObject()

local itemName = 'job_tablet'
local itemString = "Job Tablet"
local amount = 1

-------------------------------------------------------------------------------
-------------------------------------------------------------------------------
-------------------------------------------------------------------------------

local QBCore = exports['qb-core']:GetCoreObject()

local activeJobs = {}

local function parseCoords(str)
    local x, y, z = str:match("([^,]+),%s*([^,]+),%s*([^,]+)")
    return tonumber(x), tonumber(y), tonumber(z)
end

local function parseCoordsCar(str)
    local x, y, z, h = str:match("([^,]+),%s*([^,]+),%s*([^,]+),%s*([^,]+)")
    return tonumber(x), tonumber(y), tonumber(z), tonumber(h)
end

local function getRandomLocation(prev, tier)
    local chosen, coords
    repeat
        local index = math.random(1, #Config.Locations["Zone" .. tier])
        chosen = Config.Locations["Zone" .. tier][index]
    until chosen ~= prev

    coords = { parseCoords(chosen) }
    return chosen, coords
end

local function getRandomcarSpawn()
    local chosen, coords

    local index = math.random(1, #Config.VehLocation)
    chosen = Config.VehLocation[index]
    coords = { parseCoordsCar(chosen) }
    return coords
end




local function deleteVeh(veh, src)
    if veh then
        if src then
            if activeJobs[src] and activeJobs[src].Car then
                DeleteEntity(veh)
                activeJobs[src].Car = nil
                activeJobs[src].CarPlate = nil
            end
        end
    end
end



local currentCar = nil
RegisterNetEvent('novajob:startJobProcess', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)

    if not activeJobs[src] then
        activeJobs[src] = {}
    end


    if activeJobs[src] and activeJobs[src].StartedJob == true then
        return
    else
        local carCoords = getRandomcarSpawn()
        local x, y, z, h = table.unpack(carCoords)
        activeJobs[src].StartedJob = true

        activeJobs[src].Car = QBCore.Functions.CreateVehicle(source, Config.JobVehicle, "automobile", vector3(x, y, z))
        print("Create Car")
        while not activeJobs[src].Car do

            Wait(0)

        end

        activeJobs[src].CarNetID = NetworkGetNetworkIdFromEntity(activeJobs[src].Car)
        SetEntityHeading(activeJobs[src].Car, h)

        local numPlate = math.random(1, 999)
        activeJobs[src].CarPlate = Config.PlateString .. numPlate

        SetVehicleNumberPlateText(
            activeJobs[src].Car,
            activeJobs[src].CarPlate
        )




        currentCar = activeJobs[src].Car
        print(activeJobs[src].Car)


        TriggerClientEvent('novajob:SetVehicle', src, activeJobs[src].CarPlate, carCoords)
    end
end)

RegisterNetEvent('novajob:ClearJob', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)

    if activeJobs and activeJobs[src] then
        if activeJobs[src].Car then
            deleteVeh(activeJobs[src].Car, src)
        end


        activeJobs[src] = {}
    end

    TriggerClientEvent('novajob:jobCanceled', src)
end)


RegisterNetEvent('novajob:newJob', function(nextJob)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)

    if not Player then
        return
    end

    print(nextJob)
    if not nextJob then
        if activeJobs[src] and activeJobs[src].onJob == true then
            TriggerClientEvent("novajob:notify", src, "Already on Job", "error")
            return
        end
    end


    local previous = activeJobs[src] and activeJobs[src].lastLocation or nil
    local chosenLoc, coords = getRandomLocation(previous, 2)

    if not activeJobs[src] then
        activeJobs[src] = {}
    end
    activeJobs[src].lastLocation = chosenLoc

    print(chosenLoc .. " selected as new location")


    TriggerClientEvent("novajob:startJob", src, chosenLoc, coords, currentCar, activeJobs[src].CarNetID)
    activeJobs[src].onJob = true
end)

RegisterNetEvent('novajob:stopJob', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)

    if not Player then
        return
    end

    if activeJobs and activeJobs[src] then
        if activeJobs[src].onJob == true then
            activeJobs[src].onJob = false
            TriggerClientEvent('novajob:jobCanceled', src, activeJobs[src].onJob)
        elseif activeJobs[src].StartedJob == true then
            activeJobs[src].StartedJob = false
            TriggerClientEvent('novajob:jobCanceled', src, activeJobs[src].StartedJob)
        end


        if activeJobs[src].Car then
            print('tried')
            deleteVeh(activeJobs[src].Car, src)
        end


        activeJobs[src] = {}
    end
end)

AddEventHandler("playerDropped", function()
    activeJobs[source] = nil
end)

print([[
╭────────────────────────────────────────────╮
│                                            │
│         📱 NovaJobs Highway Job            |
│                                            │
│     🚀 Status: Started Successfully        │
│     📦 Modules: Loaded Successfully        │
│                                            │
│                                            │
╰────────────────────────────────────────────╯
]])
