function init()
	armAngles = config.getParameter("armAngles") or {-90, 45}
	for i = 1, 2 do
		armAngles[i] = armAngles[i] / 180 * math.pi
	end
	activeItem.setArmAngle(armAngles[1])
	activeItem.setTwoHandedGrip(false)
	
	if not player then
		script.setUpdateDelta(0)
		return
	end
	
	timer = 0
	using = false
	
	local effect = root.assetJson(config.getParameter("effectSource"))
	duration = config.getParameter("useDuration") or effect.duration
	if effect.start and effect.start.sounds and effect.start.sounds[1] then
		animator.setSoundPool("use", effect.start.sounds[1])
	end
	
	monsterType = config.getParameter("monsterType")
	effectName = config.getParameter("effectName")
end

function update(dt, fireMode)
	local consume
	
	if using then
		timer = math.min(1, timer + dt / duration)
		if timer == 1 then
			item.consume(1)
			timer = 0
			using = false
			consume = true
		end
	elseif fireMode == "primary" and lastFireMode ~= "primary" then
		use()
	end
	
	if not consume then
		activeItem.setArmAngle(lerp(timer, armAngles[1], armAngles[2]))
	end
	
	local _,dir = activeItem.aimAngleAndDirection(0, activeItem.ownerAimPosition())
	activeItem.setFacingDirection(dir)
	
	lastFireMode = fireMode
end

function use()
	using = true
	activeItem.emote("eat")
	animator.playSound("use")
	
	world.spawnMonster(monsterType, entity.position(), {ownerId = activeItem.ownerEntityId()})
	status.addEphemeralEffect(effectName)
end

function lerp(r, a, b)
	return a + (b - a) * r
end

function uninit()
	if using then item.consume(1) end
end