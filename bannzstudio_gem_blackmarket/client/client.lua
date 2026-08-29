local ESX = exports['es_extended']:getSharedObject()

local ped = nil
local menuOpen = false

local function notify(msg)
    if ESX.ShowNotification then
        ESX.ShowNotification(msg)
    else
        TriggerEvent('chat:addMessage', { args = { '^5[Gem Market]', msg } })
    end
end

-- ============================
--  Open / Close
-- ============================
local function openMenu()
    ESX.TriggerServerCallback('gem_blackmarket:getData', function(playerData)
        if not playerData then
            notify('Unable to open the market right now.')
            return
        end
        menuOpen = true
        SetNuiFocus(true, true)
        SendNUIMessage({ action = 'open', player = playerData })
    end)
end

local function closeMenu()
    menuOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

RegisterNUICallback('close', function(_, cb)
    closeMenu()
    cb('ok')
end)

RegisterNUICallback('buy', function(data, cb)
    ESX.TriggerServerCallback('gem_blackmarket:buy', function(success, resultMsg, playerData)
        SendNUIMessage({ action = 'actionResult', success = success, message = resultMsg, player = playerData })
        notify(resultMsg)
    end, data.itemId, tonumber(data.qty) or 1)
    cb('ok')
end)

RegisterNUICallback('sell', function(data, cb)
    ESX.TriggerServerCallback('gem_blackmarket:sell', function(success, resultMsg, playerData)
        SendNUIMessage({ action = 'actionResult', success = success, message = resultMsg, player = playerData })
        notify(resultMsg)
    end, data.itemId, tonumber(data.qty) or 1)
    cb('ok')
end)

-- ============================
--  Spawn ped + ox_target
-- ============================
local function spawnPed()
    local hash = joaat(Config.Ped.model)
    RequestModel(hash)
    while not HasModelLoaded(hash) do Wait(10) end

    ped = CreatePed(4, hash, Config.Ped.coords.x, Config.Ped.coords.y, Config.Ped.coords.z - 1.0, Config.Ped.heading, false, true)
    SetEntityAsMissionEntity(ped, true, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedDiesWhenInjured(ped, false)
    SetPedCanPlayAmbientAnims(ped, true)
    SetPedCanRagdollFromPlayerImpact(ped, false)
    SetEntityInvincible(ped, true)
    FreezeEntityPosition(ped, true)

    if Config.Ped.scenario then
        TaskStartScenarioInPlace(ped, Config.Ped.scenario, 0, true)
    end

    SetModelAsNoLongerNeeded(hash)

    if Config.Ped.blip and Config.Ped.blip.enabled then
        local blip = AddBlipForCoord(Config.Ped.coords.x, Config.Ped.coords.y, Config.Ped.coords.z)
        SetBlipSprite(blip, Config.Ped.blip.sprite)
        SetBlipColour(blip, Config.Ped.blip.color)
        SetBlipScale(blip, Config.Ped.blip.scale)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString(Config.Ped.blip.label)
        EndTextCommandSetBlipName(blip)
    end

    exports.ox_target:addLocalEntity(ped, {
        {
            name = 'gem_blackmarket_open',
            icon = Config.Target.icon,
            label = Config.Target.label,
            distance = Config.Target.distance,
            onSelect = function()
                openMenu()
            end,
        },
    })
end

CreateThread(function()
    spawnPed()
end)

AddEventHandler('esx:onPlayerDeath', function()
    if menuOpen then closeMenu() end
end)

RegisterCommand('+gemMarketClose', function()
    if menuOpen then closeMenu() end
end, false)
RegisterKeyMapping('+gemMarketClose', 'Close Gem Black Market (fallback)', 'keyboard', 'BACK')
