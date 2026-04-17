local QBCore = exports['qb-core']:GetCoreObject()

local itemName = 'job_tablet'
local itemString = "Job Tablet"
local amount = 1

local NovaJob = {}

function NovaJob.SaveData(citizenid, jobData)
    MySQL.query('INSERT INTO novajobs (citizenid, garbage_xp, garbage_collects, janitor_xp) VALUES (?, ?, ?, ?) ' ..
                    'ON DUPLICATE KEY UPDATE garbage_xp = ?, garbage_collects = ?, janitor_xp = ?',
        {citizenid, jobData.garbageXP or 0, jobData.garbageCollects or 0, jobData.janitorXP or 0})
end

function NovaJob.GetData(citizenid, callback)
    MySQL.single('SELECT * FROM novajobs WHERE citizenid = ?', {citizenid}, function(result)
        if result then
            callback(result)
        else
            callback({
                garbage_xp = 0,
                garbage_collects = 0,
                janitor_xp = 0
            })
        end
    end)
end

exports('SaveData', NovaJob.SaveData)
exports('GetData', NovaJob.GetData)

-------------------------------------------------------------------------------
-------------------------------------------------------------------------------
-------------------------------------------------------------------------------

RegisterNetEvent('novajob-GiveTablet', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)

    if QBCore.Functions.HasItem(source, itemName) then
        TriggerClientEvent('QBCore:Notify', src, 'It seems you already have a ' .. itemString, 'error')
    else

        Player.Functions.AddItem(itemName, amount)

        TriggerClientEvent('QBCore:Notify', src, 'You received ' .. amount .. ' ' .. itemString .. '(s)', 'success')

    end

end)

-------------------------------------------------------------------------------
-------------------------------------------------------------------------------
-------------------------------------------------------------------------------

QBCore.Functions.CreateUseableItem('job_tablet', function(source, item)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player.Functions.GetItemByName(item.name) then
        return
    end

    exports['qb-inventory']:CloseInventory(source)
    TriggerClientEvent('novajob-openTablet', -1)
end)

-------------------------------------------------------------------------------
-------------------------------------------------------------------------------
-------------------------------------------------------------------------------


function LoadJobXP(citizenid, jobType, cb)
    local column = jobType:lower() .. "_xp"
    local query = "SELECT " .. column .. " FROM novajob WHERE citizenid = ?"

    exports.oxmysql:scalar(query, { citizenid }, function(result)
        cb(tonumber(result) or 0)
    end)
end


function SaveJobXP(citizenid, jobType, xp)
    local column = jobType:lower() .. "_xp"

    local query = [[
        INSERT INTO novajob (citizenid, ]] .. column .. [[)
        VALUES (?, ?)
        ON DUPLICATE KEY UPDATE ]] .. column .. [[ = ?
    ]]

    exports.oxmysql:execute(query, { citizenid, xp, xp }, function(rowsChanged)
        print(("[NovaJob] Saved %s XP for %s"):format(jobType, citizenid))
    end)
end


RegisterNetEvent("novajob:requestXP", function(jobType)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    local citizenid = Player.PlayerData.citizenid

    LoadJobXP(citizenid, jobType, function(xp)
        TriggerClientEvent("novajob:receiveXP", src, jobType, xp)
    end)
end)


QBCore.Commands.Add("getxp", "Get Job XP", {
    { name = "job", help = "Job type (e.g., garbage, janitor)" }
}, true, function(source, args)
    local jobType = args[1]
    TriggerClientEvent("novajob:triggerRequestXP", source, jobType)
end, "user")


-------------------------------------------------------------------------------
-------------------------------------------------------------------------------
-------------------------------------------------------------------------------


AddEventHandler("playerDropped", function()
    activeJobs[source] = nil
end)

print([[
╭────────────────────────────────────────────╮
│                                            │
│         📱 NovaJobs Tablet System          │
│                                            │
│     🚀 Status: Started Successfully        │
│     📦 Modules Loaded Successfully         │
│                                            │
│     💾 Data Saving via MySQL               │
│                                            │
╰────────────────────────────────────────────╯
]])
