local ESX = exports['es_extended']:getSharedObject()
local isMenuOpen = false
local activeAds = {}
local currentAdIndex = 0
local showingAd = false
local npcEntity = nil

-- Initialize
CreateThread(function()
    Wait(2000)
    TriggerServerEvent('liveInvader:server:getAds')

    -- Register open command
    RegisterCommand(Config.OpenCommand, function()
        OpenLiveInvaderMenu()
    end, false)

    -- Key mapping
    if Config.OpenKey then
        RegisterKeyMapping(Config.OpenCommand, 'LiveInvader öffnen', 'keyboard', Config.OpenKey)
    end
end)

-- Spawn NPC
if Config.UseNPC then
    CreateThread(function()
        Wait(3000)
        local model = joaat(Config.NPCModel)
        RequestModel(model)
        while not HasModelLoaded(model) do Wait(10) end

        local coords = Config.NPCCoords
        npcEntity = CreatePed(4, model, coords.x, coords.y, coords.z - 1.0, coords.w, false, true)
        SetEntityAsMissionEntity(npcEntity, true, true)
        SetBlockingOfNonTemporaryEvents(npcEntity, true)
        SetEntityInvincible(npcEntity, true)
        FreezeEntityPosition(npcEntity, true)
        TaskStartScenarioInPlace(npcEntity, 'WORLD_HUMAN_STAND_MOBILE', 0, true)

        -- Create blip
        if Config.NPCBlip then
            local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
            SetBlipSprite(blip, Config.BlipSprite)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, Config.BlipScale)
            SetBlipColour(blip, Config.BlipColor)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentSubstringPlayerName(Config.BlipLabel)
            EndTextCommandSetBlipName(blip)
        end
    end)

    -- NPC interaction
    CreateThread(function()
        while true do
            Wait(0)
            if npcEntity and DoesEntityExist(npcEntity) then
                local playerCoords = GetEntityCoords(PlayerPedId())
                local npcCoords = GetEntityCoords(npcEntity)
                local dist = #(playerCoords - npcCoords)

                if dist < 2.0 then
                    ESX.ShowHelpNotification('Drücke ~INPUT_CONTEXT~ um LiveInvader zu öffnen')
                    if IsControlJustReleased(0, 38) then -- E key
                        OpenLiveInvaderMenu()
                    end
                end
            else
                Wait(1000)
            end
        end
    end)
end

-- Open the LiveInvader UI
function OpenLiveInvaderMenu()
    if isMenuOpen then return end
    isMenuOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', resourceName = GetCurrentResourceName() })
    TriggerServerEvent('liveInvader:server:getConfig')
    TriggerServerEvent('liveInvader:server:getMyAds')
end

-- Close the menu
function CloseLiveInvaderMenu()
    if not isMenuOpen then return end
    isMenuOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

-- NUI Callbacks
RegisterNUICallback('close', function(_, cb)
    CloseLiveInvaderMenu()
    cb('ok')
end)

RegisterNUICallback('submitAd', function(data, cb)
    TriggerServerEvent('liveInvader:server:submitAd', data)
    cb('ok')
end)

RegisterNUICallback('deleteAd', function(data, cb)
    TriggerServerEvent('liveInvader:server:deleteAd', data.id)
    cb('ok')
end)

RegisterNUICallback('refreshAds', function(_, cb)
    TriggerServerEvent('liveInvader:server:getMyAds')
    cb('ok')
end)

-- Receive config data
RegisterNetEvent('liveInvader:client:receiveConfig', function(configData)
    SendNUIMessage({
        action = 'setConfig',
        config = configData
    })
end)

-- Receive active ads
RegisterNetEvent('liveInvader:client:receiveAds', function(ads)
    activeAds = ads or {}
    currentAdIndex = 0
end)

-- Receive player's own ads
RegisterNetEvent('liveInvader:client:receiveMyAds', function(ads)
    SendNUIMessage({
        action = 'setMyAds',
        ads = ads or {}
    })
end)

-- Notification from server
RegisterNetEvent('liveInvader:client:notify', function(message, notifyType)
    SendNUIMessage({
        action = 'notify',
        message = message,
        type = notifyType or 'info'
    })
end)

-- Ad display loop - shows ads on the left side of screen
CreateThread(function()
    while true do
        Wait(Config.DisplayInterval)

        if #activeAds > 0 and not isMenuOpen then
            currentAdIndex = currentAdIndex + 1
            if currentAdIndex > #activeAds then
                currentAdIndex = 1
            end

            local ad = activeAds[currentAdIndex]
            if ad then
                SendNUIMessage({
                    action = 'showAd',
                    ad = ad
                })

                Wait(Config.DisplayDuration)

                SendNUIMessage({
                    action = 'hideAd'
                })
            end
        end
    end
end)

-- Periodically refresh ads from server
CreateThread(function()
    while true do
        Wait(30000)
        TriggerServerEvent('liveInvader:server:getAds')
    end
end)

-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    if npcEntity and DoesEntityExist(npcEntity) then
        DeleteEntity(npcEntity)
    end
    CloseLiveInvaderMenu()
end)
