local mem = require("memory") -- абстракция
local ui = require("ui")

local win = ui.CreateWindow("SWILL Tool", 400, 600, 0x00FF00)
local btn_farm = win:AddCheckBox("Auto Farm")
local btn_noclip = win:AddCheckBox("Noclip")
local btn_respawn = win:AddCheckBox("Auto Respawn")
local btn_afk = win:AddCheckBox("Anti AFK")
local target_name = win:AddTextBox("Target Name")

local farm_count = 0
local MAX_MONOLITH = 5

function AutoFarm()
    while btn_farm.checked do
        local monoliths = mem.ScanPattern("48 8B ?? ?? ?? ?? 00 00 80 3D")
        for i = 1, MAX_MONOLITH do
            if monoliths[i] then
                mem.Teleport(monoliths[i].x, monoliths[i].y, monoliths[i].z)
                mem.PressKey("E")
                sleep(500)
                farm_count = farm_count + 1
                if farm_count >= 5 then
                    -- пакование
                    mem.PressKey("B") -- или специфичная кнопка паковки
                    sleep(1000)
                    local parking = mem.FindZone("parking")
                    mem.Teleport(parking.x, parking.y, parking.z)
                    mem.Interact("sell")
                    farm_count = 0
                end
            end
        end
        sleep(1000)
    end
end

function Noclip()
    while btn_noclip.checked do
        mem.WriteFloat("player.collision", 0.0)
        mem.WriteFloat("player.gravity", 0.0)
        sleep(100)
    end
end

function AutoRespawn()
    while btn_respawn.checked do
        local players = mem.GetPlayerList()
        local target = nil
        for _, p in ipairs(players) do
            if p.name == target_name.text then
                target = p
                break
            end
        end
        if target then
            mem.Teleport(target.x, target.y, target.z)
            mem.WriteInt("player.health", 0) -- мгновенная смерть
        end
        sleep(5000) -- ожидание загрузки
    end
end

function AntiAFK()
    while btn_afk.checked do
        sleep(300000) -- 5 минут
        mem.PressKey("SPACE")
    end
end

-- Многопоточность: каждая функция в отдельном потоке
thread.New(AutoFarm)
thread.New(Noclip)
thread.New(AutoRespawn)
thread.New(AntiAFK)
