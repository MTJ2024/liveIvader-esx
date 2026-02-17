local ESX = exports['es_extended']:getSharedObject()
local activeAds = {}

-- Load active ads from database on resource start
AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    LoadActiveAds()
    print('^2[LiveInvader]^0 Anzeigen-System gestartet.')
end)

function LoadActiveAds()
    MySQL.query('SELECT * FROM liveinvader_ads WHERE active = 1 AND expires_at > NOW() ORDER BY created_at DESC', {}, function(results)
        if results then
            activeAds = results
        end
    end)
end

-- Clean up expired ads periodically (every 60 seconds)
CreateThread(function()
    while true do
        Wait(60000)
        MySQL.update('UPDATE liveinvader_ads SET active = 0 WHERE active = 1 AND expires_at <= NOW()', {})
        LoadActiveAds()
    end
end)

-- Get active ads for all clients
RegisterNetEvent('liveInvader:server:getAds', function()
    local src = source
    TriggerClientEvent('liveInvader:client:receiveAds', src, activeAds)
end)

-- Get player's own ads
RegisterNetEvent('liveInvader:server:getMyAds', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    MySQL.query('SELECT * FROM liveinvader_ads WHERE identifier = ? ORDER BY created_at DESC LIMIT 20', {
        xPlayer.getIdentifier()
    }, function(results)
        TriggerClientEvent('liveInvader:client:receiveMyAds', src, results or {})
    end)
end)

-- Submit a new ad
RegisterNetEvent('liveInvader:server:submitAd', function(data)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    -- Validate input
    if not data or not data.title or not data.message or not data.category or not data.duration then
        TriggerClientEvent('liveInvader:client:notify', src, 'Ungültige Anzeige.', 'error')
        return
    end

    -- Sanitize input lengths
    local title = tostring(data.title):sub(1, Config.MaxTitleLength)
    local message = tostring(data.message):sub(1, Config.MaxMessageLength)
    local category = tostring(data.category):sub(1, 50)
    local duration = tonumber(data.duration)

    if not duration or #title == 0 or #message == 0 then
        TriggerClientEvent('liveInvader:client:notify', src, 'Bitte fülle alle Felder aus.', 'error')
        return
    end

    -- Find price for selected duration
    local price = nil
    for _, priceOption in ipairs(Config.Prices) do
        if priceOption.duration == duration then
            price = priceOption.price
            break
        end
    end

    if not price then
        TriggerClientEvent('liveInvader:client:notify', src, 'Ungültige Laufzeit gewählt.', 'error')
        return
    end

    -- Check max ads per player
    MySQL.scalar('SELECT COUNT(*) FROM liveinvader_ads WHERE identifier = ? AND active = 1 AND expires_at > NOW()', {
        xPlayer.getIdentifier()
    }, function(count)
        if count and count >= Config.MaxAdsPerPlayer then
            TriggerClientEvent('liveInvader:client:notify', src, 'Du hast bereits die maximale Anzahl an Anzeigen erreicht (' .. Config.MaxAdsPerPlayer .. ').', 'error')
            return
        end

        -- Check if player can afford it
        local paymentMethod = nil
        if xPlayer.getMoney() >= price then
            xPlayer.removeMoney(price, 'LiveInvader Anzeige')
            paymentMethod = 'Bargeld'
        elseif xPlayer.getAccount('bank').money >= price then
            xPlayer.removeAccountMoney('bank', price, 'LiveInvader Anzeige')
            paymentMethod = 'Bank'
        else
            TriggerClientEvent('liveInvader:client:notify', src, 'Du hast nicht genug Geld (Bar oder Bank). Benötigt: $' .. price, 'error')
            return
        end

        -- Get player name
        local playerName = xPlayer.getName() or 'Unbekannt'
        local phoneNumber = data.phoneNumber or ''

        -- Insert ad into database
        MySQL.insert('INSERT INTO liveinvader_ads (identifier, player_name, phone_number, category, title, message, duration, price, expires_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, DATE_ADD(NOW(), INTERVAL ? MINUTE))', {
            xPlayer.getIdentifier(),
            playerName,
            phoneNumber,
            category,
            title,
            message,
            duration,
            price,
            duration
        }, function(insertId)
            if insertId then
                TriggerClientEvent('liveInvader:client:notify', src, 'Anzeige aufgegeben! $' .. price .. ' (' .. paymentMethod .. ') abgezogen.', 'success')
                LoadActiveAds()
                -- Notify all clients about new ad
                Wait(500)
                TriggerClientEvent('liveInvader:client:receiveAds', -1, activeAds)
            else
                -- Refund on failure
                xPlayer.addMoney(price, 'LiveInvader Erstattung')
                TriggerClientEvent('liveInvader:client:notify', src, 'Fehler beim Aufgeben der Anzeige. Geld wurde erstattet.', 'error')
            end
        end)
    end)
end)

-- Delete own ad
RegisterNetEvent('liveInvader:server:deleteAd', function(adId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local id = tonumber(adId)
    if not id then return end

    MySQL.query('SELECT * FROM liveinvader_ads WHERE id = ? AND identifier = ?', {
        id, xPlayer.getIdentifier()
    }, function(results)
        if results and #results > 0 then
            MySQL.update('UPDATE liveinvader_ads SET active = 0 WHERE id = ?', { id })
            TriggerClientEvent('liveInvader:client:notify', src, 'Anzeige gelöscht.', 'success')
            LoadActiveAds()
            Wait(500)
            TriggerClientEvent('liveInvader:client:receiveAds', -1, activeAds)
            -- Refresh player's ads list
            MySQL.query('SELECT * FROM liveinvader_ads WHERE identifier = ? ORDER BY created_at DESC LIMIT 20', {
                xPlayer.getIdentifier()
            }, function(myResults)
                TriggerClientEvent('liveInvader:client:receiveMyAds', src, myResults or {})
            end)
        else
            TriggerClientEvent('liveInvader:client:notify', src, 'Anzeige nicht gefunden oder gehört dir nicht.', 'error')
        end
    end)
end)

-- Get config data for NUI
RegisterNetEvent('liveInvader:server:getConfig', function()
    local src = source
    TriggerClientEvent('liveInvader:client:receiveConfig', src, {
        categories = Config.Categories,
        prices = Config.Prices,
        maxTitleLength = Config.MaxTitleLength,
        maxMessageLength = Config.MaxMessageLength,
        maxAdsPerPlayer = Config.MaxAdsPerPlayer,
    })
end)
