local ESX = exports['es_extended']:getSharedObject()

-- ============================
--  Discord role / VIP access
-- ============================

-- source -> { ok = bool, expires = os.time() }
local vipCache = {}

local function hasEsxGroup(xPlayer)
    return xPlayer and xPlayer.getGroup() == Config.VipGroup
end

local function hasVipJob(xPlayer)
    return xPlayer and xPlayer.job and xPlayer.job.name == Config.VipJob
end

-- Calls Discord's API to see if the player's linked Discord account has the VIP role.
-- Requires the bot to share the guild and have the "Server Members Intent" enabled.
local function checkDiscordRole(source, cb)
    local discordIdentifier = GetPlayerIdentifierByType(source, 'discord')
    if not discordIdentifier then
        cb(false) -- player has no Discord linked to FiveM
        return
    end

    local discordId = discordIdentifier:gsub('discord:', '')
    local url = ('https://discord.com/api/v10/guilds/%s/members/%s'):format(Config.Discord.GuildId, discordId)

    PerformHttpRequest(url, function(statusCode, response)
        if statusCode ~= 200 or not response then
            cb(false)
            return
        end

        local ok, data = pcall(json.decode, response)
        if not ok or not data or not data.roles then
            cb(false)
            return
        end

        for _, roleId in ipairs(data.roles) do
            if tostring(roleId) == tostring(Config.Discord.VipRoleId) then
                cb(true)
                return
            end
        end
        cb(false)
    end, 'GET', '', {
        ['Content-Type'] = 'application/json',
        ['Authorization'] = 'Bot ' .. Config.Discord.BotToken
    })
end

-- Resolves VIP access according to Config.AccessMode, then caches the result briefly
-- so every button click doesn't hit the Discord API.
local function resolveVipAccess(source, xPlayer, cb)
    if Config.AccessMode == 'job' then
        cb(hasVipJob(xPlayer))
        return
    end

    if Config.AccessMode == 'esxgroup' then
        cb(hasEsxGroup(xPlayer))
        return
    end

    checkDiscordRole(source, function(discordOk)
        if Config.AccessMode == 'both' then
            cb(discordOk and hasEsxGroup(xPlayer))
        else
            cb(discordOk)
        end
    end)
end

local function checkVipAccess(source, cb)
    -- job / esxgroup checks are free and instant, so only cache the ones that hit Discord's API
    local usesDiscord = Config.AccessMode == 'discord' or Config.AccessMode == 'both'

    if usesDiscord then
        local cached = vipCache[source]
        if cached and cached.expires > os.time() then
            cb(cached.ok)
            return
        end
    end

    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then cb(false) return end

    resolveVipAccess(source, xPlayer, function(ok)
        if usesDiscord then
            vipCache[source] = { ok = ok, expires = os.time() + (Config.Discord.CacheMinutes * 60) }
        end
        cb(ok)
    end)
end

-- Fast synchronous check for actions after the initial /vip open already validated + cached the player
local function isVip(xPlayer)
    if not xPlayer then return false end

    if Config.AccessMode == 'job' then
        return hasVipJob(xPlayer)
    end

    if Config.AccessMode == 'esxgroup' then
        return hasEsxGroup(xPlayer)
    end

    -- 'discord' or 'both' - relies on the cache populated by checkVipAccess() when the menu was opened
    local cached = vipCache[xPlayer.source]
    return cached ~= nil and cached.ok and cached.expires > os.time()
end

AddEventHandler('playerDropped', function()
    vipCache[source] = nil
end)

local function getBlackMoney(xPlayer)
    local acc = xPlayer.getAccount('black_money')
    return acc and acc.money or 0
end

local function ensureDataRow(identifier, cb)
    MySQL.query('SELECT * FROM love_district_vip_data WHERE identifier = ?', { identifier }, function(rows)
        if rows and rows[1] then
            cb(rows[1])
        else
            MySQL.insert('INSERT INTO love_district_vip_data (identifier) VALUES (?)', { identifier }, function()
                cb({ identifier = identifier, home_x = nil, home_y = nil, home_z = nil, last_daily = nil, raffle_tickets = 0 })
            end)
        end
    end)
