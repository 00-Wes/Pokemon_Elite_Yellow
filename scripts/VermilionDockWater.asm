VermilionDock_UpdateEdgeTiles::
	; Before the ship sails, match the normally animated water tile.
	ld hl, vTileset tile $14 + 1
	ldh a, [hSSAnneWaterTarget]
	bit 7, a
	jr z, .wait_for_hblank
	ld hl, vTileset tile $5e + 1
.wait_for_hblank
	di
	ldh a, [rSTAT]
	and 3
	jr nz, .retry_read
	ld a, [hl]
	ld b, a
	ldh a, [rLY]
	ld h, a
	ldh a, [hMovingBGTilesCounter1]
	ld c, a
	ld a, [wMovingBGTilesCounter2]
	ld d, a
	ei
	ld a, h
	cp 128
	jr c, .find_phase
	cp 144
	jr nc, .find_phase
	ld a, c
	cp 19
	jr nz, .find_phase
	ld a, d
	inc a
	and 4
	ld a, b
	jr nz, .next_water_left
	rrca
	jr .next_water_ready
.next_water_left
	rlca
.next_water_ready
	ld b, a
	jr .find_phase
.retry_read
	ei
	jr .wait_for_hblank
.find_phase
	ld a, $3c
	ld c, 0
.phase_loop
	cp b
	jr z, .phase_found
	rrca
	inc c
	ld h, a
	ld a, c
	cp 8
	jr z, .invalid_phase
	ld a, h
	jr .phase_loop
.invalid_phase
	; Before sailing this also runs inside DelayFrame, where printing would recurse.
	ldh a, [hSSAnneWaterTarget]
	bit 7, a
	ret z
	ld hl, .phase_error_text
	jp PrintText
.phase_error_text
	text "S.S. ANNE water"
	line "animation error."
	done
.phase_found
	ld hl, SSAnneEdgeFrames
	ld de, SS_ANNE_EDGE_ROWS * 3
	ld a, c
	and a
	jr z, .copy
.next_frame
	add hl, de
	dec a
	jr nz, .next_frame
.copy
	ld c, SS_ANNE_EDGE_ROWS / 4
.wait_for_drawing
	ldh a, [rSTAT]
	and 2
	jr z, .wait_for_drawing
	di
	ldh a, [rSTAT]
	and 2
	jr z, .retry
.wait_for_hblank_batch
	ldh a, [rSTAT]
	and 2
	jr nz, .wait_for_hblank_batch
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [hli]
.write1
	ld [de], a
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [hli]
.write2
	ld [de], a
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [hli]
.write3
	ld [de], a
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [hli]
.write4
	ld [de], a
	ei
	dec c
	jr nz, .wait_for_drawing
.finished
	ret
.retry
	ei
	jr .wait_for_drawing

DEF SS_ANNE_EDGE_ROWS EQU 116

MACRO ss_anne_edge
	dw vTileset + \1 * 16 + \2 * 2 + 1
	db (\4 & (~\3 & $ff)) | (((\5 >> SS_ANNE_EDGE_PHASE) | (\5 << (8 - SS_ANNE_EDGE_PHASE))) & \3 & $ff)
ENDM

SSAnneEdgeFrames:
DEF SS_ANNE_EDGE_PHASE = 0
REPT 8
	INCLUDE "data/tilesets/ss_anne_edge_rows.asm"
	; Pad each frame to a whole four-row HBlank batch.
	ss_anne_edge $02, 0, $ff, $3c, $3c
	ss_anne_edge $02, 0, $ff, $3c, $3c
	REDEF SS_ANNE_EDGE_PHASE = SS_ANNE_EDGE_PHASE + 1
ENDR
PURGE ss_anne_edge
