-- oink.industries
-- lua source: addons/opti_wks_television/lua/mediaplayer/services/image.lua
SERVICE.Name 	= "Image"
SERVICE.Id 		= "img"
SERVICE.Base 	= "res"

SERVICE.FileExtensions = { 'png', 'jpg', 'jpeg', 'gif' }

if CLIENT then

	local EmbedHTML = [[
<div style="background-image: url(%s);
			background-repeat: no-repeat;
			background-size: contain;
			background-position: center center;
			width: 100%%;
			height: 100%%;">
</div>
]]

	-- Percent-encode characters that could break out of the CSS url()/style
	-- attribute, preventing HTML/JS injection from a crafted image URL. Valid
	-- URLs don't contain these raw, so legitimate images are unaffected.
	local function escapeEmbedUrl( u )
		return (tostring(u):gsub('[%c"\'<>()\\`%s]', function(c)
			return string.format("%%%02X", string.byte(c))
		end))
	end

	function SERVICE:GetHTML()
		return EmbedHTML:format( escapeEmbedUrl( self.url ) )
	end

end
