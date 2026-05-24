-----------------------------------------------------------------------------------------
-- levelFacts.lua
-- Educational "Fact of the Level" strings keyed by factKey.
-----------------------------------------------------------------------------------------

local M = {
	basic_1 = "Friction is a force that resists sliding motion between two surfaces in contact.",
	basic_2 = "Newton's First Law: an object at rest stays at rest unless acted on by a net force.",
	basic_3 = "Gravity pulls objects toward Earth's center at about 9.8 m/s² near the surface.",
	basic_4 = "Work is done when a force moves an object: Work = Force × Distance.",
	basic_5 = "Simple machines like ramps reduce the force needed by increasing distance moved.",
	basic_6 = "Momentum equals mass times velocity: p = mv.",

	normal_1 = "Kinetic energy grows with the square of speed: KE = ½mv².",
	normal_2 = "Potential energy stored in height is PE = mgh.",
	normal_3 = "Acceleration is the rate of change of velocity: a = Δv/Δt.",
	normal_4 = "Newton's Third Law: every action has an equal and opposite reaction.",
	normal_5 = "Power is how fast work is done: P = Work / time.",
	normal_6 = "In collisions, total momentum is conserved in a closed system.",

	hard_1 = "Torque causes rotation: τ = r × F (lever arm times force).",
	hard_2 = "Centripetal force keeps objects moving in a circle: F = mv²/r.",
	hard_3 = "Elastic collisions conserve both momentum and kinetic energy.",
	hard_4 = "Impulse equals change in momentum: J = FΔt = Δp.",
	hard_5 = "The center of mass is the average position of all mass in an object.",
	hard_6 = "Angular momentum L = Iω is conserved when no external torque acts.",
}

return M
