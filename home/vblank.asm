VBlank::

	push af
	push bc
	push de
	push hl

	ldh a, [rVBK] ; vram bank
	push af
	xor a
	ldh [rVBK], a ; reset vram bank to 0

	ldh a, [hLoadedROMBank]
	ld [wVBlankSavedROMBank], a

	ldh a, [hSCX]
	ldh [rSCX], a
	ldh a, [hSCY]
	ldh [rSCY], a

	ld a, [wDisableVBlankWYUpdate]
	and a
	jr nz, .ok
	ldh a, [hWY]
	ldh [rWY], a
.ok

	ldh a, [hSSAnneWaterTarget]
	bit 7, a
	jr z, .normalWater
	ldh a, [hRedrawRowOrColumnMode]
	ld b, a
	ldh a, [hVBlankCopySize]
	or b
	jr z, .updateSceneWater
	call RedrawRowOrColumn
	call VBlankCopy
	; Defer tile animation until VBlank has room.
	ldh a, [hTileAnimations]
	and a
	jr z, .normalWater
	ldh a, [hMovingBGTilesCounter1]
	cp 19
	jr nc, .normalWater
.updateSceneWater
	call UpdateMovingBgTiles
	farcall VermilionDock_UpdateWaterTile
.normalWater
	call AutoBgMapTransfer
	call VBlankCopyBgMap
	call RedrawRowOrColumn
	call VBlankCopy
	call VBlankCopyDouble
	ldh a, [hSSAnneWaterTarget]
	bit 7, a
	call z, UpdateMovingBgTiles
	call hDMARoutine
;	ld a, BANK(PrepareOAMData)
;	ldh [hLoadedROMBank], a
;	ld [MBC1RomBank], a
;	call PrepareOAMData

	; VBlank-sensitive operations end.
	call TrackPlayTime ; keep track of time played

	call Random
	call ReadJoypad

	xor a
	ldh [hVBlankOccurred], a

	ldh a, [hFrameCounter]
	and a
	jr z, .skipDec
	dec a
	ldh [hFrameCounter], a

.skipDec
	call FadeOutAudio

	ld a, BANK(Music_DoLowHealthAlarm)
	call BankswitchCommon
	call Music_DoLowHealthAlarm
	ld a, BANK(Audio1_UpdateMusic)
	call BankswitchCommon
	call Audio1_UpdateMusic

	call SerialFunction

	ld a, [wVBlankSavedROMBank]
	ldh [hLoadedROMBank], a
	ld [MBC1RomBank], a

	pop af
	ldh [rVBK], a

	pop hl
	pop de
	pop bc
	pop af
	reti


DelayFrame::
; Wait for the next vblank interrupt.
; As a bonus, this saves battery.

DEF NOT_VBLANKED EQU 1

	ld a, NOT_VBLANKED
	ldh [hVBlankOccurred], a
.halt
	halt
	ldh a, [hVBlankOccurred]
	and a
	jr nz, .halt

	push bc
	push de
	push hl
	ld a, [wCurMap]
	cp VERMILION_DOCK
	jr nz, .notDock
	farcall VermilionDock_AnimateDockedShipWater
.notDock
	farcall PrepareOAMData
	pop hl
	pop de
	pop bc
	ret
