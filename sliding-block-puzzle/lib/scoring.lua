-----------------------------------------------------------------------------------------
-- scoring.lua
-- Star rating (1–3) from moves, time, and quiz attempts.
--
-- Algorithm (softened per user request):
--   Each factor independently earns 1, 2, or 3 sub-stars:
--     3 sub-stars: at or under par
--     2 sub-stars: within 25% of par (moves) / 50% (time) / 1 retry (quiz)
--     1 sub-star:  otherwise
--   Final stars = average of the 3 sub-stars, rounded, clamped [1, 3].
--   This means no single bad factor can drop the player below 1 star on the others.
-----------------------------------------------------------------------------------------

local M = {}

local function bandMoves(moveCount, parMoves)
	if moveCount <= parMoves then
		return 3
	elseif moveCount <= math.ceil(parMoves * 1.25) then
		return 2
	end
	return 1
end

local function bandTime(elapsedSec, parTimeSec)
	if elapsedSec <= parTimeSec then
		return 3
	elseif elapsedSec <= math.ceil(parTimeSec * 1.5) then
		return 2
	end
	return 1
end

local function bandQuiz(quizAttempts)
	if quizAttempts <= 1 then
		return 3
	elseif quizAttempts == 2 then
		return 2
	end
	return 1
end

--- @return number stars 1–3
-- Uses per-factor minimum then average so one bad factor can't wipe out everything.
function M.calculateStars(moveCount, parMoves, elapsedSec, parTimeSec, quizAttempts)
	local bMove = bandMoves(moveCount, parMoves)
	local bTime = bandTime(elapsedSec, parTimeSec)
	local bQuiz = bandQuiz(quizAttempts or 1)

	local avg = (bMove + bTime + bQuiz) / 3.0
	return math.max(1, math.min(3, math.floor(avg + 0.5)))
end

return M
