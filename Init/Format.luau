-- Helpers
function getLine(src: string, pattern: string): number?
	local lineNumber = 0
	for line in src:gmatch("([^\n]*)\n?") do
		lineNumber += 1
		if line:find(pattern, 1, true) then
			return lineNumber
		end
	end
	return nil
end

return {
	["--!date"] = {
		no_format = false,
		returnstr = "mm/dd/yy",
		func = function(): string
			local osdate = os.date("!*t")
			return string.format("%s/%s/%s", osdate.month, osdate.day, osdate.year)
		end
	},
}