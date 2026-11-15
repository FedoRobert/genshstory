local assets_library = require("assets/assets")
local Globals = require("Globals")

local TEMPLATE = 1073744763;

local generator = {};

local imageAssets = {
	[1] = 100002,
	[2] = 100001,
	[3] = 100003,
};

local B64 = {};
local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
for i = 1, #chars do
	B64[chars:byte(i)] = i - 1;
end

local function asInt16(a, b)
	local uint = a + (b * 256);
	return (uint >= 32768) and (uint - 65536) or uint;
end

local function decodeB64Chunk(k1, k2, k3, k4)
	local v1 = B64[k1] or 0;
	local v2 = B64[k2] or 0;
	local v3 = B64[k3] or 0;
	local v4 = B64[k4] or 0;
	local b1 = (v1 << 2) | (v2 >> 4);
	local b2 = ((v2 & 0x0F) << 4) | (v3 >> 2);
	local b3 = ((v3 & 0x03) << 6) | v4;
	return b1, b2, b3;
end

--- Unpacks an encoded image into a given control.
--- @param imageBase64 (string) Encoded image data in base64
--- @param scale (number) Maximum dimension in UI units based on the original aspect ratio
--- @param parent (userdata) Parent UI control
--- @param progress (number, optional) Starting index in the base64 string (defaults to 1)
--- @param chunkSize (number, optional) Maximum number of controls to create in one go (defaults to infinity)
--- @return (number|nil) Returns continuation progress if applicable, or nil if complete
function generator.unpackImageBase64(imageBase64, scale, parent, progress, chunkSize)
    imageBase64 = assets_library[imageBase64]
	local count = chunkSize or math.huge;
	local progress = progress or 1;
	local scale = (scale * 2) / 32767;

	for i = progress, #imageBase64, 20 do
		local b1, b2, b3 = decodeB64Chunk(imageBase64:byte(i, i + 3));
		local b4, b5, b6 = decodeB64Chunk(imageBase64:byte(i + 4, i + 7));
		local b7, b8, b9 = decodeB64Chunk(imageBase64:byte(i + 8, i + 11));
		local b10, b11, b12 = decodeB64Chunk(imageBase64:byte(i + 12, i + 15));
		local b13, b14, b15 = decodeB64Chunk(imageBase64:byte(i + 16, i + 19));

		local t = b1;
		local cx = asInt16(b2, b3) * scale;
		local cy = asInt16(b4, b5) * scale;
		local sx = asInt16(b6, b7) * scale;
		local sy = asInt16(b8, b9) * scale;
		local r = asInt16(b10, b11) / 45;

		local colour = Color.FromRGBA(b14, b13, b12, b15);

		local asset = imageAssets[t];
		if (asset == nil) then
			error("Unknown shape type");
		end

		local control = game.InstantiateClientUIControl(TEMPLATE, parent);
		control:SetImage(Enum.ImageSource.StaticReference, asset);
		control:SetAnchoredPosition(cx, cy);
		control:SetSizeDelta(sx, sy);
		control.localRotationZ = r;
		control.imageColor = colour;

		progress = i + 20;
		count = count - 1;
		if (count == 0) then
			return progress;
		end
	end

	return nil;
end

function OnEnable()
    print("Hello?")
    Globals.image_generator = generator
end


return generator;
