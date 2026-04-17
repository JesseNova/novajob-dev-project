local QBCore = exports['qb-core']:GetCoreObject()

local chosenLoc, chosenNumber, previousLocation
local alreadyPressed = false
local onJob = false
local insideZone = false
local highway_zone
local destinationBlip
local count = 0

local x, y, z

local markerType = 0
local markerScale = vector3(0.5, 0.5, 0.5)
local markerColor = {
    r = 0,
    g = 255,
    b = 0,
    a = 150
}


local playerPed = PlayerPedId()


local function createMapBlip(x, y, z, blipNum, string)
    destinationBlip = AddBlipForCoord(x, y, z)

    SetBlipSprite(destinationBlip, blipNum or 1)

    SetBlipColour(destinationBlip, 2)
    SetBlipScale(destinationBlip, 0.8)
    SetBlipAsShortRange(destinationBlip, false)

    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(string or "[Job] HWY Cleaning Location")
    EndTextCommandSetBlipName(destinationBlip)
end

local function startScenario()
    TaskStartScenarioInPlace(PlayerPedId(), 'WORLD_HUMAN_BUM_WASH', 0, true)
end

local function stopScenario()
    ClearPedTasks(PlayerPedId())
end

RegisterNetEvent("novajob:startJob", function(locationStr, coords, jobCar, netID)
    x, y, z = table.unpack(coords)
    QBCore.Functions.Notify("You obtained a new Route, Go to The Waypoint / Marker", "success")
    onJob = true
    previousLocation = locationStr
    netID = NetworkGetEntityFromNetworkId(netID)
    print(netID.. ' NET ID')

    local waypointCoords = vector3(x, y, z)    
    Citizen.CreateThread(function()
        while true do
            Citizen.Wait(1000) 

            local playerPed = PlayerPedId()

           
            if IsPedInAnyVehicle(playerPed, false) then
                local vehicle = GetVehiclePedIsIn(playerPed, false)

                print("This is vehicle " .. vehicle)
                
                if vehicle == netID then
                   
                    createMapBlip(x, y, z)
                    SetNewWaypoint(waypointCoords.x, waypointCoords.y)


                    
                    while IsPedInAnyVehicle(playerPed, false) do
                        Citizen.Wait(500)
                    end
                end
            end
        end
    end)

    if highway_zone then
        highway_zone:destroy()
        highway_zone = nil
    end

    highway_zone = BoxZone:Create(vector3(x, y, z), 3.0, 3.0, {
        name = "highway_zone",
        offset = { 0.0, 0.0, 0.0 },
        scale = { Config.CollectSize.x, Config.CollectSize.y, Config.CollectSize.z },
        minZ = z - 2,
        maxZ = z + 3,
        debugPoly = false
    })

    highway_zone:onPointInOut(PolyZone.getPlayerPosition, function(isInside)
        if isInside then
            QBCore.Functions.Notify("Your now in the zone! Careful!", "success")
        else
            QBCore.Functions.Notify("Left the zone", "error")
        end
        insideZone = isInside
        print(isInside and "Entered Zone" or "Left Zone")
    end)
end)

RegisterNetEvent('novajob:notify', function(text, type)
    QBCore.Functions.Notify(text, type)
end)

RegisterNetEvent('novajob:SetVehicle', function(plate, coords)
    print(plate)
    TriggerServerEvent('qb-vehiclekeys:server:AcquireVehicleKeys', plate)

    if coords then
        local x, y, z, h = table.unpack(coords)
        createMapBlip(x, y, z, 616, "[Job] HWY Vehicle")
        SetNewWaypoint(x, y)
        QBCore.Functions.Notify("Obtain your vehicle! Waypoint set.", "success")
        TriggerServerEvent('novajob:newJob', false)
    end
end)

RegisterNetEvent("novajob:jobCanceled", function(value)
    if not value then
        QBCore.Functions.Notify("You canceled your job.", "error")

        if highway_zone then
            highway_zone:destroy()
            highway_zone = nil
        end

        if insideZone then
            stopScenario()
            insideZone = false
            alreadyPressed = false
        end

        if destinationBlip then
            RemoveBlip(destinationBlip)
        end
        DeleteWaypointsFromThisPlayer()

        onJob = false
    end
end)



RegisterNetEvent('novajob:GetVehicle', function(coords)
    if coords then
        local x, y, z = table.unpack(coords)
        createMapBlip(x, y, z)
        SetNewWaypoint(x, y)
        QBCore.Functions.Notify("Obtain your vehicle! Waypoint set.", "success")
    end
end)


Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)

        if onJob then
            DrawMarker(markerType, x, y, z + 2, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, markerScale.x, markerScale.y,
                markerScale.z, markerColor.r, markerColor.g, markerColor.b, markerColor.a, false, true, 2, nil, nil,
                false)
        end

        if insideZone and not alreadyPressed then
            if IsControlJustPressed(0, 38) and not IsPedInAnyVehicle(playerPed, false) then
                alreadyPressed = true
                startScenario()
                Citizen.Wait(Config.CollectDuration * 1000)

                if highway_zone then
                    highway_zone:destroy()
                    highway_zone = nil
                end

                if destinationBlip then
                    RemoveBlip(destinationBlip)
                end

                TriggerServerEvent('reward-highway-job')

                stopScenario()
                TriggerServerEvent('novajob:newJob', true)

                TriggerServerEvent('hud:server:GainStress', math.random(1, 3))
                count = count + 1

                insideZone = false
                alreadyPressed = false
                Citizen.Wait(500)
                QBCore.Functions.Notify("You have in total cleaned  " .. count .. " Garbage from the highway!",
                    "success", 5000)
            end
        end
    end
end)

CreateThread(function()
    for _, pedInfo in pairs(Config.Peds) do
        RequestModel(pedInfo.model)
        while not HasModelLoaded(pedInfo.model) do
            Wait(10)
        end

        local ped = CreatePed(0, pedInfo.model, pedInfo.coords.x, pedInfo.coords.y, pedInfo.coords.z - 1,
            pedInfo.coords.w, false, false)
        FreezeEntityPosition(ped, true)
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)

        exports['qb-target']:AddTargetEntity(ped, {
            options = { {
                type = "server",
                event = pedInfo.event,
                icon = pedInfo.icon or "fas fa-user",
                label = pedInfo.label or "Talk",
                job = pedInfo.job or nil
            } },
            distance = pedInfo.distance or 2.0
        })
    end
end)

-- Cleanup :)
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        if highway_zone then
            highway_zone:destroy()
        end
        if destinationBlip then
            RemoveBlip(destinationBlip)
        end
        if onJob then
            stopScenario()
            count = 0
        end
    end
end)
