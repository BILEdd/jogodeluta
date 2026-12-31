--!strict
export type Slot = { ability: string, keyName: string }

local HudConfig = {
    Slots = {
        { ability = "Starter", keyName = "H" },
        { ability = "Ender", keyName = "G" },
        { ability = "ComboExtender", keyName = "F" },
        { ability = "Counter", keyName = "R" },
    } :: { Slot },

    -- Controles de apoio fora dos quatro espaços de ataque.
    KeyHints = {
        { ability = "Pulse", keyName = "Clique", text = "Combo" },
        { ability = "Dash", keyName = "Q", text = "Esquiva" },
        { ability = "Block", keyName = "Shift", text = "Defesa" },
    },
}

return HudConfig
