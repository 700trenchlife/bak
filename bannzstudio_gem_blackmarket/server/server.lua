local ESX = exports['es_extended']:getSharedObject()

-- Generates a unique serial for weapon items (ox_inventory requires this in metadata)
local function generateWeaponSerial()
    return ('GEM%08d'):format(math.random(0, 99999999))
end

local function findStockItem(itemId)
    for _, v in ipairs(Config.Stock) do
        if v.id == itemId then return v end
    end
    return nil
end

local function getGemCount(xPlayer)
    local item = xPlayer.getInventoryItem(Config.GemsItemName)
    return item and item.count or 0
end

local function buildPlayerPayload(xPlayer)
    return {
        gems = getGemCount(xPlayer),
        stock = Config.Stock,
        sellBackEnabled = Config.SellBack.enabled,
        sellBackPercent = Config.SellBack.percent,
    }
end

ESX.RegisterServerCallback('gem_blackmarket:getData', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then cb(nil) return end
    cb(buildPlayerPayload(xPlayer))
end)

ESX.RegisterServerCallback('gem_blackmarket:buy', function(source, cb, itemId, qty)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then cb(false, 'Player not found.', nil) return end

    qty = math.floor(tonumber(qty) or 1)
    if qty < 1 then qty = 1 end
    if qty > 20 then qty = 20 end -- sanity cap

    local stockItem = findStockItem(itemId)
    if not stockItem then cb(false, 'That item is not sold here.', buildPlayerPayload(xPlayer)) return end

    local totalCost = stockItem.price * qty
    local gems = getGemCount(xPlayer)

    if gems < totalCost then
        cb(false, ('You need %s gems, you have %s.'):format(totalCost, gems), buildPlayerPayload(xPlayer))
        return
    end

    xPlayer.removeInventoryItem(Config.GemsItemName, totalCost)

    if stockItem.type == 'weapon' then
        -- ox_inventory treats weapons as items with unique serials in metadata,
        -- NOT via ESX's native xPlayer.addWeapon() (that only works with esx_inventory).
        for _ = 1, qty do
            local added = exports.ox_inventory:AddItem(source, stockItem.id, 1, {
                serial = generateWeaponSerial(),
                durability = 100,
            })
            if not added then
                cb(false, 'Your inventory is full.', buildPlayerPayload(xPlayer))
                return
            end
        end
    elseif stockItem.type == 'ammo' then
        -- ox_inventory ammo is its own stackable item (e.g. 'ammo-9'), not injected
        -- directly into a weapon via xPlayer.addWeaponAmmo() (that's esx_inventory-only).
        local added = exports.ox_inventory:AddItem(source, stockItem.id, qty)
        if not added then
            cb(false, 'Your inventory is full.', buildPlayerPayload(xPlayer))
            return
        end
    else
        xPlayer.addInventoryItem(stockItem.id, qty)
    end

    cb(true, ('Bought %sx %s for %s gems.'):format(qty, stockItem.label, totalCost), buildPlayerPayload(xPlayer))
end)

ESX.RegisterServerCallback('gem_blackmarket:sell', function(source, cb, itemId, qty)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then cb(false, 'Player not found.', nil) return end

    if not Config.SellBack.enabled then
        cb(false, 'Selling is disabled.', buildPlayerPayload(xPlayer))
        return
    end

    qty = math.floor(tonumber(qty) or 1)
    if qty < 1 then qty = 1 end

    local stockItem = findStockItem(itemId)
    if not stockItem or stockItem.type ~= 'item' then
        cb(false, 'That item cannot be sold here.', buildPlayerPayload(xPlayer))
        return
    end

    local invItem = xPlayer.getInventoryItem(stockItem.id)
    local have = invItem and invItem.count or 0
    if have < qty then
        cb(false, ('You do not have %sx %s.'):format(qty, stockItem.label), buildPlayerPayload(xPlayer))
        return
    end

    local gemsBack = math.floor(stockItem.price * qty * (Config.SellBack.percent / 100))

    xPlayer.removeInventoryItem(stockItem.id, qty)
    xPlayer.addInventoryItem(Config.GemsItemName, gemsBack)

    cb(true, ('Sold %sx %s for %s gems.'):format(qty, stockItem.label, gemsBack), buildPlayerPayload(xPlayer))
end)
