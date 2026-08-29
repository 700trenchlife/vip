local ESX = exports['es_extended']:getSharedObject()

local menuOpen = false
local playerHomePoint = nil

local function notify(msg, type)
    if ESX.ShowNotification then
        ESX.ShowNotification(msg)
    else
        TriggerEvent('chat:addMessage', { args = { '^5[VIP]', msg } })
    end
end

-- ============================
--  Open / Close
-- ============================

local function openMenu()
    ESX.TriggerServerCallback('love_district_vip:checkAccess', function(hasAccess, playerData)
        if not hasAccess then
            notify('You do not have VIP access.', 'error')
            return
        end

        menuOpen = true
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = 'open',
            player = playerData
        })
    end)
end

local function closeMenu()
    menuOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

RegisterNetEvent('love_district_vip:toggle', function()
    if menuOpen then
        closeMenu()
    else
        openMenu()
    end
end)

RegisterCommand(Config.Command, function()
    TriggerEvent('love_district_vip:toggle')
end, false)

RegisterKeyMapping(Config.Command, 'Open VIP Menu', 'keyboard', Config.DefaultKey)

CreateThread(function()
    TriggerEvent('chat:addSuggestion', '/' .. Config.VipChatCommand, 'Send a message to VIP chat (VIP role only)', {
        { name = 'message', help = 'Your message' }
    })
end)

-- ============================
--  NUI Callbacks
-- ============================

RegisterNUICallback('close', function(_, cb)
    closeMenu()
    cb('ok')
end)

RegisterNUICallback('changeOutfit', function(_, cb)
    closeMenu()
    -- fires illenium-appearance's own "clothing shop" event with isPedMenu = true, which is the
    -- exact same code path their shop peds use for full character customization (ped model,
    -- head blend, face features, head overlays, components, props, tattoos). It builds its own
    -- internal default config and handles saving on completion, so we don't pass anything else -
    -- this avoids the undefined masks/hats crash caused by hand-building a config table ourselves.
    -- isPedMenu = true also skips illenium-appearance's cash charge for opening the shop.
    TriggerEvent('illenium-appearance:client:openClothingShop', true)
    cb('ok')
end)

RegisterNUICallback('vipLounge', function(_, cb)
    closeMenu()
    DoScreenFadeOut(400)
    Wait(450)
    SetEntityCoords(PlayerPedId(), Config.VipLounge.x, Config.VipLounge.y, Config.VipLounge.z, false, false, false, true)
    SetEntityHeading(PlayerPedId(), Config.VipLoungeHeading)
    Wait(200)
    DoScreenFadeIn(400)
    notify('Welcome to the VIP Lounge.', 'success')
    cb('ok')
end)

RegisterNUICallback('moneyWash', function(data, cb)
    local amount = tonumber(data.amount)
    if not amount then cb('error') return end
    ESX.TriggerServerCallback('love_district_vip:washMoney', function(success, resultMsg)
        SendNUIMessage({ action = 'actionResult', context = 'moneyWash', success = success, message = resultMsg })
        notify(resultMsg, success and 'success' or 'error')
    end, amount)
    cb('ok')
end)

RegisterNUICallback('blackMarketBuy', function(data, cb)
    ESX.TriggerServerCallback('love_district_vip:buyBlackMarket', function(success, resultMsg)
        SendNUIMessage({ action = 'actionResult', context = 'blackMarket', success = success, message = resultMsg })
        notify(resultMsg, success and 'success' or 'error')
    end, data.itemId)
    cb('ok')
end)

RegisterNUICallback('dailyReward', function(_, cb)
    ESX.TriggerServerCallback('love_district_vip:claimDaily', function(success, resultMsg)
        SendNUIMessage({ action = 'actionResult', context = 'dailyReward', success = success, message = resultMsg })
        notify(resultMsg, success and 'success' or 'error')
    end)
    cb('ok')
end)

RegisterNUICallback('vipShopBuy', function(data, cb)
    ESX.TriggerServerCallback('love_district_vip:buyVipShop', function(success, resultMsg)
        SendNUIMessage({ action = 'actionResult', context = 'vipShop', success = success, message = resultMsg })
        notify(resultMsg, success and 'success' or 'error')
    end, data.itemId)
    cb('ok')
end)

