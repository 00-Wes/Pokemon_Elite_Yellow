AnimateWaterTile::
	ld hl, vTileset tile $14
	ld c, $10

	ld a, [wMovingBGTilesCounter2]
	inc a
	and 7
	ld [wMovingBGTilesCounter2], a

	and 4
	jr nz, .left
.right
	ld a, [hl]
	rrca
	ld [hli], a
	dec c
	jr nz, .right
	jr .done
.left
	ld a, [hl]
	rlca
	ld [hli], a
	dec c
	jr nz, .left
.done
	ld a, [wCurMap]
	cp VERMILION_DOCK
	call z, AnimateDockPostTile

	ldh a, [hTileAnimations]
	rrca
	ret nc

	xor a
	ldh [hMovingBGTilesCounter1], a
	ret

; Menus can push VBlank work into the next frame, when VRAM is sometimes locked.
MACRO wait_for_vram
.wait\@
	ldh a, [rSTAT]
	and %10
	jr nz, .wait\@
ENDM

; \1 = row, \2 = water pixels, \3 = the post's original high byte
MACRO dock_post_row
	wait_for_vram
	ld a, [vTileset tile $14 + \1 * 2 + 1]
	and \2
	or \3 & ~(\2) & $ff
	ld [vTileset tile $31 + \1 * 2 + 1], a
ENDM

; Copy the sea into the water around and below the dock posts.
AnimateDockPostTile:
	; The map ID changes before the graphics do.
	wait_for_vram
	ld a, [vTileset tile $31]
	cp $3c
	ret nz
	ld a, [vTileset tile $31 + 2]
	cp $66
	ret nz
	dock_post_row 0, $c3, $3c
	dock_post_row 1, $81, $c3
	dock_post_row 2, $81, $66
	dock_post_row 3, $81, $ff
	dock_post_row 4, $81, $c3
	dock_post_row 5, $81, $c3
	dock_post_row 6, $ff, $bf
	dock_post_row 7, $ff, $dc
	ret

AnimateFlowerTile::
	xor a
	ldh [hMovingBGTilesCounter1], a

	ld a, [wMovingBGTilesCounter2]
	and 3
	cp 2
	ld hl, FlowerTile1
	jr c, .copy
	ld hl, FlowerTile2
	jr z, .copy
	ld hl, FlowerTile3
.copy
	ld de, vTileset tile $03
	ld c, $10
.loop
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .loop
	ret

FlowerTile1: INCBIN "gfx/tilesets/flower/flower1.2bpp"
FlowerTile2: INCBIN "gfx/tilesets/flower/flower2.2bpp"
FlowerTile3: INCBIN "gfx/tilesets/flower/flower3.2bpp"