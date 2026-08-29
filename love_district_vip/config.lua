Config = {}

-- How VIP access is determined:
--   'job'      -> must have the ESX job below
--   'discord'  -> must have the Discord role below
--   'esxgroup' -> must have the ESX group below
--   'both'     -> must have BOTH the Discord role AND the ESX group
Config.AccessMode = 'job'

-- The ESX job a player must have (only used if AccessMode is 'job')
Config.VipJob = 'vip'

-- The ESX group a player must have (only used if AccessMode is 'esxgroup' or 'both')
Config.VipGroup = 'vip'

-- Discord role check (only used if AccessMode is 'discord' or 'both')
Config.Discord = {
    BotToken     = 'PASTE_YOUR_BOT_TOKEN_HERE',   -- bot needs the "Server Members Intent" enabled and must be in the guild below
    GuildId      = 'PASTE_YOUR_GUILD_ID_HERE',    -- your Discord server ID
    VipRoleId    = 'PASTE_YOUR_VIP_ROLE_ID_HERE', -- the role ID that grants VIP access
    CacheMinutes = 10                             -- how long a passed/failed check is cached per player before re-checking
}

-- Command + keybind
Config.Command = 'vip'
Config.DefaultKey = 'F6' -- players can rebind in FiveM keybind settings under "Love District RP"

-- ============================
--  VIP Lounge
-- ============================
Config.VipLounge = vector3(-1372.5, -510.2, 35.2) -- change to your lounge coords
Config.VipLoungeHeading = 220.0

-- ============================
--  Money Wash (dirty -> clean money)
-- ============================
Config.MoneyWash = {
    feePercent = 15,      -- % fee taken when washing money
    minAmount = 500,
    maxAmount = 50000,
}

-- ============================
--  Black Market (buy with dirty/black money)
-- ============================
Config.BlackMarket = {
    { id = 'weapon_pistol',    label = 'Pistol',          price = 15000 },
    { id = 'weapon_combatpistol', label = 'Combat Pistol',price = 22000 },
    { id = 'ammo-9',           label = '9mm Ammo (60)',   price = 1200 },
    { id = 'weed_pooch',       label = 'Weed Pack',       price = 800 },
    { id = 'lockpick',         label = 'Lockpick',        price = 450 },
}

-- ============================
--  VIP Shop (buy with clean bank money, VIP-exclusive)
-- ============================
Config.VipShop = {
    { id = 'gold_watch',   label = 'Gold Watch',    price = 5000 },
    { id = 'vip_outfit_1', label = 'Exclusive Fit', price = 3500 },
    { id = 'armor',        label = 'Body Armor',    price = 800 },
    { id = 'bandage',      label = 'Bandage (x5)',  price = 250 },
}

-- ============================
--  Daily Rewards
-- ============================
Config.DailyReward = {
    amount = 2500,          -- money paid out
    cooldownHours = 24,
}

-- ============================
--  Weather Control options
-- ============================
Config.WeatherOptions = {
    'EXTRASUNNY', 'CLEAR', 'CLOUDS', 'OVERCAST', 'RAIN',
    'THUNDER', 'CLEARING', 'FOGGY', 'XMAS', 'SNOWLIGHT'
}

-- ============================
--  Weekly Raffle
-- ============================
Config.Raffle = {
    ticketCostGems = 50,    -- gems cost per ticket (uses the inventory item below)
    maxTicketsPerPlayer = 10,
}

-- The inventory item name your gems currency uses (adjust to match your item name)
Config.GemsItemName = 'gems'

-- ============================
--  VIP Chat
-- ============================
Config.VipChatCommand = 'vc'       -- players type /vc <message>
Config.VipChatPrefix = '^5[VIP]^7' -- used server side when relaying vip chat messages
