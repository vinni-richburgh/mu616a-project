// Copyright (C) 2026  Vinni Richburgh.

This initial draft was implemented in Csound only.
Way too slow at iterating over the board.

<CsoundSynthesizer>
<CsOptions>
-odac
</CsOptions>
; ==============================================
<CsInstruments>

sr	= 44100
ksmps	= 4096
;nchnls	= 2
0dbfs	= 1


#define GRID_SIZE_X # 16 #
#define GRID_SIZE_Y # 16 #

#define ALIVE # 1 #
#define DEAD # 0 #

#define EPSILON # .0001 #
#define EQUAL_APPROX(A'B) # (abs:k($A - $B) < $EPSILON) #


seed(0)


instr 1
	current_grid:k[][] = init:k($GRID_SIZE_X, $GRID_SIZE_Y)
	next_grid:k[][] = current_grid

#define VIVE(X'Y) # current_grid[$X][$Y] = init:k($ALIVE) #
; glider
$VIVE(15'5)
$VIVE(15'6)
$VIVE(15'7)
;
$VIVE(13'7)
$VIVE(13'6)

; stick
$VIVE(10'10)
$VIVE(10'11)
$VIVE(10'12)

; another stick
;$VIVE(30'1)
;$VIVE(30'2)
;$VIVE(30'3)


initialized:k = init:k(0)

	; Iterating over all cells.
	i:k = 0
	while i < ($GRID_SIZE_X * $GRID_SIZE_Y) do
		x:k = i % $GRID_SIZE_X
		y:k = floor:k(i / $GRID_SIZE_X)

		alive_neighbors:k = 0

		; Iterating over neighbors.
		x_offset:k = -1
		while x_offset <= 1 do

			y_offset:k = -1
			while y_offset <= 1 do
				x_neighbor:k = x + x_offset
				y_neighbor:k = y + y_offset

				if x_neighbor >= 0 && x_neighbor < $GRID_SIZE_X && y_neighbor >= 0 && y_neighbor < $GRID_SIZE_Y \
						&& !($EQUAL_APPROX(x_offset'0) && $EQUAL_APPROX(y_offset'0)) then

					if $EQUAL_APPROX(current_grid[x_neighbor][y_neighbor]'$ALIVE) then
						alive_neighbors += 1
					endif
				endif

				if alive_neighbors > 3 then
					goto(enough) ; Breaking the loop early.
				endif

				y_offset += 1
			od

			x_offset += 1
		od

enough:
		cell:k = current_grid[x][y]
		;
		if cell == $ALIVE && alive_neighbors < 2 then
			next_grid[x][y] = $DEAD
		elseif cell == $ALIVE && alive_neighbors >= 2 && alive_neighbors <= 3 then
			next_grid[x][y] = $ALIVE
		elseif cell == $ALIVE && alive_neighbors > 3 then
			next_grid[x][y] = $DEAD
		elseif cell == $DEAD && alive_neighbors == 3 then
			next_grid[x][y] = $ALIVE
		else
			next_grid[x][y] = cell
		endif

		if initialized == 0 then
			next_grid[x][y] = random:k(0, 1) > .5 ? $DEAD : $ALIVE
		endif

		i += 1
	od

	initialized = 1
	printarray(current_grid, "%.0f")
	current_grid = next_grid

	signal:a = 0

	i = 0
	while i < $GRID_SIZE_X do
		column:k[] = getcol:k[](current_grid, i)
		;
		spectrum:f = tab2pvs:f(column)
			spectrum_smooth:f = pvsmooth:f(spectrum, .5, .5)
			spectrum = spectrum_smooth
			;
			scaled_spectrum:f = pvscale:f(spectrum, .5)
			spectrum = scaled_spectrum
		;
		signal += pvsynth:a(spectrum)

		i += 1
	od

	signal /= $GRID_SIZE_X

	out(signal)
endin
turnon(1, 0)


</CsInstruments>
</CsoundSynthesizer>
