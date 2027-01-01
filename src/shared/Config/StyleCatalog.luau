--!strict
local StyleConfig = require(script.Parent.StyleConfig)
local GravityConfig = require(script.Parent.GravityConfig)

local StyleCatalog = {}

StyleCatalog.Default = "PulsoAstral"
StyleCatalog.List = {
	{ id = "PulsoAstral", config = StyleConfig },
	{ id = "MantoNulo", config = GravityConfig },
}

function StyleCatalog.has(id: string?): boolean
	for _, entry in StyleCatalog.List do
		if entry.id == id then
			return true
		end
	end
	return false
end

function StyleCatalog.get(id: string?): any
	for _, entry in StyleCatalog.List do
		if entry.id == id then
			return entry.config
		end
	end
	return StyleConfig
end

function StyleCatalog.idOf(config: any): string
	return if config and config.Id then config.Id else "PulsoAstral"
end

return StyleCatalog
