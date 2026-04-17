local QBCore = exports['qb-core']:GetCoreObject()


local tablet = false
local tabletDict = "amb@code_human_in_bus_passenger_idles@female@tablet@base"
local tabletAnim = "base"
local tabletProp = "prop_cs_tablet"
local tabletBone = 60309
local tabletOffset = vector3(0.03, 0.002, -0.0)
local tabletRot = vector3(10.0, 160.0, 0.0)

-- Reminder / Credit to Frazzle for Snippet to save time on Anim
function ToggleTablet(toggle)
    if toggle and not tablet then
        tablet = true

        Citizen.CreateThread(function()
            RequestAnimDict(tabletDict)

            while not HasAnimDictLoaded(tabletDict) do
                Citizen.Wait(150)
            end

            RequestModel(tabletProp)

            while not HasModelLoaded(tabletProp) do
                Citizen.Wait(150)
            end

            local playerPed = PlayerPedId()
            local tabletObj = CreateObject(tabletProp, 0.0, 0.0, 0.0, true, true, false)
            local tabletBoneIndex = GetPedBoneIndex(playerPed, tabletBone)

            SetCurrentPedWeapon(playerPed, 'weapon_unarmed', true)
            AttachEntityToEntity(tabletObj, playerPed, tabletBoneIndex, tabletOffset.x, tabletOffset.y, tabletOffset.z,
                tabletRot.x, tabletRot.y, tabletRot.z, true, false, false, false, 2, true)
            SetModelAsNoLongerNeeded(tabletProp)

            while tablet do
                Citizen.Wait(100)
                playerPed = PlayerPedId()

                if not IsEntityPlayingAnim(playerPed, tabletDict, tabletAnim, 3) then
                    TaskPlayAnim(playerPed, tabletDict, tabletAnim, 3.0, 3.0, -1, 49, 0, 0, 0, 0)
                end
            end

            ClearPedSecondaryTask(playerPed)

            Citizen.Wait(450)

            DetachEntity(tabletObj, true, false)
            DeleteEntity(tabletObj)
        end)
    elseif not toggle and tablet then
        tablet = false
    end
end

RegisterNetEvent('novajob-openTablet', function()
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = "opentablet"
    })
    ToggleTablet(not tablet)
end)

RegisterNUICallback("closeTablet", function(data, cb)
    SetNuiFocus(false, false)
    cb({})
    ToggleTablet()
end)

RegisterNUICallback("buttonClick", function(data, cb)
    if data.action == "startJob" then
        TriggerServerEvent("novajob:startJobProcess", false)
    end
    cb("ok")
end)

RegisterNUICallback("buttonClick", function(data, cb)
    print(data.action)
    if data.action == "stopJob" then
        TriggerServerEvent("novajob:stopJob")
    end
    cb("ok")
end)



RegisterNetEvent('novajob:receiveXP', function(jobType, xp)
    print(("You have %s XP in %s job."):format(xp, jobType))
end)


RegisterNetEvent("novajob:triggerRequestXP", function(jobType)
    TriggerServerEvent("novajob:requestXP", jobType)
end)


AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then

    end
end)
