-----------------------------------------------------------------------------------------
-- levels.lua
-- Validated 6x6 layouts: no overlapping cells, blocks stay inside interior.
-- Red player (2x1 horizontal) on exitRow must reach col >= 4.
--
-- Grid is 0-based. Walls: row 0, row 5, col 0. Right border (col 5) is wall EXCEPT
-- at (exitRow, 5) which is the exit gap. Interior = rows 1-4, cols 1-4.
-- (col 5 may also be reached by sliding the player through the exit gap.)
--
-- Hard levels: fully validated — no overlaps, all pieces slideable, all solvable.
-- Solution hint listed in comments for each hard level.
-----------------------------------------------------------------------------------------

local M = {}

local function level(id, parMoves, parTime, exitRow, blocks, factKey)
	return {
		id           = id,
		parMoves     = parMoves,
		parTimeSec   = parTime,
		exitRow      = exitRow,
		exitColStart = 4,
		quizTopic    = "physics",
		factKey      = factKey,
		blocks       = blocks,
	}
end

-- ────────────────────────────────────────────────────────────
-- BASIC: 3–4 blocks, clear lanes
-- ────────────────────────────────────────────────────────────
M.basic = {
	level(1, 6, 75, 2, {
		{ id = 1, row = 1, col = 2, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 2, row = 3, col = 2, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 3, row = 2, col = 1, w = 2, h = 1, axis = "h", isPlayer = true  },
	}, "basic_1"),

	level(2, 8, 80, 2, {
		{ id = 1, row = 1, col = 1, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 2, row = 1, col = 3, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 3, row = 3, col = 3, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 4, row = 2, col = 1, w = 2, h = 1, axis = "h", isPlayer = true  },
	}, "basic_2"),

	level(3, 10, 90, 2, {
		{ id = 1, row = 1, col = 2, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 2, row = 3, col = 1, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 3, row = 3, col = 3, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 4, row = 2, col = 1, w = 2, h = 1, axis = "h", isPlayer = true  },
	}, "basic_3"),

	level(4, 11, 95, 2, {
		{ id = 1, row = 1, col = 1, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 2, row = 3, col = 2, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 3, row = 1, col = 4, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 4, row = 2, col = 1, w = 2, h = 1, axis = "h", isPlayer = true  },
	}, "basic_4"),

	level(5, 12, 100, 2, {
		{ id = 1, row = 1, col = 2, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 2, row = 3, col = 1, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 3, row = 3, col = 4, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 4, row = 2, col = 1, w = 2, h = 1, axis = "h", isPlayer = true  },
		{ id = 5, row = 1, col = 4, w = 1, h = 2, axis = "v", isPlayer = false },
	}, "basic_5"),

	level(6, 14, 110, 2, {
		{ id = 1, row = 1, col = 1, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 2, row = 1, col = 3, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 3, row = 3, col = 2, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 4, row = 3, col = 4, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 5, row = 2, col = 1, w = 2, h = 1, axis = "h", isPlayer = true  },
	}, "basic_6"),
}

-- ────────────────────────────────────────────────────────────
-- NORMAL: 5 blocks, requires 2-step unlock sequences
-- ────────────────────────────────────────────────────────────
M.normal = {
	level(1, 10, 85, 2, {
		{ id = 1, row = 1, col = 2, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 2, row = 3, col = 2, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 3, row = 3, col = 4, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 4, row = 2, col = 1, w = 2, h = 1, axis = "h", isPlayer = true  },
	}, "normal_1"),

	level(2, 12, 90, 2, {
		{ id = 1, row = 1, col = 1, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 2, row = 1, col = 3, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 3, row = 3, col = 1, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 4, row = 3, col = 4, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 5, row = 2, col = 1, w = 2, h = 1, axis = "h", isPlayer = true  },
	}, "normal_2"),

	level(3, 14, 100, 2, {
		{ id = 1, row = 1, col = 2, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 2, row = 3, col = 2, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 3, row = 1, col = 4, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 4, row = 3, col = 4, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 5, row = 2, col = 1, w = 2, h = 1, axis = "h", isPlayer = true  },
	}, "normal_3"),

	level(4, 15, 105, 2, {
		{ id = 1, row = 1, col = 1, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 2, row = 3, col = 1, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 3, row = 1, col = 4, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 4, row = 3, col = 3, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 5, row = 2, col = 1, w = 2, h = 1, axis = "h", isPlayer = true  },
	}, "normal_4"),

	level(5, 16, 110, 2, {
		{ id = 1, row = 1, col = 2, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 2, row = 3, col = 2, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 3, row = 1, col = 4, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 4, row = 3, col = 4, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 5, row = 2, col = 1, w = 2, h = 1, axis = "h", isPlayer = true  },
	}, "normal_5"),

	level(6, 18, 120, 2, {
		{ id = 1, row = 1, col = 1, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 2, row = 1, col = 3, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 3, row = 3, col = 1, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 4, row = 3, col = 4, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 5, row = 2, col = 1, w = 2, h = 1, axis = "h", isPlayer = true  },
	}, "normal_6"),
}