end

local function addLeaderboardPoints(identifier, name, points)
    MySQL.query('SELECT * FROM love_district_vip_leaderboard WHERE identifier = ?', { identifier }, function(rows)
        if rows and rows[1] then
            MySQL.update('UPDATE love_district_vip_leaderboard SET points = points + ?, name = ? WHERE identifier = ?', { points, name, identifier })
        else
            MySQL.insert('INSERT INTO love_district_vip_leaderboard (identifier, name, points) VALUES (?, ?, ?)', { identifier, name, points })
        end
    end)
end

-- ============================
--  Access check + initial payload
-- ============================

ESX.RegisterServerCallback('love_district_vip:checkAccess', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then cb(false, nil) return end

    checkVipAccess(source, function(hasAccess)
        if not hasAccess then
            cb(false, nil)
            return
        end

        cb(true, {
            name = xPlayer.getName(),
            money = xPlayer.getMoney(),
            bank = xPlayer.getAccount('bank').money,
            blackMoney = getBlackMoney(xPlayer),
            group = xPlayer.getGroup(),
            blackMarket = Config.BlackMarket,
            vipShop = Config.VipShop,
            weatherOptions = Config.WeatherOptions,
            raffleTicketCostGems = Config.Raffle.ticketCostGems
        })
    end)
end)

-- ============================
--  Money Wash
-- ============================

