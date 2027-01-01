VermilionDock_Script:
	call EnableAutoTextBoxDrawing
	CheckEventHL EVENT_STARTED_WALKING_OUT_OF_DOCK
	jr nz, .walking_out_of_dock
	CheckEventReuseHL EVENT_GOT_HM01
	ret z
	ld a, [wDestinationWarpID]
	cp $1
	ret nz
	CheckEventReuseHL EVENT_SS_ANNE_LEFT
	jp z, VermilionDockSSAnneLeavesScript
	SetEventReuseHL EVENT_STARTED_WALKING_OUT_OF_DOCK
	call Delay3
	ld hl, wd730
	set 7, [hl]
	ld hl, wSimulatedJoypadStatesEnd
	ld a, D_UP
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ld a, $3
	ld [wSimulatedJoypadStatesIndex], a
	xor a
	ld [wSpritePlayerStateData2MovementByte1], a
	ld [wOverrideSimulatedJoypadStatesMask], a
	dec a
	ld [wJoyIgnore], a
	ret
.walking_out_of_dock
	CheckEventAfterBranchReuseHL EVENT_WALKED_OUT_OF_DOCK, EVENT_STARTED_WALKING_OUT_OF_DOCK
	ret nz
	ld a, [wSimulatedJoypadStatesIndex]
	and a
	ret nz
	ld [wJoyIgnore], a
	SetEventReuseHL EVENT_WALKED_OUT_OF_DOCK
	ret

VermilionDockSSAnneLeavesScript:
	SetEventForceReuseHL EVENT_SS_ANNE_LEFT
	ld a, $ff
	ld [wJoyIgnore], a
	call VermilionDock_UpdateEdges
	call StopAllMusic
	ld c, BANK(Music_Surfing)
	ld a, MUSIC_SURFING
	call PlayMusic
	farcall LoadSmokeTileFourTimes
	xor a
	ld [wSpritePlayerStateData1ImageIndex], a
	ld c, 120
	call VermilionDock_DelayFramesWithEdges
	ld b, $9c
	call CopyScreenTileBufferToVRAM
	call VermilionDock_UpdateEdges
	xor a
	; Avoid overlapping the background and window tile-map transfers.
	ldh [hAutoBGTransferEnabled], a
	call VermilionDock_PrepareWater
	hlcoord 0, 10
	ld bc, SCREEN_WIDTH * 6
	ld a, $5e ; counter-scrolled water tile
	call FillMemory
	ld a, 1
	ldh [hAutoBGTransferEnabled], a
	ld c, 3
	call VermilionDock_DelayFramesWithEdges
	xor a
	ldh [hAutoBGTransferEnabled], a
	; Start the extra VBlank work only after the window map is complete.
	ld a, $80
	ldh [hSSAnneWaterTarget], a
	call DelayFrame
	call VermilionDock_UpdateEdges
	xor a
	ld [wSSAnneSmokeDriftAmount], a
	ldh [rOBP1], a
	call UpdateGBCPal_OBP1
	ld a, 88
	ld [wSSAnneSmokeX], a
	ld hl, wMapViewVRAMPointer
	ld c, [hl]
	inc hl
	ld b, [hl]
	push bc
	push hl
	ld a, SFX_SS_ANNE_HORN
	call PlaySoundWaitForCurrent
	ld a, $ff
	ld [wUpdateSpritesEnabled], a
	ld d, $0
	call VermilionDock_SyncScrollWithLY
	ld e, $8
.shift_columns_up
	ld hl, $2
	add hl, bc
	ld a, l
	ld [wMapViewVRAMPointer], a
	ld a, h
	ld [wMapViewVRAMPointer + 1], a
	push hl
	push de
	call ScheduleEastColumnRedraw
	call VermilionDock_EmitSmokePuff
	pop de
	ld b, $10
	call VermilionDock_AnimSmokePuffDriftRight
	call VermilionDock_UpdateEdges
.drift_delay
	ld c, $8
.delay_between_drifts
	call VermilionDock_SyncScrollWithLY
	dec c
	jr z, .advance_scroll
	ldh a, [hMovingBGTilesCounter1]
	cp 19
	jr nz, .delay_between_drifts
	call VermilionDock_UpdateEdges
	jr .delay_between_drifts
.advance_scroll
	inc d
	call VermilionDock_AdvanceWaterScroll
	dec b
	jr z, .finish_columns
	call VermilionDock_AnimSmokePuffDriftRight
	call VermilionDock_UpdateEdges
	jr .drift_delay