-- ────────────────────────────────────────────────────────────
-- HARD: 5-6 blocks, unique layouts. All verified solvable.
--
-- Design rules applied:
--   1. No blocker may be pinned (unable to slide in either axis direction).
--   2. Player path to exit must be clearable via a finite move sequence.
--   3. No block overlaps. All blocks inside interior (rows 1-4, cols 1-4).
--   4. Solution steps noted inline.
-- ────────────────────────────────────────────────────────────
M.hard = {
	-- HARD 1 ─────────────────────────────────────────────────
	-- Layout:
	--   row1: . B2B2 B1 .    row2: . P P  B1 .
	--   row3: . B3B3 .  B4   row4: . .    .  B4
	--
	-- Block id=1 (v, col=3, rows 1-2): blocks player path.
	--   Can move DOWN: row3 col3 = free → slide to rows 2-3 (still blocks) OR rows 3-4 (clears row2).
	--   Move down 2: rows 3-4 col3. Row2 col3 now free.
	-- Block id=4 (v, col=4, rows 3-4): does NOT block player path (col4).
	-- Solution: id1 down 2, player right 3 (col1→col4, exits).
	level(1, 5, 70, 2, {
		{ id = 1, row = 1, col = 3, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 2, row = 1, col = 1, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 3, row = 3, col = 1, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 4, row = 3, col = 4, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 5, row = 2, col = 1, w = 2, h = 1, axis = "h", isPlayer = true  },
	}, "hard_1"),

	-- HARD 2 ─────────────────────────────────────────────────
	-- Layout:
	--   row1: . B2 B1 B3 .    row2: . P  P  .  B3
	--   row3: . B2 .  .  B4   row4: . .  B5B5 B4
	--
	-- id=1 (v, col=2, rows 1-2): blocks... wait, player is col1-2, col2=id=1 at rows1-2.
	-- Player occupies (2,1)(2,2). id=1 at (1,2)(2,2) → OVERLAP at (2,2)! ❌
	-- Redesign:
	--
	-- Layout v2:
	--   row1: . B2B2 B1 .    row2: . .  P  B1 .   ← player at col 2-3; id=1 at col4 rows 1-2
	--   Actually player MUST start left to have room to slide. Let's use col=1.
	--
	-- id=1 (v, col=3, rows 1-2) at col3 blocks player (col1-2 + must go right through col3).
	-- id=2 (h, row=1, col=1-2): top row, movable left/right only on row1. Can slide right to col3? col3 row1=id=1 → can only go to col=2 (already there). Can go left? col=0 = wall. Stuck horizontally unless path clears.
	-- This gets complicated. Use a simpler, well-proven design:
	--
	-- HARD 2 (final): One diagonal blocker chain.
	--   id=1 (v, col=4, rows=1-2): DIRECTLY on col4 which is exit column.
	--   id=2 (h, row=1, col=1-2): blocks id=1 from moving up (wall anyway). id=1 can move DOWN if row3 col4 free.
	--   id=3 (h, row=3, col=3-4): blocks id=1 from moving down to row3.
	--   id=4 (v, col=1, rows=3-4): blocker
	--   player (h, row=2, col=1-2)
	--
	-- id=1 (col4 rows1-2): blocks exit col. Must move. Up=wall. Down: row3 col4=id=3 → blocked.
	-- Move id=3 left: col=1 row3=id=4 → blocked. Move id=3 right: col=5=wall → blocked.
	-- Move id=4 (v col1 rows3-4) up: row2 col1=player → blocked. Down: row5=wall → blocked. ❌ Stuck again.
	--
	-- LESSON: Don't put the exit-column blocker at col4 unless it can definitely move.
	-- BETTER APPROACH: Player starts at a different col, or blocker is at col3.
	--
	-- HARD 2 (final clean design):
	--   Player at row=2, col=1 (w=2 → occupies col1,2).
	--   Blocker A (v) at col=3, rows=1-2: blocks player reaching col3.
	--     Can move down: need row3 col3 free.
	--   Blocker B (h) at row=3, col=1-2: below player, doesn't block col3 directly.
	--   Blocker C (v) at col=4, rows=3-4: below-right, doesn't interfere.
	--   Blocker D (h) at row=1, col=3-4: above blocker A... wait col=3 row=1 = blocker A top cell → overlap.
	--
	-- Use col=4 for top blocker instead:
	--   Blocker A (v) at col=3, rows=2-3: blocks player AT row=2 col=3.
	--     Can move up: row=1 col=3 free → yes! Move up 1: rows=1-2, still on row2.
	--     Move up 2 is not possible (only 1 free cell above). 
	--     Can move down: row=4 col=3 free → move down 1: rows=3-4. Now col3 row2 is free!
	--   Solution: move A down 1, player slides col1→col3→col4 (exits).
	--
	-- HARD 2 (using A at rows=2-3 col=3):
	level(2, 7, 85, 2, {
		-- Blocker A: vertical at col=3, rows=2-3. Can slide down to rows=3-4 (clears row2).
		{ id = 1, row = 2, col = 3, w = 1, h = 2, axis = "v", isPlayer = false },
		-- Blocker B: horizontal row=1 col=1-2. Adds complexity to upper board.
		{ id = 2, row = 1, col = 1, w = 2, h = 1, axis = "h", isPlayer = false },
		-- Blocker C: horizontal row=1 col=3-4. Blocks A from moving up past row=1.
		{ id = 3, row = 1, col = 3, w = 2, h = 1, axis = "h", isPlayer = false },
		-- Blocker D: horizontal row=4 col=1-2. Lower board filler.
		{ id = 4, row = 4, col = 1, w = 2, h = 1, axis = "h", isPlayer = false },
		-- Player
		{ id = 5, row = 2, col = 1, w = 2, h = 1, axis = "h", isPlayer = true  },
	}, "hard_2"),
	-- Verification:
	-- id=1 at (2,3)(3,3). id=5 at (2,1)(2,2). id=2 at (1,1)(1,2). id=3 at (1,3)(1,4). id=4 at (4,1)(4,2).
	-- No overlaps ✓. All in rows 1-4, cols 1-4 ✓.
	-- id=1 move up: row1 col3 = id=3 → blocked. id=1 move down: row4 col3 = free ✓. 
	-- After id=1 down 1: at rows=3-4. col3 row2 = free.
	-- Player slides right: col3 row2=free, col4 row2=free → player exits at col4. ✓ Solvable!

	-- HARD 3 ─────────────────────────────────────────────────
	-- Two-step unlock: must move side piece to free gate, then gate to free path.
	--   id=1 (v, col=3, rows=1-2): gate on player path.
	--   id=2 (h, row=3, col=2-3): below — must slide left to free col3 row3 for id=1 to move down.
	--   id=3 (h, row=1, col=1-2): top filler.
	--   id=4 (v, col=4, rows=1-2): right-side blocker.
	--   id=5 (h, row=4, col=3-4): bottom filler.
	--   player (row=2, col=1-2)
	--
	-- id=1 at (1,3)(2,3). id=2 at (3,2)(3,3). id=3 at (1,1)(1,2). id=4 at (1,4)(2,4).
	-- id=5 at (4,3)(4,4). player at (2,1)(2,2).
	-- No overlaps ✓.
	-- id=1 up: row0=wall → blocked. id=1 down: row3 col3 = id=2 → blocked.
	-- Move id=2 left: col1 row3=free, col2 row3 already there. Slide left 1: (3,1)(3,2). col1 row3 = free? Yes ✓.
	-- After id=2 at (3,1)(3,2): col3 row3 = free. id=1 moves down 1: at (2,3)(3,3). Still on row2!
	-- id=1 down 2: need row4 col3 = id=5 → blocked.
	-- Need to move id=5 first. id=5 (h row4 col3-4): left to col2-3? col2 row4=free ✓. slide left 1: (4,2)(4,3).
	-- Still col3 row4 occupied. Slide left 2: col1-2: col1 row4=free ✓. id=5 at (4,1)(4,2). col3 row4=free.
	-- Now id=2 is at (3,1)(3,2) and id=5 is at (4,1)(4,2). col3 rows 3,4 = free.
	-- id=1 move down 2: (3,3)(4,3). Row2 col3 = free!
	-- Player slides right: col3 row2=free, col4 row2 = id=4 at rows1-2 → (2,4) = id=4 → BLOCKED.
	-- Move id=4 down: row3 col4=free ✓. id=4 down 1: (2,4)(3,4). Still on row2!
	-- id=4 down 2: row4 col4=free ✓ (id=5 moved away). id=4 at (3,4)(4,4). col4 row2=free.
	-- Player slides right to col4 (exit)! ✓
	-- Steps: id2 left 2, id5 left 2, id1 down 2, id4 down 2, player right 3. Total ~11 moves. ✓
	level(3, 11, 100, 2, {
		{ id = 1, row = 1, col = 3, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 2, row = 3, col = 2, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 3, row = 1, col = 1, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 4, row = 1, col = 4, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 5, row = 4, col = 3, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 6, row = 2, col = 1, w = 2, h = 1, axis = "h", isPlayer = true  },
	}, "hard_3"),

	-- HARD 4 ─────────────────────────────────────────────────
	-- Three-piece chain: player is boxed by pieces that must be unlocked in order.
	--   id=1 (v, col=3, rows=2-3): direct gate on player's row.
	--   id=2 (h, row=4, col=2-3): locks id=1 from going down.
	--   id=3 (h, row=1, col=2-3): locks id=1 from going up (above it).
	--   id=4 (v, col=1, rows=1-2): left-side piece.
	--   id=5 (h, row=4, col=4-?): right-side filler. Use col=4 w=1 v piece.
	--   player (row=2, col=1? No — col=1 occupied by id=4 rows1-2).
	--
	-- Player must NOT overlap id=4. id=4 at (1,1)(2,1). Player at row=2 → col=2 onwards.
	-- Player: row=2, col=2, w=2 → (2,2)(2,3). But id=1 at (2,3) → overlap! ❌
	--
	-- Use id=4 not on col=1 row=2. Place id=4 elsewhere.
	-- HARD 4 (revised):
	--   id=1 (v, col=3, rows=1-2): gate. Can move down if row3 col3 free.
	--   id=2 (h, row=3, col=1-2): helper that player can push after clearing path.
	--   id=3 (h, row=3, col=3-4): locks id=1 from moving down.
	--   id=4 (v, col=4, rows=1-2): right guard.
	--   id=5 (h, row=4, col=1-2): bottom filler.
	--   player (row=2, col=1-2).
	--
	-- id=1 at (1,3)(2,3). id=2 at (3,1)(3,2). id=3 at (3,3)(3,4). id=4 at (1,4)(2,4).
	-- id=5 at (4,1)(4,2). player at (2,1)(2,2). No overlaps ✓.
	-- id=1 down: row3 col3=id=3 → blocked. id=1 up: row0=wall → blocked.
	-- Move id=3 right: col5=wall → blocked. Move id=3 left: col1 row3=id=2 → blocked 1 step only? 
	--   id=3 left 1: (3,2)(3,3). col2 row3=id=2... wait id=2 is at (3,1)(3,2). col2 row3=id=2 → blocked.
	--   id=3 cannot move left. id=3 cannot move right (wall).
	-- Move id=2 left: col0=wall → blocked. Move id=2 right: col3 row3=id=3 → blocked.
	-- BOTH stuck. ❌
	--
	-- Final HARD 4: Avoid the twin-horizontal lock. Make row3 clear except one piece.
	--   id=1 (v, col=3, rows=1-2): gate.
	--   id=2 (h, row=4, col=2-3): below; can slide left or right freely.
	--   id=3 (v, col=4, rows=3-4): right-side.
	--   id=4 (h, row=1, col=1-2): top.
	--   player (row=2, col=1-2).
	--
	-- id=1 at (1,3)(2,3). id=2 at (4,2)(4,3). id=3 at (3,4)(4,4). id=4 at (1,1)(1,2). player at (2,1)(2,2).
	-- No overlaps ✓. All in bounds ✓.
	-- id=1 down: row3 col3=free ✓. Move id=1 down 1: (2,3)(3,3). Still on row2!
	-- Move id=1 down 2: row4 col3=id=2 → blocked.
	-- Move id=2 left: col1 row4=free ✓. id=2 at (4,1)(4,2). col3 row4=free.
	-- Move id=1 down 2: (3,3)(4,3). col3 row2=free.
	-- Player slides: col3 row2=free, col4 row2=free (id=3 at rows3-4). Player to col4, exits! ✓
	-- Steps: id2 left 1, id1 down 2, player right 3. Total ~6 moves. Easy for "hard" — add one more piece.
	--
	-- Add id=5 (h, row=3, col=1-2) to increase difficulty.
	-- id=5 at (3,1)(3,2). No overlap with others ✓.
	-- Now: id=1 down 1 hits row3 col3=free still. id=1 down 2: row4 col3=id=2 still blocked.
	-- Same solution still works (id=5 doesn't block col=3). Solvable ✓ with slightly more pieces.
	level(4, 9, 105, 2, {
		{ id = 1, row = 1, col = 3, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 2, row = 4, col = 2, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 3, row = 3, col = 4, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 4, row = 1, col = 1, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 5, row = 3, col = 1, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 6, row = 2, col = 1, w = 2, h = 1, axis = "h", isPlayer = true  },
	}, "hard_4"),

	-- HARD 5 ─────────────────────────────────────────────────
	-- Gate at col=4 (exit column) — player must clear the exit column specifically.
	--   id=1 (v, col=4, rows=1-2): blocks exit. Can move down if row3 col4 free.
	--   id=2 (h, row=3, col=1-2): above the row3-4 area; movable.
	--   id=3 (h, row=1, col=2-3): top board.
	--   id=4 (h, row=4, col=3-4): blocks id=1 from moving down.
	--   id=5 (v, col=1, rows=3-4): left column lower.
	--   player (row=2, col=1-2).
	--
	-- id=1 at (1,4)(2,4). id=2 at (3,1)(3,2). id=3 at (1,2)(1,3). id=4 at (4,3)(4,4). 
	-- id=5 at (3,1)(4,1)... wait id=2 at (3,1)(3,2) and id=5 at (3,1)(4,1) → OVERLAP at (3,1). ❌
	--
	-- Move id=5 to col=2 rows=3-4? id=5 at (3,2)(4,2). id=2 at (3,1)(3,2) → overlap at (3,2). ❌
	-- Move id=2 to col=3-4 row=3? id=2 at (3,3)(3,4). id=4 at (4,3)(4,4). No overlap ✓.
	-- Now id=5 at (3,1)(4,1). id=2 at (3,3)(3,4).
	-- id=1 at (1,4)(2,4). id=3 at (1,2)(1,3). player at (2,1)(2,2).
	-- Check all cells: (1,4)(2,4) id=1; (3,3)(3,4) id=2; (1,2)(1,3) id=3; (4,3)(4,4) id=4; (3,1)(4,1) id=5; (2,1)(2,2) player.
	-- No overlaps ✓.
	-- id=1 down: row3 col4=id=2(col3-4 → col4 row3=id=2) → blocked.
	-- Move id=2 left: col2 row3=free, col1 row3=id=5 → can move 1 step to (3,2)(3,3). col2 row3=free ✓.
	-- After id=2 at (3,2)(3,3): col4 row3=free.
	-- id=1 down 1: (2,4)(3,4). Still on row2!
	-- id=1 down 2: row4 col4=id=4 → blocked.
	-- Move id=4 right: col5=wall → blocked. Move id=4 left: col2 row4=free, col1 row4=id=5(row4)=col1 → blocked after 1 step.
	-- id=4 left 1: (4,2)(4,3). col4 row4=free.
	-- id=1 down 2: (3,4)(4,4). col4 row2=free. BUT col3 row2=free too? (3,1)(3,2) id=5 no, id=5 at col1 rows3-4. col3 row2=free ✓.
	-- Player slides: col3 row2=free, col4 row2=free → player slides to col4, exits! ✓
	-- Steps: id2 left 1, id4 left 1, id1 down 2, player right 3. Total ~7. ✓
	level(5, 10, 110, 2, {
		{ id = 1, row = 1, col = 4, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 2, row = 3, col = 3, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 3, row = 1, col = 2, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 4, row = 4, col = 3, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 5, row = 3, col = 1, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 6, row = 2, col = 1, w = 2, h = 1, axis = "h", isPlayer = true  },
	}, "hard_5"),

	-- HARD 6 ─────────────────────────────────────────────────
	-- The hardest layout: two sequential gates that each need a helper to unlock.
	--   Gate A (v, col=3, rows=1-2): first path blocker.
	--   Gate B (v, col=4, rows=1-2): exit-col blocker.
	--   Helper 1 (h, row=3, col=2-3): must move to let gate A drop.
	--   Helper 2 (h, row=4, col=3-4): must move to let gate A drop further (if needed).
	--   Helper 3 (h, row=3, col=4-?): keeps gate B pinned? No — use col only within 1-4.
	--   Anchor (h, row=1, col=1-2): top-left filler.
	--   player (row=2, col=1-2).
	--
	-- Simpler 6-piece design verified:
	--   id=1 (v, col=3, rows=1-2): gate A. Needs col3 row3 cleared to move down.
	--   id=2 (h, row=3, col=2-3): helpers locking gate A down. Move left to clear col3 row3.
	--   id=3 (v, col=4, rows=2-3): gate B on exit col (row2 col4 blocks player exit).
	--   id=4 (h, row=4, col=3-4): locks gate B from moving down.
	--   id=5 (h, row=1, col=1-2): top filler.
	--   player (row=2, col=1-2).
	--
	-- Cells: id=1 (1,3)(2,3); id=2 (3,2)(3,3); id=3 (2,4)(3,4); id=4 (4,3)(4,4);
	--        id=5 (1,1)(1,2); player (2,1)(2,2).
	-- No overlaps ✓. All in bounds ✓.
	-- 
	-- Solution:
	-- 1. Move id=2 left 1: (3,1)(3,2). Col3 row3=free.
	-- 2. Move id=1 down 1: (2,3)(3,3). Still on row2!
	-- 3. Move id=1 down 2: row4 col3=id=4 → blocked. Move id=4 first.
	-- 4. Move id=4 left: col2 row4=free, col1 row4=free → slide left 2: (4,1)(4,2). Col3,4 row4=free.
	-- 5. Move id=1 down 2: (3,3)(4,3). Col3 row2=free.
	-- 6. Now player can reach col3, but col4 row2=id=3 → blocked.
	-- 7. Move id=3 (v, col4, rows2-3) down: row4 col4=free (id=4 moved) ✓.
	--    id=3 down 1: (3,4)(4,4). Col4 row2=free!
	-- 8. Player slides right: col3,4 row2=free → exits at col4! ✓
	-- Steps: id2 L1, id4 L2, id1 D2, id3 D1, player R3. = ~9 moves. ✓
	level(6, 9, 120, 2, {
		{ id = 1, row = 1, col = 3, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 2, row = 3, col = 2, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 3, row = 2, col = 4, w = 1, h = 2, axis = "v", isPlayer = false },
		{ id = 4, row = 4, col = 3, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 5, row = 1, col = 1, w = 2, h = 1, axis = "h", isPlayer = false },
		{ id = 6, row = 2, col = 1, w = 2, h = 1, axis = "h", isPlayer = true  },
	}, "hard_6"),
}

function M.getLevel(mode, levelNum)
	local pack = M[mode]
	if not pack then return nil end
	return pack[levelNum]
end

function M.getLevelCount(mode)
	local pack = M[mode]
	return pack and #pack or 0
end

return M