ESX.RegisterServerCallback('love_district_vip:washMoney', function(source, cb, amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not isVip(xPlayer) then cb(false, 'No VIP access.') return end

    amount = tonumber(amount)
    if not amount or amount < Config.MoneyWash.minAmount or amount > Config.MoneyWash.maxAmount then
        cb(false, ('Amount must be between $%s and $%s.'):format(Config.MoneyWash.minAmount, Config.MoneyWash.maxAmount))
        return
    end

    if getBlackMoney(xPlayer) < amount then
        cb(false, 'You do not have that much dirty money.')
        return
    end

    local fee = math.floor(amount * (Config.MoneyWash.feePercent / 100))
    local clean = amount - fee

    xPlayer.removeAccountMoney('black_money', amount)
    xPlayer.addMoney(clean)

    addLeaderboardPoints(xPlayer.identifier, xPlayer.getName(), 5)
    cb(true, ('Washed $%s into $%s clean cash (%s%% fee).'):format(amount, clean, Config.MoneyWash.feePercent))
end)

-- ============================
--  Black Market
-- ============================

ESX.RegisterServerCallback('love_district_vip:buyBlackMarket', function(source, cb, itemId)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not isVip(xPlayer) then cb(false, 'No VIP access.') return end

    local item = nil
    for _, v in ipairs(Config.BlackMarket) do
        if v.id == itemId then item = v break end
    end
    if not item then cb(false, 'Item not found.') return end

    if getBlackMoney(xPlayer) < item.price then
        cb(false, 'Not enough dirty money.')
        return
    end

    xPlayer.removeAccountMoney('black_money', item.price)

    if item.id:find('weapon_') then
        xPlayer.addWeapon(item.id, 0)
    elseif item.id:find('ammo-') then
        xPlayer.addWeaponAmmo(item.id:gsub('ammo%-', ''), 60)
    else
        xPlayer.addInventoryItem(item.id, 1)
    end

    addLeaderboardPoints(xPlayer.identifier, xPlayer.getName(), 3)
    cb(true, ('Bought %s for $%s.'):format(item.label, item.price))
end)

-- ============================
--  VIP Shop
-- ============================

ESX.RegisterServerCallback('love_district_vip:buyVipShop', function(source, cb, itemId)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not isVip(xPlayer) then cb(false, 'No VIP access.') return end

    local item = nil
    for _, v in ipairs(Config.VipShop) do
        if v.id == itemId then item = v break end
    end
    if not item then cb(false, 'Item not found.') return end

    if xPlayer.getAccount('bank').money < item.price then
        cb(false, 'Not enough bank funds.')
        return
    end

    xPlayer.removeAccountMoney('bank', item.price)
    xPlayer.addInventoryItem(item.id, 1)

    addLeaderboardPoints(xPlayer.identifier, xPlayer.getName(), 4)
    cb(true, ('Purchased %s for $%s.'):format(item.label, item.price))
end)

-- ============================
--  Daily Reward
-- ============================

ESX.RegisterServerCallback('love_district_vip:claimDaily', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not isVip(xPlayer) then cb(false, 'No VIP access.') return end

    ensureDataRow(xPlayer.identifier, function(row)
        local now = os.time()

        MySQL.query('SELECT UNIX_TIMESTAMP(last_daily) as ts FROM love_district_vip_data WHERE identifier = ?', { xPlayer.identifier }, function(res)
            local lastTs = res and res[1] and res[1].ts
            if lastTs and (now - lastTs) < (Config.DailyReward.cooldownHours * 3600) then
                local remaining = (Config.DailyReward.cooldownHours * 3600) - (now - lastTs)
                local hrs = math.floor(remaining / 3600)
                local mins = math.floor((remaining % 3600) / 60)
                cb(false, ('Already claimed. Try again in %sh %sm.'):format(hrs, mins))
                return
            end

            xPlayer.addMoney(Config.DailyReward.amount)
            MySQL.update('UPDATE love_district_vip_data SET last_daily = NOW() WHERE identifier = ?', { xPlayer.identifier })
            addLeaderboardPoints(xPlayer.identifier, xPlayer.getName(), 1)
            cb(true, ('Claimed your daily VIP reward of $%s!'):format(Config.DailyReward.amount))
        end)
    end)
end)

-- ============================
--  Plate Customizer
-- ============================

ESX.RegisterServerCallback('love_district_vip:setPlate', function(source, cb, plate)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not isVip(xPlayer) then cb(false, 'No VIP access.') return end

    MySQL.query('SELECT plate FROM owned_vehicles WHERE plate = ?', { plate }, function(rows)
        if rows and rows[1] then
            cb(false, 'That plate is already taken.')
        else
            cb(true, 'Custom plate applied: ' .. plate)
        end
    end)
end)

-- ============================
--  Home Point
-- ============================

ESX.RegisterServerCallback('love_district_vip:setHome', function(source, cb, x, y, z)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not isVip(xPlayer) then cb(false, 'No VIP access.') return end

    ensureDataRow(xPlayer.identifier, function()
        MySQL.update('UPDATE love_district_vip_data SET home_x = ?, home_y = ?, home_z = ? WHERE identifier = ?', { x, y, z, xPlayer.identifier })
        cb(true, 'Home point set to your current location.')
    end)
end)

ESX.RegisterServerCallback('love_district_vip:getHome', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not isVip(xPlayer) then cb(nil) return end

    MySQL.query('SELECT home_x, home_y, home_z FROM love_district_vip_data WHERE identifier = ?', { xPlayer.identifier }, function(rows)
        if rows and rows[1] and rows[1].home_x then
            cb({ x = rows[1].home_x, y = rows[1].home_y, z = rows[1].home_z })
        else
            cb(nil)
        end
    end)
end)

-- ============================
--  VIP Stash (shared VIP-only stash per player)
-- ============================

RegisterNetEvent('love_district_vip:openStash', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not isVip(xPlayer) then return end

    local stashId = 'vip_stash_' .. xPlayer.identifier
    TriggerClientEvent('love_district_vip:openStashClient', src, stashId)
end)

-- ============================
--  Leaderboard
-- ============================

ESX.RegisterServerCallback('love_district_vip:getLeaderboard', function(source, cb)
    MySQL.query('SELECT name, points FROM love_district_vip_leaderboard ORDER BY points DESC LIMIT 10', {}, function(rows)
        cb(rows or {})
    end)
end)

-- ============================
--  Weekly Raffle
-- ============================

ESX.RegisterServerCallback('love_district_vip:buyRaffleTicket', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not isVip(xPlayer) then cb(false, 'No VIP access.') return end

    ensureDataRow(xPlayer.identifier, function(row)
        local tickets = tonumber(row.raffle_tickets) or 0
        if tickets >= Config.Raffle.maxTicketsPerPlayer then
            cb(false, 'You already hold the max tickets this week.')
            return
        end

        local gemsItem = xPlayer.getInventoryItem(Config.GemsItemName)
        local gemsCount = gemsItem and gemsItem.count or 0

        if gemsCount < Config.Raffle.ticketCostGems then
            cb(false, ('Not enough gems. You need %s gems.'):format(Config.Raffle.ticketCostGems))
            return
        end

        xPlayer.removeInventoryItem(Config.GemsItemName, Config.Raffle.ticketCostGems)
        MySQL.update('UPDATE love_district_vip_data SET raffle_tickets = raffle_tickets + 1 WHERE identifier = ?', { xPlayer.identifier })
        cb(true, ('Bought a raffle ticket for %s gems! You now hold %s.'):format(Config.Raffle.ticketCostGems, tickets + 1))
    end)
end)

ESX.RegisterServerCallback('love_district_vip:getRaffleStatus', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not isVip(xPlayer) then cb(nil) return end

    ensureDataRow(xPlayer.identifier, function(row)
        cb({ tickets = tonumber(row.raffle_tickets) or 0, ticketCostGems = Config.Raffle.ticketCostGems, maxTickets = Config.Raffle.maxTicketsPerPlayer })
    end)
end)

-- Simple weekly draw - call this from a scheduled restart/cron, or trigger manually as admin
RegisterCommand('vip_drawraffle', function(source)
    if source ~= 0 then return end -- console only
    MySQL.query('SELECT identifier, raffle_tickets FROM love_district_vip_data WHERE raffle_tickets > 0', {}, function(rows)
        if not rows or #rows == 0 then
            print('[love_district_vip] No raffle entries this week.')
            return
        end

        local pool = {}
        for _, row in ipairs(rows) do
            for i = 1, row.raffle_tickets do
                table.insert(pool, row.identifier)
            end
        end

        local winnerIdentifier = pool[math.random(1, #pool)]
        print('[love_district_vip] Raffle winner: ' .. winnerIdentifier)
        TriggerClientEvent('chat:addMessage', -1, { args = { '^5[VIP Raffle]', 'This week\'s raffle winner has been drawn! Check with staff to claim your prize.' } })

        MySQL.update('UPDATE love_district_vip_data SET raffle_tickets = 0')
    end)
end, true)

-- ============================
--  VIP Chat (/vc)
-- ============================

local function relayVipChat(senderSource, message)
    message = tostring(message or ''):sub(1, 150)
    if #message == 0 then return end

    checkVipAccess(senderSource, function(senderIsVip)
        if not senderIsVip then
            TriggerClientEvent('chat:addMessage', senderSource, {
                args = { '^8[VIP]', 'You need the VIP role to use /vc.' }
            })
            return
        end

        local senderName = GetPlayerName(senderSource) or ('Player ' .. senderSource)
        local players = ESX.GetExtendedPlayers()

        for _, target in ipairs(players) do
            checkVipAccess(target.source, function(targetIsVip)
                if targetIsVip then
                    TriggerClientEvent('chat:addMessage', target.source, {
                        args = { Config.VipChatPrefix, ('%s: %s'):format(senderName, message) }
                    })
                end
            end)
        end
    end)
end

-- fired from the NUI VIP Chat panel
RegisterNetEvent('love_district_vip:sendVipChat', function(message)
    relayVipChat(source, message)
end)

-- fired from typing /vc <message> directly in chat
RegisterCommand(Config.VipChatCommand, function(source, args)
    relayVipChat(source, table.concat(args, ' '))
end, false)
