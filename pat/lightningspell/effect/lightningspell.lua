function init()	
	-- set duration to 0.1,
	-- entity message readds duration
	-- fixes dumb world loading shit
	effect.modifyDuration(-effect.duration() + 0.1)
	
	local active = false
	
	message.setHandler("pat_lightningspellactive", function(_, _, duration)
		effect.modifyDuration(duration or 0)
		
		if not active then
			active = true
			
			local box = mcontroller.boundBox()
			animator.setParticleEmitterOffsetRegion("blood", box)
			animator.setParticleEmitterOffsetRegion("sparks", box)
			animator.setParticleEmitterActive("sparks", true)
			animator.setLightActive("glow", true)
			effect.setParentDirectives("fade=7733AA=0.15")
		end
	end)
	
	message.setHandler("pat_lightningspellkill", function()
		animator.burstParticleEmitter("blood")
		kill = 2
	end)
end

function update()
	if kill and kill > 0 then
		kill = kill - 1
		if kill == 0 then
			effect.addStatModifierGroup({{stat = "maxHealth", effectiveMultiplier = 0}})
		end
	end
end