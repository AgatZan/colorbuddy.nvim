local util = require("colorbuddy.util")

---@class ColorbuddyXYZ
---@field x number: mix of rgb value: 0.0 - 1.0
---@field y number: luminance value: 0.0 - 1.0
---@field z number: quasi blue value: 0.0 - 1.0
local XYZ = {}
XYZ.__index = XYZ

--- Create an XYZ from rgb values
---@param x number: 0.0 - 1.0
---@param y number: 0.0 - 1.0
---@param z number: 0.0 - 1.0
---@return ColorbuddyXYZ
function XYZ:new(x, y, z)
  assert(util.between(x, 0, 1), "r must be between 0 and 1")
  assert(util.between(y, 0, 1), "g must be between 0 and 1")
  assert(util.between(z, 0, 1), "b must be between 0 and 1")

  return setmetatable({
    x = x,
    y = y,
    z = z,
  }, self)
end

function XYZ.is_xyz(val)
  return val and type(val) == "table" and getmetatable(val) == XYZ
end

--- Create a new XYZ type from an HSL type
---@param hsl ColorbuddyHSL
function XYZ:from_hsl(hsl)
  return XYZ:from_rgb(require("colorbuddy.data.rgb"):from_hsl(hsl))
end

---Create a new XYZ type from an HSL type
---@url: https://www.easyrgb.com/en/math.php
---@param hsl ColorbuddyRGB
function XYZ:from_rgb(rgb)
  local r = rgb.r
  local g = rgb.g
  local b = rgb.b

  r = (r > 0.04045 and ((r + 0.055) / 1.055) ^ 2.4 or r / 12.92) * 100
  g = (g > 0.04045 and ((g + 0.055) / 1.055) ^ 2.4 or g / 12.92) * 100
  b = (b > 0.04045 and ((b + 0.055) / 1.055) ^ 2.4 or b / 12.92) * 100

  local x = r * 0.4124 + g * 0.3576 + b * 0.1805
  local y = r * 0.2126 + g * 0.7152 + b * 0.0722
  local z = r * 0.0193 + g * 0.1192 + b * 0.9505
  return XYZ:new(x, y, z)
end

-- --- Take an XYZ value and convert a vim value of #RRGGBB
-- function XYZ:to_vim()
--   -- TODO(limits)
--   return string.format("#%02x%02x%02x", round(self.r * 255), round(self.g * 255), round(self.b * 255))
-- end

return XYZ