RegisterNUICallback('vehicleAction', function(data, cb)
    local veh = GetVehiclePedIsIn(PlayerPedId(), false)
    if veh == 0 then
        notify('You are not in a vehicle.', 'error')
        cb('error')
        return
    end

    if data.type == 'repair' then
        SetVehicleFixed(veh)
        SetVehicleDeformationFixed(veh)
        SetVehicleUndriveable(veh, false)
        notify('Vehicle repaired.', 'success')
    elseif data.type == 'clean' then
        SetVehicleDirtLevel(veh, 0.0)
        notify('Vehicle cleaned.', 'success')
    elseif data.type == 'flip' then
        local coords = GetEntityCoords(PlayerPedId())
        local heading = GetEntityHeading(veh)
        SetEntityRotation(veh, 0.0, 0.0, heading, 2, true)
        SetEntityCoords(veh, coords.x, coords.y, coords.z + 0.5, false, false, false, true)
        notify('Vehicle flipped upright.', 'success')
    elseif data.type == 'lock' then
        local state = GetVehicleDoorLockStatus(veh)
        SetVehicleDoorsLocked(veh, state == 2 and 1 or 2)
        notify(state == 2 and 'Vehicle unlocked.' or 'Vehicle locked.', 'success')
    end
    cb('ok')
end)

RegisterNUICallback('plateCustomizer', function(data, cb)
    local plate = tostring(data.plate or ''):upper():sub(1, 8)
    if #plate < 2 then
        notify('Plate must be 2-8 characters.', 'error')
        cb('error')
        return
    end
    local veh = GetVehiclePedIsIn(PlayerPedId(), false)
    if veh == 0 then
        notify('You are not in a vehicle.', 'error')
        cb('error')
        return
    end
    ESX.TriggerServerCallback('love_district_vip:setPlate', function(success, resultMsg)
        if success then
            SetVehicleNumberPlateText(veh, plate)
        end
        notify(resultMsg, success and 'success' or 'error')
    end, plate)
    cb('ok')
end)

RegisterNUICallback('weatherControl', function(data, cb)
    SetWeatherTypeOvertime(data.weather, 5.0)
    notify('Weather set to ' .. data.weather .. '.', 'success')
    cb('ok')
end)

RegisterNUICallback('timeControl', function(data, cb)
    local hour = tonumber(data.hour) or 12
    NetworkOverrideClockTime(hour, 0, 0)
    notify(('Time set to %02d:00.'):format(hour), 'success')
    cb('ok')
end)

RegisterNUICallback('homePoint', function(data, cb)
    if data.mode == 'set' then
        local coords = GetEntityCoords(PlayerPedId())
        ESX.TriggerServerCallback('love_district_vip:setHome', function(success, resultMsg)
            notify(resultMsg, success and 'success' or 'error')
        end, coords.x, coords.y, coords.z)
    elseif data.mode == 'go' then
        ESX.TriggerServerCallback('love_district_vip:getHome', function(home)
            if not home then
                notify('You have not set a home point yet.', 'error')
                return
            end
            DoScreenFadeOut(400)
            Wait(450)
            SetEntityCoords(PlayerPedId(), home.x, home.y, home.z, false, false, false, true)
            Wait(200)
            DoScreenFadeIn(400)
            notify('Teleported to your home point.', 'success')
        end)
    end
    cb('ok')
end)

RegisterNUICallback('vipStash', function(_, cb)
    closeMenu()
    TriggerServerEvent('love_district_vip:openStash')
    cb('ok')
end)

RegisterNUICallback('getLeaderboard', function(_, cb)
    ESX.TriggerServerCallback('love_district_vip:getLeaderboard', function(list)
        SendNUIMessage({ action = 'leaderboardData', list = list })
    end)
    cb('ok')
end)

RegisterNUICallback('raffleBuyTicket', function(_, cb)
    ESX.TriggerServerCallback('love_district_vip:buyRaffleTicket', function(success, resultMsg)
        SendNUIMessage({ action = 'actionResult', context = 'raffle', success = success, message = resultMsg })
        notify(resultMsg, success and 'success' or 'error')
    end)
    cb('ok')
end)

RegisterNUICallback('getRaffleStatus', function(_, cb)
    ESX.TriggerServerCallback('love_district_vip:getRaffleStatus', function(status)
        SendNUIMessage({ action = 'raffleStatus', status = status })
    end)
    cb('ok')
end)

RegisterNUICallback('vipChat', function(data, cb)
    local msg = tostring(data.message or ''):sub(1, 150)
    if #msg > 0 then
        TriggerServerEvent('love_district_vip:sendVipChat', msg)
    end
    cb('ok')
end)

-- Stash inventory open (esx_addonaccount / ox_inventory style stash)
RegisterNetEvent('love_district_vip:openStashClient', function(stashId)
    TriggerEvent('inventory:client:SetCurrentStash', stashId)
    TriggerServerEvent('inventory:server:OpenInventory', 'stash', stashId)
end)

-- close menu if player dies / gets cuffed
AddEventHandler('esx:onPlayerDeath', function()
    if menuOpen then closeMenu() end
end)
