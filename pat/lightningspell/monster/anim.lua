require "/scripts/vec2.lua"
require "/scripts/util.lua"

function init()
	lightningCfg = animationConfig.animationParameter("lightningCfg")
end

local line = {line = {{0, 0}, {0, 0}}, width = width, color = color, fullbright = true}

function update()
	localAnimator.clearDrawables()
	localAnimator.clearLightSources()
	
  local bolts = animationConfig.animationParameter("lightningBolts")
  if bolts then
		local timer = animationConfig.animationParameter("lightningTimer") or 1
	--local alpha = string.format("%02x", math.floor(timer * 255))
		
		local light = {}
		for i,v in pairs(lightningCfg.light) do
			light[i] = math.floor(v * timer)
		end
		
		for _,bolt in ipairs(bolts) do
			line.position = bolt[1]
			line.line[2] = vec2.sub(bolt[2], bolt[1])
			local width = lightningCfg.width * timer
			localAnimator.addLightSource({color = light, position = bolt[2]})
			
			for layer,color in ipairs(lightningCfg.colors) do
				line.width = width
				width = width * (0.75 / layer)
				line.color = color --..alpha
				localAnimator.addDrawable(line, "player+"..layer)
			end
		end
  end
end