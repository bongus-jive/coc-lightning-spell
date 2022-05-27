require "/scripts/vec2.lua"

function init()
	ownerId = config.getParameter("ownerId")
	if ownerId then
		world.sendEntityMessage(ownerId, "pat_lightningspellactive", 5)
	end
	
	lightningCfg = config.getParameter("lightningCfg")
	monster.setAnimationParameter("lightningCfg", lightningCfg)
end

function update(dt)
	if not zapped then
		local ownerPos
		if ownerId and world.entityExists(ownerId) then
			ownerPos = world.entityPosition(ownerId)
		else
			ownerPos = mcontroller.position()
		end
		
		mcontroller.setPosition(ownerPos)
		
		local state = animator.animationState("bolt")
		if state ~= lastState and animator.hasSound(state) then
			animator.playSound(state)
		end
		lastState = state
		
		if state == "3" then
			if ownerId then
				world.sendEntityMessage(ownerId, "pat_lightningspellkill")
			end
			zapped = true
			lightningTimer = 1
			
			bolt = {}
			
			local pos1 = vec2.add(ownerPos, {0, 100})
			local pos2 = vec2.add(ownerPos, {0, -100})
			pos2 = world.lineCollision(ownerPos, pos2) or pos2
			
			createLightning(bolt, pos1, pos2, lightningCfg.displacement, 2, lightningCfg.forks)
			monster.setAnimationParameter("lightningBolts", bolt)
			
			world.spawnProjectile("pat_lightningspellexplosion", pos2, nil, vec2.rotate({1, 0}, math.random() * math.pi * 2), nil, {power = math.huge})
		end
		
		lastPos = ownerPos
	else
		if lightningTimer == 0 then die() end
		lightningTimer = math.max(0, lightningTimer - dt / lightningCfg.time)
		monster.setAnimationParameter("lightningTimer", lightningTimer)
	end
end

function die()
	status.setResource("health", 0)
	script.setUpdateDelta(0)
end


local function randomInRange(range)
  return -range + math.random() * 2 * range
end

local function randomOffset(range)
  return {randomInRange(range), randomInRange(range)}
end

function createLightning(bolt, startLine, endLine, range, splits, forks)
  if splits < 0.1 then
		bolt[#bolt+1] = {startLine, endLine}
  else
    local mid = {(startLine[1] + endLine[1]) / 2, (startLine[2] + endLine[2]) / 2}
    mid = vec2.add(mid, randomOffset(range))
		splits = splits / 2
		
    createLightning(bolt, startLine, mid, range, splits, forks)
    createLightning(bolt, mid, endLine, range, splits, forks)
		
    if forks > 0 and math.random() <= lightningCfg.forkChance then
      local direction = vec2.sub(mid, startLine)
      local length = vec2.mag(direction) / 2
      local angle = math.atan(direction[2], direction[1]) + randomInRange(lightningCfg.forkAngleRange or (math.pi * 2))
      local forkEnd = vec2.mul({math.cos(angle), math.sin(angle)}, length)
			
      createLightning(bolt, mid, vec2.add(mid, forkEnd), range, splits, forks - 1)
    end
  end
end