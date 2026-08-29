# Love District RP - VIP Menu (`/vip`)

An ESX-based VIP menu resource matching the reference sidebar/grid design, branded with your Love District RP logo.

## Features
- `/vip` command + `F6` keybind (rebindable in FiveM keybind settings)
- Sidebar navigation: Change Outfit, VIP Lounge, Money Wash, Black Market, Daily Rewards,
  VIP Shop, Vehicle Actions, Plate Customizer, Weather Control, Time Control, Home Point,
  VIP Stash, VIP Leaderboard, Weekly Raffle, VIP Chat, Close Menu
- Server-side ESX validation on every action (client never trusted for money/items)
- MySQL-backed home points, daily reward cooldown, raffle tickets, and leaderboard (via oxmysql)

## Requirements
- `es_extended` (ESX Legacy)
- `oxmysql`
- `illenium-appearance` (for Change Outfit)

## Access control
By default, `/vip` is gated by an **ESX job** — the player must have `Config.VipJob` (default
`'vip'`) as their current job.

`Config.AccessMode` in `config.lua` controls how access is checked:
- `'job'` (default) — only the ESX job matters. Give someone VIP by setting their job to `vip`,
  e.g. via an admin command, shop, or your donation script:
  ```sql
  UPDATE users SET job = 'vip' WHERE identifier = 'license:xxxx';
  ```
  or in-game: `/setjob [id] vip 0` (or whatever your job command is).
- `'esxgroup'` — only the ESX group (`Config.VipGroup`) matters.
- `'discord'` — only a Discord role matters (see Discord setup below).
- `'both'` — player needs the Discord role **and** the ESX group.

Job and group checks are instant and free. Discord checks call Discord's API and are cached per
player for `Config.Discord.CacheMinutes` (default 10) so it isn't hit on every button click.

## Discord role setup (only needed if AccessMode is 'discord' or 'both')

1. Create a bot at https://discord.com/developers/applications (or use an existing one).
2. Under **Bot**, enable **Server Members Intent**.
3. Invite the bot to your Discord server with the `View Server Members` permission
   (no other permissions are required).
4. Get the following and paste them into `config.lua`:
   - `Config.Discord.BotToken` — your bot's token (Bot tab → Reset Token / Copy)
   - `Config.Discord.GuildId` — right-click your server icon → Copy Server ID (enable Developer Mode in Discord settings first)
   - `Config.Discord.VipRoleId` — right-click the VIP role in Server Settings → Roles → Copy Role ID
5. Players must have their FiveM account linked to Discord (this is automatic if they have
   Discord running when they join — no extra setup needed on their end).

## Installation
1. Drop the `love_district_vip` folder into your server's `resources` directory.
2. Import `sql/install.sql` into your database.
3. Add to your `server.cfg`:
   ```
   ensure love_district_vip
   ```
4. Open `config.lua` and adjust:
   - `Config.VipGroup` - the ESX group required to open the menu
   - `Config.VipLounge` - teleport coords for the VIP Lounge
   - `Config.BlackMarket` / `Config.VipShop` - item ids, labels, and prices (match your inventory item names)
   - `Config.DailyReward`, `Config.MoneyWash`, `Config.Raffle` - amounts, fees, and cooldowns
5. Give a player the VIP group in your database, e.g.:
   ```sql
   UPDATE users SET `group` = 'vip' WHERE identifier = 'license:xxxx';
   ```

## Notes / things to wire up to your server
- **Weekly Raffle** tickets now cost 50 gems each (`Config.Raffle.ticketCostGems`), taken from
  an inventory item named `gems` (`Config.GemsItemName`). Make sure your gems item name matches
  whatever your donation/shop system uses — rename it in `config.lua` if yours is called
  something else (e.g. `gem`, `donator_points`).
- **VIP Chat** works two ways: the NUI panel, and typing `/vc <message>` directly in chat from
  anywhere (no need to open the menu). Both relay through the same check — every online player
  currently holding the VIP Discord role receives the message with the `[VIP]` tag; everyone else
  never sees it. Non-VIP players trying `/vc` get a private "you need the VIP role" message.
- **Change Outfit** fires illenium-appearance's own `illenium-appearance:client:openClothingShop`
  event with `isPedMenu = true` — the exact same code path their shop peds use for full character
  customization (ped model, head blend, face features, head overlays, components, props, tattoos).
  That internal event builds illenium-appearance's own default config and handles saving on
  completion, so this resource doesn't need to guess at option keys or hand-build a config table
  (which was previously causing a `Cannot read properties of undefined (reading 'masks'/'hats')`
  crash in illenium-appearance's UI). `isPedMenu = true` also skips illenium-appearance's cash
  charge for opening the shop. If your illenium-appearance version registers this event under a
  different name, update it in `client/client.lua`.
- **VIP Stash** uses the common `inventory:client:SetCurrentStash` / `inventory:server:OpenInventory`
  events (ox_inventory / qs-inventory style). Adjust if your inventory resource differs.
- **Black Market / VIP Shop** items are added via `xPlayer.addInventoryItem` / `addWeapon` —
  make sure item names in `config.lua` exist in your `items` table.
- **Weekly Raffle** draw is triggered manually (or via a scheduled restart/cron) using the
  console command `vip_drawraffle`. It currently just announces a winner in chat — hook in
  your own prize payout where marked in `server/server.lua`.

## File structure
```
love_district_vip/
├── fxmanifest.lua
├── config.lua
├── client/client.lua
├── server/server.lua
├── sql/install.sql
└── html/
    ├── index.html
    ├── css/style.css
    ├── js/script.js
    └── img/logo.png
```