.finish_columns
	pop bc
	dec e
	jr nz, .shift_columns_up
	xor a
	ldh [rWY], a
	ldh [hWY], a
	call VermilionDock_EraseSSAnne
	ld a, $90
	ldh [hWY], a
	ld a, $1
	ld [wUpdateSpritesEnabled], a
	pop hl
	pop bc
	ld [hl], b
	dec hl
	ld [hl], c
	call LoadPlayerSpriteGraphics
	xor a
	ldh [hSSAnneWaterTarget], a
	ld hl, wNumberOfWarps
	dec [hl]
	ret

; Called at the end of LoadMapHeader, so it covers every way of loading the dock.
LoadWildDataAndDepartedDock::
	callfar MissingNoLoadWildData
	ld a, [wCurMap]
	cp VERMILION_DOCK
	ret nz
	CheckEvent EVENT_SS_ANNE_LEFT
	ret z
	ld a, LOW(VermilionDockEmpty_Blocks)
	ld [wCurMapDataPtr], a
	ld a, HIGH(VermilionDockEmpty_Blocks)
	ld [wCurMapDataPtr + 1], a
	ld a, 1 ; keep the exit, but the ship's door is gone
	ld [wNumberOfWarps], a
	ret

VermilionDock_PrepareWater:
	ld a, [wMovingBGTilesCounter2]
	ldh [hSSAnneWaterCycle], a
	xor a
	ldh [hSSAnneWaterApplied], a
	ld de, vTileset tile $14
	ld hl, vTileset tile $5e
	lb bc, BANK(VermilionDock_PrepareWater), 1
	call CopyVideoData

	hlcoord 0, 10
	ld bc, SCREEN_WIDTH * 6
.replace_water
	ld a, [hl]
	cp $14
	jr nz, .not_water
	ld [hl], $5e
.not_water
	; The gangway's tip is inside the scrolling band, so drop it as the ship
	; leaves instead of letting it sail away too.
	cp $1b
	jr z, .gangway_tip
	cp $2b
	jr nz, .next
.gangway_tip
	ld [hl], $09
.next
	inc hl
	dec bc
	ld a, b
	or c
	jr nz, .replace_water

	hlcoord 0, 10
	ld a, l
	ldh [hVBlankCopyBGSource], a
	ld a, h
	ldh [hVBlankCopyBGSource + 1], a
	hlbgcoord 0, 10
	ld a, l
	ldh [hVBlankCopyBGDest], a
	ld a, h
	ldh [hVBlankCopyBGDest + 1], a
	ld a, 6
	ldh [hVBlankCopyBGNumRows], a
	jp DelayFrame

; Called from wait loops so the hull keeps animating behind menus and text.
VermilionDock_AnimateDockedShipWater::
	ld a, [wCurMap]
	cp VERMILION_DOCK
	ret nz
	; The tileset is only safe to write while its water tile is animating.
	ldh a, [hTileAnimations]
	and a
	ret z
	CheckEvent EVENT_SS_ANNE_LEFT
	ret nz
	; Wait for VRAM (under one scanline). Giving up instead can starve loops
	; that always poll at the same point in the frame.
.wait_for_tile_read
	di
	ldh a, [rSTAT]
	and 2
	jr z, .read_water
	ei
	jr .wait_for_tile_read
.read_water
	ld a, [vTileset tile $14 + 1]
	ld b, a
	ld a, [vTileset tile $02 + 1]
	ei
	cp b ; the first hull row is all water
	ret z
	; The map ID changes before the graphics do, so confirm the dock tileset
	; is loaded using bytes the edge updater never writes.
.wait_for_signature_read
	di
	ldh a, [rSTAT]
	and 2
	jr z, .read_signature
	ei
	jr .wait_for_signature_read
.read_signature
	ld a, [vTileset tile $04 + 8]
	cp $7b
	jr nz, .wrong_tileset
	ld a, [vTileset tile $05 + 4]
	cp $89
	jr nz, .wrong_tileset
	ei
	jr VermilionDock_UpdateEdges
.wrong_tileset
	ei
	ret

VermilionDock_DelayFramesWithEdges:
	call DelayFrame
	call VermilionDock_UpdateEdges
	dec c
	jr nz, VermilionDock_DelayFramesWithEdges
	ret

VermilionDock_UpdateEdges:
	push bc
	push de
	push hl
	farcall VermilionDock_UpdateEdgeTiles
	pop hl
	pop de
	pop bc
	ret

VermilionDock_AdvanceWaterScroll:
	push bc
	push hl
	di
	ld hl, vTileset tile $5e
	ld b, 16
.wait_for_hblank
	ldh a, [rSTAT]
	and 2
	jr nz, .wait_for_hblank
	ld a, [hl]
	rrca
	ld [hli], a
	dec b
	jr nz, .wait_for_hblank
	ld a, d
	and 7
	ldh [hSSAnneWaterApplied], a
	or $80
	ldh [hSSAnneWaterTarget], a
