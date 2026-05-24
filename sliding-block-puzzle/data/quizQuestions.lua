-----------------------------------------------------------------------------------------
-- quizQuestions.lua
-- Multiple-choice educational questions for post-level quiz overlay.
-- Fix: math.randomseed removed from getQuestionForLevel.
--      RNG is seeded once in main.lua; repeated calls here would reset the sequence.
-----------------------------------------------------------------------------------------

local M = {}

M.questions = {
	{
		question     = "What force opposes motion when two surfaces slide against each other?",
		choices      = { "Gravity", "Friction", "Magnetism", "Buoyancy" },
		correctIndex = 2,
		hint         = "Think about rubbing your hands together — they warm up due to this force.",
		topic        = "physics",
	},
	{
		question     = "Which law states that an object in motion stays in motion unless acted on?",
		choices      = { "First Law", "Second Law", "Third Law", "Law of Gravitation" },
		correctIndex = 1,
		hint         = "This is also called the law of inertia.",
		topic        = "physics",
	},
	{
		question     = "Near Earth's surface, gravitational acceleration is approximately:",
		choices      = { "1.6 m/s²", "9.8 m/s²", "98 m/s²", "0 m/s²" },
		correctIndex = 2,
		hint         = "This value is often rounded to 10 m/s² in quick estimates.",
		topic        = "physics",
	},
	{
		question     = "Kinetic energy depends on mass and:",
		choices      = { "Height", "Speed squared", "Temperature", "Volume" },
		correctIndex = 2,
		hint         = "KE = ½mv² — notice the v is squared.",
		topic        = "physics",
	},
	{
		question     = "Potential energy due to height is given by:",
		choices      = { "mgh", "mv", "F=ma", "½mv²" },
		correctIndex = 1,
		hint         = "It involves mass, gravity, and height.",
		topic        = "physics",
	},
	{
		question     = "Newton's Third Law describes:",
		choices      = {
			"Inertia",
			"F = ma",
			"Action-reaction pairs",
			"Universal gravitation",
		},
		correctIndex = 3,
		hint         = "For every action there is an equal and opposite reaction.",
		topic        = "physics",
	},
	{
		question     = "Momentum is calculated as:",
		choices      = { "mass × velocity", "force × time", "mass × gravity", "work / time" },
		correctIndex = 1,
		hint         = "Symbol: p = mv.",
		topic        = "physics",
	},
	{
		question     = "Power is defined as:",
		choices      = { "Force × distance", "Work / time", "Mass × acceleration", "Energy × speed" },
		correctIndex = 2,
		hint         = "How quickly energy is transferred or work is done.",
		topic        = "physics",
	},
	{
		question     = "Torque is the rotational equivalent of:",
		choices      = { "Mass", "Force", "Energy", "Velocity" },
		correctIndex = 2,
		hint         = "It causes objects to spin.",
		topic        = "physics",
	},
	{
		question     = "In a closed system with no external forces, total momentum is:",
		choices      = { "Always zero", "Conserved", "Doubled", "Lost" },
		correctIndex = 2,
		hint         = "It cannot be created or destroyed — only transferred.",
		topic        = "physics",
	},
	{
		question     = "Impulse equals:",
		choices      = { "Change in momentum", "Mass × gravity", "Speed / time", "Force only" },
		correctIndex = 1,
		hint         = "J = FΔt = Δp.",
		topic        = "physics",
	},
	{
		question     = "Centripetal force points:",
		choices      = { "Away from center", "Toward center", "Tangent to path", "Upward only" },
		correctIndex = 2,
		hint         = "It keeps circular motion curved inward.",
		topic        = "physics",
	},
}

--- Pick a random question for a level.
-- RNG is already seeded in main.lua; do not re-seed here.
function M.getQuestionForLevel(mode, levelId)
	local topic = "physics"
	local pool  = {}
	for _, q in ipairs(M.questions) do
		if q.topic == topic then
			pool[#pool + 1] = q
		end
	end
	if #pool == 0 then pool = M.questions end
	local idx = math.random(1, #pool)
	return pool[idx]
end

return M
