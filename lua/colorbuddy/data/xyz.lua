local util = require("colorbuddy.util")
local R = require("colorbuddy.data.r")

--- CIE Color Matching Functions weighted by D65 Standard Illuminant
local CIE = {
  CMF = {
    {
      0.0000646919989576,
      0.0002194098998132,
      0.0011205743509343,
      0.0037666134117111,
      0.011880553603799,
      0.0232864424191771,
      0.0345594181969747,
      0.0372237901162006,
      0.0324183761091486,
      0.021233205609381,
      0.0104909907685421,
      0.0032958375797931,
      0.0005070351633801,
      0.0009486742057141,
      0.0062737180998318,
      0.0168646241897775,
      0.028689649025981,
      0.0426748124691731,
      0.0562547481311377,
      0.0694703972677158,
      0.0830531516998291,
      0.0861260963002257,
      0.0904661376847769,
      0.0850038650591277,
      0.0709066691074488,
      0.0506288916373645,
      0.035473961885264,
      0.0214682102597065,
      0.0125164567619117,
      0.0068045816390165,
      0.0034645657946526,
      0.0014976097506959,
      0.000769700480928,
      0.0004073680581315,
      0.0001690104031614,
      0.0000952245150365,
      0.0000490309872958,
      0.0000199961492222,
    },
    {
      0.000001844289444,
      0.0000062053235865,
      0.0000310096046799,
      0.0001047483849269,
      0.0003536405299538,
      0.0009514714056444,
      0.0022822631748318,
      0.004207329043473,
      0.0066887983719014,
      0.0098883960193565,
      0.0152494514496311,
      0.0214183109449723,
      0.0334229301575068,
      0.0513100134918512,
      0.070402083939949,
      0.0878387072603517,
      0.0942490536184085,
      0.0979566702718931,
      0.0941521856862608,
      0.0867810237486753,
      0.0788565338632013,
      0.0635267026203555,
      0.05374141675682,
      0.042646064357412,
      0.0316173492792708,
      0.020885205921391,
      0.0138601101360152,
      0.0081026402038399,
      0.004630102258803,
      0.0024913800051319,
      0.0012593033677378,
      0.000541646522168,
      0.0002779528920067,
      0.0001471080673854,
      0.0000610327472927,
      0.0000343873229523,
      0.0000177059860053,
      0.000007220974913,
    },
    {
      0.000305017147638,
      0.0010368066663574,
      0.0053131363323992,
      0.0179543925899536,
      0.0570775815345485,
      0.113651618936287,
      0.17335872618355,
      0.196206575558657,
      0.186082370706296,
      0.139950475383207,
      0.0891745294268649,
      0.0478962113517075,
      0.0281456253957952,
      0.0161376622950514,
      0.0077591019215214,
      0.0042961483736618,
      0.0020055092122156,
      0.0008614711098802,
      0.0003690387177652,
      0.0001914287288574,
      0.0001495555858975,
      0.0000923109285104,
      0.0000681349182337,
      0.0000288263655696,
      0.0000157671820553,
      0.0000039406041027,
      0.000001584012587,
      0.0,
      0.0,
      0.0,
      0.0,
      0.0,
      0.0,
      0.0,
      0.0,
      0.0,
      0.0,
      0.0,
    },
  },
}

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

---@param r number[]
function XYZ:from_r(r)
  local x = 0
  for i = 1, R.size do
    x = x + CIE.CMF[1][i] * r[i]
  end
  local y = 0
  for i = 1, R.size do
    y = y + CIE.CMF[2][i] * r[i]
  end
  local z = 0
  for i = 1, R.size do
    z = z + CIE.CMF[3][i] * r[i]
  end
  return XYZ:new(x, y, z)
end
-- --- Take an XYZ value and convert a vim value of #RRGGBB
-- function XYZ:to_vim()
--   -- TODO(limits)
--   return string.format("#%02x%02x%02x", round(self.r * 255), round(self.g * 255), round(self.b * 255))
-- end

return XYZ
