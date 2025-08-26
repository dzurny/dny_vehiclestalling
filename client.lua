-- engine_stalling.lua

local engineStalled = false
local lastVehicleHealth = 0
local dizzyEffectActive = false
local dizzyEffectTimer = 0
local lastStallingTime = 0 

function ClearScreenEffects()
    ClearTimecycleModifier()
    StopGameplayCamShaking(true)
end

function IsStallingOnCooldown()
    local currentTime = GetGameTimer()
    return (currentTime - lastStallingTime) < (Config.StallingCooldown * 1000)
end

RegisterNetEvent("carEngineStalling:checkStalling")
AddEventHandler("carEngineStalling:checkStalling", function(vehicle)
    if DoesEntityExist(vehicle) and IsEntityAVehicle(vehicle) then
        local currentHealth = GetVehicleBodyHealth(vehicle)
        local healthDifference = lastVehicleHealth - currentHealth

        
        if healthDifference > Config.MinHealthDifference then
            if not IsStallingOnCooldown() then
                TriggerEvent("carEngineStalling:stallEngineAndDizzy", vehicle)
            end
        end

        lastVehicleHealth = currentHealth
    end
end)

RegisterNetEvent("carEngineStalling:stallEngineAndDizzy")
AddEventHandler("carEngineStalling:stallEngineAndDizzy", function(vehicle)
    if DoesEntityExist(vehicle) and IsEntityAVehicle(vehicle) then
        lastStallingTime = GetGameTimer()

        SetVehicleEngineOn(vehicle, false, false, true)

        lib.notify({
            title = Config.Notifications.MotorStalled.title,
            description = Config.Notifications.MotorStalled.description,
            type = Config.Notifications.MotorStalled.type,
            duration = Config.Notifications.MotorStalled.duration
        })

        TriggerEvent("carEngineStalling:dizzyEffect")
        SetTimeout(Config.StallingDuration * 1000, function()
            SetVehicleEngineOn(vehicle, true, false, true)

            lib.notify({
                title = Config.Notifications.MotorRestarted.title,
                description = Config.Notifications.MotorRestarted.description,
                type = Config.Notifications.MotorRestarted.type,
                duration = Config.Notifications.MotorRestarted.duration
            })

            engineStalled = false
        end)
    end
end)

RegisterNetEvent("carEngineStalling:dizzyEffect")
AddEventHandler("carEngineStalling:dizzyEffect", function()
    if not dizzyEffectActive then
        dizzyEffectActive = true
        local playerPed = PlayerPedId()
        if playerPed then
            SetTimecycleModifier("DRUNK", true)
            ShakeGameplayCam("DRUNK_SHAKE", Config.DizzyEffectIntensity)  
            dizzyEffectTimer = GetGameTimer() + Config.DizzyEffectDuration * 1000
        end
    end
end)


Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)

        local playerPed = PlayerPedId()
        if playerPed and IsPedInAnyVehicle(playerPed, false) then
            local vehicle = GetVehiclePedIsIn(playerPed, false)
            
            if DoesEntityExist(vehicle) and IsEntityAVehicle(vehicle) then
                local currentHealth = GetVehicleBodyHealth(vehicle)

                if lastVehicleHealth == 0 then
                    lastVehicleHealth = currentHealth
                end
            end
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)

        local playerPed = PlayerPedId()
        if playerPed and IsPedInAnyVehicle(playerPed, false) then
            local vehicle = GetVehiclePedIsIn(playerPed, false)
            
            if DoesEntityExist(vehicle) and IsEntityAVehicle(vehicle) then
                local currentHealth = GetVehicleBodyHealth(vehicle)
                local healthDifference = lastVehicleHealth - currentHealth
                local speed = GetEntitySpeed(vehicle) * 2.236936 -- Convert m/s to MPH
                if healthDifference > Config.MinHealthDifference and speed > Config.MinimumSpeedForStalling then
                    if not IsStallingOnCooldown() then
                        TriggerEvent("carEngineStalling:checkStalling", vehicle)
                    end
                end
                lastVehicleHealth = currentHealth
            end
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)  
        if dizzyEffectActive and GetGameTimer() > dizzyEffectTimer then
            ClearScreenEffects()
            dizzyEffectActive = false
            dizzyEffectTimer = 0
        end
    end
end)