.finished
	ei
	pop hl
	pop bc
	ret

VermilionDock_UpdateWaterTile::
	ldh a, [rLY]
	cp 144
	ret c
	cp 150
	ret nc

	ldh a, [hSSAnneWaterTarget]
	and 7
	ld b, a
	ldh a, [hSSAnneWaterApplied]
	ld c, a
	ld a, b
	sub c
	and 7
	ld d, a
	ld a, [wMovingBGTilesCounter2]
	ld b, a
	ldh a, [hSSAnneWaterCycle]
	cp b
	jr z, .rotate
	ld a, b
	and 4
	jr nz, .water_left
	inc d
	jr .rotate
.water_left
	dec d
.rotate
	ld a, d
	and 7
	jr z, .done
	cp 5
	jr c, .right
	ld b, a
	ld a, 8
	sub b
	ld b, a
	ld hl, vTileset tile $5e
	ld c, 16
.left_byte
	ld a, [hl]
	ld d, b
.left_bit
	rlca
	dec d
	jr nz, .left_bit
	ld [hli], a
	dec c
	jr nz, .left_byte
	jr .done
.right
	ld b, a
	ld hl, vTileset tile $5e
	ld c, 16
.right_byte
	ld a, [hl]
	ld d, b
.right_bit
	rrca
	dec d
	jr nz, .right_bit
	ld [hli], a
	dec c
	jr nz, .right_byte
.done
	ldh a, [hSSAnneWaterTarget]
	and 7
	ldh [hSSAnneWaterApplied], a
	ld a, [wMovingBGTilesCounter2]
	ldh [hSSAnneWaterCycle], a
	ret

VermilionDock_AnimSmokePuffDriftRight:
	push bc
	push de
	ld hl, wShadowOAMSprite04XCoord
	ld a, [wSSAnneSmokeDriftAmount]
	swap a
	ld c, a
	ld de, 4
.drift_loop
	inc [hl]
	inc [hl]
	add hl, de
	dec c
	jr nz, .drift_loop
	pop de
	pop bc
	ret

VermilionDock_EmitSmokePuff:
; new smoke puff above the S.S. Anne's front smokestack
	ld a, [wSSAnneSmokeX]
	sub 16
	ld [wSSAnneSmokeX], a
	ld c, a
	ld b, 100 ; Y
	ld a, [wSSAnneSmokeDriftAmount]
	inc a
	ld [wSSAnneSmokeDriftAmount], a
	ld a, $1
	ld de, VermilionDockOAMBlock
	call WriteOAMBlock
	ret

VermilionDockOAMBlock:
	; tile id, attribute
	db $fc, $10
	db $fd, $10
	db $fe, $10
	db $ff, $10

VermilionDock_SyncScrollWithLY:
	ld h, d
	ld l, $50
	call .sync_scroll_ly
	ld h, $0
	ld l, $80
.sync_scroll_ly
	ldh a, [rLY]
	cp l
	jr nz, .sync_scroll_ly
	ld a, h
	ldh [rSCX], a
.wait_for_ly_match
	ldh a, [rLY]
	cp h
	jr z, .wait_for_ly_match
	ret

VermilionDock_EraseSSAnne:
; Fill the area the S.S. Anne occupies in BG map 0 with water tiles.
	ld hl, wVermilionDockTileMapBuffer
	ld bc, wVermilionDockTileMapBufferEnd - wVermilionDockTileMapBuffer
	ld a, $14 ; water tile
	call FillMemory
	hlbgcoord 0, 10
	ld de, wVermilionDockTileMapBuffer
	lb bc, BANK(wVermilionDockTileMapBuffer), 12
	call CopyVideoData

; Replace the blocks of the lower half of the ship with water blocks. This
; leaves the upper half alone, but that doesn't matter because replacing any of
; the blocks is unnecessary because the blocks the ship occupies are south of
; the player and won't be redrawn when the player automatically walks north and
; exits the map. This code could be removed without affecting anything.
	hlowcoord 5, 2, VERMILION_DOCK_WIDTH
	ld a, $d ; water block
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a

	ld a, SFX_SS_ANNE_HORN
	call PlaySound
	ld c, 120
	call DelayFrames
	ret

VermilionDock_TextPointers:
	def_text_pointers
	dw_const VermilionDockUnusedText, TEXT_VERMILIONDOCK_UNUSED
	dw_const VermilionDockTruckText,  TEXT_VERMILIONDOCK_TRUCK

VermilionDockUnusedText:
	text_far _VermilionDockUnusedText
	text_end
	
VermilionDockTruckText:
	text_far _VermilionDockTruckText
	text_end
