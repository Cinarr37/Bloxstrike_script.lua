local HttpService = game:GetService("HttpService")
local SettingsTab = Window:CreateTab("Ayarlar", "settings")

SettingsTab:CreateSection("Bulut Config Sistemi")

-- Config'i Kısa Koda Dönüştürme
SettingsTab:CreateButton({
    Name = "Paylaşım Kodu Oluştur (Kopyalar)",
    Callback = function()
        local configTable = {}
        
        -- Sadece aktif ayarları paketle
        for flag, data in pairs(Rayfield.Flags) do
            if data.CurrentValue ~= nil then
                configTable[flag] = data.CurrentValue
            end
        end
        
        -- JSON'a çevir ve Base64 ile şifrele (Kısa görünmesi için)
        local json = HttpService:JSONEncode(configTable)
        local encoded = game:GetService("CryptService"):Base64Encode(json) 
        -- Not: Bazı executorlarda CryptService yoksa direkt json kopyalar
        
        local finalCode = encoded or json
        setclipboard(finalCode)
        
        Rayfield:Notify({
            Title = "Kod Oluşturuldu!",
            Content = "Config anahtarın panoya kopyalandı. Arkadaşına gönder!",
            Duration = 5,
            Image = "rewind",
        })
    end,
})

-- Kodu Çözme ve Uygulama
SettingsTab:CreateInput({
    Name = "Config Kodu Gir (Örn: ABYHW...)",
    PlaceholderText = "Kodu buraya yapıştır...",
    RemoveTextAfterFocusLost = true,
    Callback = function(Text)
        if Text == "" then return end
        
        local success, decoded = pcall(function()
            -- Önce Base64 çözmeyi dene, olmazsa direkt JSON dene
            local rawJson = Text
            pcall(function() rawJson = game:GetService("CryptService"):Base64Decode(Text) end)
            return HttpService:JSONDecode(rawJson)
        end)

        if success and type(decoded) == "table" then
            for flag, value in pairs(decoded) do
                if Rayfield.Flags[flag] then
                    Rayfield.Flags[flag]:Set(value)
                end
            end
            Rayfield:Notify({
                Title = "Başarılı!",
                Content = "Tüm ayarlar buluttan yüklendi.",
                Duration = 3,
                Image = "check",
            })
        else
            Rayfield:Notify({
                Title = "Hata!",
                Content = "Geçersiz veya bozuk config kodu!",
                Duration = 5,
                Image = "circle-alert",
            })
        end
    end,
})
