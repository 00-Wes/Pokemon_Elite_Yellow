PlayerStepOutFromDoor::
	ld hl, wd730
	res 1, [hl]
	call IsPlayerStandingOnDoorTile
	jr nc, .notStandingOnDoor
	ld a, SELECT | START | D_RIGHT | D_LEFT | D_UP | D_DOWN
	ld [wJoyIgnore], a
	ld hl, wd736
	set 1, [hl]
	ld a, $1
	ld [wSimulatedJoypadStatesIndex], a
	ld a, D_DOWN
	ld [wSimulatedJoypadStatesEnd], a
	xor a
	ld [wSpritePlayerStateData1ImageIndex], a
	call StartSimulatingJoypadStates
	ret
.notStandingOnDoor
	xor a
	ld [wUnusedCD3A], a
	ld [wSimulatedJoypadStatesIndex], a
	ld [wSimulatedJoypadStatesEnd], a
	ld hl, wd736
	res 0, [hl]
	res 1, [hl]
	ld hl, wd730
	res 7, [hl]
	ret

_EndNPCMovementScript::
	ld hl, wd730
	res 7, [hl]
	ld hl, wd72e
	res 7, [hl]
	ld hl, wd736
	res 0, [hl]
	res 1, [hl]
	xor a
	ld [wNPCMovementScriptSpriteOffset], a
	ld [wNPCMovementScriptFunctionNum], a
	ld [wNPCMovementScriptPointerTableNum], a
	ld [wUnusedCD3A], a
	ld [wSimulatedJoypadStatesIndex], a
	ld [wSimulatedJoypadStatesEnd], a
	ret

PalletMovementScriptPointerTable::
	dw PalletMovementScript_OakMoveLeft
	dw PalletMovementScript_PlayerMoveLeft
	dw PalletMovementScript_WaitAndWalkToLab
	dw PalletMovementScript_WalkToLab
	dw PalletMovementScript_Done

PalletMovementScript_OakMoveLeft:
	ld a, [wXCoord]
	sub $a
	ld [wNumStepsToTake], a
	jr z, .playerOnLeftTile
; The player is on the right tile of the northern path out of Pallet Town and
; Prof. Oak is below.
; Make Prof. Oak step to the left.
	ld b, 0
	ld c, a
	ld hl, wNPCMovementDirections2
	ld a, NPC_MOVEMENT_LEFT
	call FillMemory
	ld [hl], $ff
	ld a, [wSpriteIndex]
	ldh [hSpriteIndex], a
	ld de, wNPCMovementDirections2
	call MoveSprite
	ld a, $1
	ld [wNPCMovementScriptFunctionNum], a
	jr .done
; The player is on the left tile of the northern path out of Pallet Town and
; Prof. Oak is below.
; Prof. Oak is already where he needs to be.
.playerOnLeftTile
	ld a, $3
	ld [wNPCMovementScriptFunctionNum], a
.done
	ld a, BANK(Music_MuseumGuy)
	ld c, a
	ld a, MUSIC_MUSEUM_GUY
	call PlayMusic
	ld hl, wFlags_D733
	set 1, [hl]
	ld a, SELECT | START | D_RIGHT | D_LEFT | D_UP | D_DOWN
	ld [wJoyIgnore], a
	ret

PalletMovementScript_PlayerMoveLeft:
	ld a, [wd730]
	bit 0, a ; is an NPC being moved by a script?
	ret nz ; return if Oak is still moving
	ld a, [wNumStepsToTake]
	ld [wSimulatedJoypadStatesIndex], a
	ldh [hNPCMovementDirections2Index], a
	predef ConvertNPCMovementDirectionsToJoypadMasks
	call StartSimulatingJoypadStates
	ld a, $2
	ld [wNPCMovementScriptFunctionNum], a
	ret

PalletMovementScript_WaitAndWalkToLab:
	ld a, [wSimulatedJoypadStatesIndex]
	and a ; is the player done moving left yet?
	ret nz

PalletMovementScript_WalkToLab:
	xor a
	ld [wOverrideSimulatedJoypadStatesMask], a
	ld a, [wSpriteIndex]
	swap a
	ld [wNPCMovementScriptSpriteOffset], a
	xor a
	ld [wSpritePlayerStateData2MovementByte1], a
	ld hl, wSimulatedJoypadStatesEnd
	ld de, RLEList_PlayerWalkToLab
	call DecodeRLEList
	dec a
	ld [wSimulatedJoypadStatesIndex], a
	ld hl, wNPCMovementDirections2
	ld de, RLEList_ProfOakWalkToLab
	call DecodeRLEList
	ld hl, wd72e
	res 7, [hl]
	ld hl, wd730
	set 7, [hl]
	ld a, $4
	ld [wNPCMovementScriptFunctionNum], a
	ret


RLEList_ProfOakWalkToLab:
	db NPC_MOVEMENT_DOWN, 6 ; differs from red
	db NPC_MOVEMENT_LEFT, 1
	db NPC_MOVEMENT_DOWN, 5
	db NPC_MOVEMENT_RIGHT, 3
	db NPC_MOVEMENT_UP, 1
	db NPC_CHANGE_FACING, 1
	db -1 ; end

RLEList_PlayerWalkToLab:
	db D_UP, 2
	db D_RIGHT, 3
	db D_DOWN, 5
	db D_LEFT, 1
	db D_DOWN, 7 ; differs from red
	db -1 ; end

PalletMovementScript_Done:
	ld a, [wSimulatedJoypadStatesIndex]
	and a
	ret nz
	ld a, HS_PALLET_TOWN_OAK
	ld [wMissableObjectIndex], a
	predef HideObject
	ld hl, wd730
	res 7, [hl]
	ld hl, wd72e
	res 7, [hl]
	jp EndNPCMovementScript

PewterMuseumGuyMovementScriptPointerTable::
	dw PewterMovementScript_WalkToMuseum
	dw PewterMovementScript_Done

PewterMovementScript_WalkToMuseum:
	ld a, BANK(Music_MuseumGuy)
	ld c, a
	ld a, MUSIC_MUSEUM_GUY
	call PlayMusic
	ld a, [wSpriteIndex]
	swap a
	ld [wNPCMovementScriptSpriteOffset], a
	call StartSimulatingJoypadStates
	ld hl, wSimulatedJoypadStatesEnd
	ld de, RLEList_PewterMuseumPlayer
	call DecodeRLEList
	dec a
	ld [wSimulatedJoypadStatesIndex], a
	xor a
	ld [wWhichPewterGuy], a
	call PewterGuys
	ld hl, wNPCMovementDirections2
	ld de, RLEList_PewterMuseumGuy
	call DecodeRLEList
	ld hl, wd72e
	res 7, [hl]
	ld a, $1
	ld [wNPCMovementScriptFunctionNum], a
	ret

RLEList_PewterMuseumPlayer:
	db NO_INPUT, 1
	db D_UP, 3
	db D_LEFT, 13
	db D_UP, 6
	db -1 ; end

RLEList_PewterMuseumGuy:
	db NPC_MOVEMENT_UP, 6
	db NPC_MOVEMENT_LEFT, 13
	db NPC_MOVEMENT_UP, 3
	db NPC_MOVEMENT_LEFT, 1
	db -1 ; end

PewterMovementScript_Done:
	ld a, [wSimulatedJoypadStatesIndex]
	and a
	ret nz
	ld hl, wd730
	res 7, [hl]
	ld hl, wd72e
	res 7, [hl]
	jp EndNPCMovementScript

PewterGymGuyMovementScriptPointerTable::
	dw PewterMovementScript_WalkToGym
	dw PewterMovementScript_Done
	dw PewterMovementScript_LeavePewter
	dw PewterMovementScript_LeavePewterDone

PewterMovementScript_WalkToGym:
	ld a, BANK(Music_MuseumGuy)
	ld c, a
	ld a, MUSIC_MUSEUM_GUY
	call PlayMusic
	ld a, [wSpriteIndex]
	swap a
	ld [wNPCMovementScriptSpriteOffset], a
	xor a
	ld [wSpritePlayerStateData2MovementByte1], a
	ld a, [wXCoord]
	cp 35
	jr z, .automatic
	cp 34
	jr nz, .twoStepsDown
	; Talked to from the left: only go two tiles down to get around Pikachu.
	call PewterIsPikachuBelowPlayer
	jr nc, .oneStepDown
.twoStepsDown
	ld hl, wSimulatedJoypadStatesEnd
	ld de, RLEList_PewterGymPlayer
	call DecodeRLEList
	dec a
	ld [wSimulatedJoypadStatesIndex], a
	ld a, 1
	ld [wWhichPewterGuy], a
	call PewterGuys
	ld hl, wNPCMovementDirections2
	ld de, RLEList_PewterGymGuy
	call DecodeRLEList
.startWalking
	ld hl, wd72e
	res 7, [hl]
	ld hl, wd730
	set 7, [hl]
	ld a, $1
	ld [wNPCMovementScriptFunctionNum], a
	ret

.oneStepDown
	ld hl, wSimulatedJoypadStatesEnd
	ld de, RLEList_PewterGymPlayerOneStepDown
	call DecodeRLEList
	dec a
	ld [wSimulatedJoypadStatesIndex], a
	ld hl, wNPCMovementDirections2
	ld de, RLEList_PewterGymGuyOneStepDown
	call DecodeRLEList
	jr .startWalking

.automatic
	ld de, RLEList_PewterGymPlayerFrom17
	ld a, [wYCoord]
	cp 17
	jr z, .decodePlayer
	ld de, RLEList_PewterGymPlayerFrom18
	cp 18
	jr z, .decodePlayer
	ld de, RLEList_PewterGymPlayerFrom19
.decodePlayer
	ld hl, wSimulatedJoypadStatesEnd
	call DecodeRLEList
	dec a
	ld [wSimulatedJoypadStatesIndex], a
	ld de, RLEList_PewterGymGuyFrom17
	ld a, [wYCoord]
	cp 17
	jr z, .decodeYoungster
	ld de, RLEList_PewterGymGuyFrom18
	cp 18
	jr z, .decodeYoungster
	ld de, RLEList_PewterGymGuyFrom19
.decodeYoungster
	ld hl, wNPCMovementDirections2
	call DecodeRLEList
	jr .startWalking

RLEList_PewterGymPlayerFrom17:
	db NO_INPUT, 1
	db D_RIGHT, 1
	db D_DOWN, 5
	db D_LEFT, 9
	db D_UP, 5
	db D_LEFT, 14
	db D_DOWN, 2
	db D_LEFT, 2
	db D_UP, 1
	db -1

RLEList_PewterGymPlayerFrom18:
	db NO_INPUT, 1
	db D_RIGHT, 1
	db D_DOWN, 5
	db D_LEFT, 9
	db D_UP, 5
	db D_LEFT, 14
	db D_DOWN, 1
	db D_LEFT, 2
	db D_UP, 1
	db -1

RLEList_PewterGymPlayerFrom19:
	db NO_INPUT, 1
	db D_RIGHT, 1
	db D_DOWN, 5
	db D_LEFT, 9
	db D_UP, 5
	db D_LEFT, 16
	db D_UP, 1
	db -1

RLEList_PewterGymGuyFrom17:
	db NPC_MOVEMENT_LEFT, 2
	db NPC_MOVEMENT_DOWN, 2
	db NPC_MOVEMENT_LEFT, 14
	db NPC_MOVEMENT_UP, 5
	db NPC_MOVEMENT_LEFT, 9
	db NPC_MOVEMENT_DOWN, 5
	db NPC_MOVEMENT_RIGHT, 2
	db -1

RLEList_PewterGymPlayerOneStepDown:
	db NO_INPUT, 1
	db D_RIGHT, 1
	db D_DOWN, 5
	db D_LEFT, 9
	db D_UP, 5
	db D_LEFT, 13
	db D_DOWN, 1
	db D_LEFT, 3
	db D_DOWN, 1
	db D_RIGHT, 1
	db -1

RLEList_PewterGymGuyOneStepDown:
	db NPC_MOVEMENT_DOWN, 1
	db NPC_MOVEMENT_LEFT, 3
	db NPC_MOVEMENT_DOWN, 1
	db NPC_MOVEMENT_LEFT, 13
	db NPC_MOVEMENT_UP, 5
	db NPC_MOVEMENT_LEFT, 9
	db NPC_MOVEMENT_DOWN, 5
	db NPC_MOVEMENT_RIGHT, 2
	db -1

RLEList_PewterGymGuyFrom18:
	db NPC_MOVEMENT_LEFT, 2
	db NPC_MOVEMENT_DOWN, 1
	db NPC_MOVEMENT_LEFT, 14
	db NPC_MOVEMENT_UP, 5
	db NPC_MOVEMENT_LEFT, 9
	db NPC_MOVEMENT_DOWN, 5
	db NPC_MOVEMENT_RIGHT, 2
	db -1

RLEList_PewterGymGuyFrom19:
	db NPC_MOVEMENT_LEFT, 16
	db NPC_MOVEMENT_UP, 5
	db NPC_MOVEMENT_LEFT, 9
	db NPC_MOVEMENT_DOWN, 5
	db NPC_MOVEMENT_RIGHT, 2
	db -1

RLEList_PewterGymPlayer:
	db NO_INPUT, 1
	db D_RIGHT, 1
	db D_DOWN, 5
	db D_LEFT, 9
	db D_UP, 5
	db D_LEFT, 16
	db -1 ; end

RLEList_PewterGymGuy:
	db NPC_MOVEMENT_DOWN, 2
	db NPC_MOVEMENT_LEFT, 16
	db NPC_MOVEMENT_UP, 5
	db NPC_MOVEMENT_LEFT, 9
	db NPC_MOVEMENT_DOWN, 5
	db NPC_MOVEMENT_RIGHT, 2
	db -1 ; end

PewterMovementScript_LeavePewter:
	ld a, [wSpriteIndex]
	swap a
	ld [wNPCMovementScriptSpriteOffset], a
	xor a
	ld [wNPCMovementDirections2Index], a
	ld [wSimulatedJoypadStatesEnd], a
	inc a
	ld [wSimulatedJoypadStatesIndex], a
	ld de, RLEList_PewterGymGuyLeave
	ld a, [wXCoord]
	cp 34
	jr nz, .decodeRoute
	; The player is in the way on his left, so walk around underneath.
	ld de, RLEList_PewterGymGuyLeaveOneDown
	call PewterIsPikachuBelowPlayer
	jr nc, .decodeRoute
	ld de, RLEList_PewterGymGuyLeaveTwoDown
.decodeRoute
	ld hl, wNPCMovementDirections2
	call DecodeRLEList
	ld hl, wd72e
	res 7, [hl]
	ld hl, wd730
	set 7, [hl]
	ld a, 3
	ld [wNPCMovementScriptFunctionNum], a
	ret

PewterMovementScript_LeavePewterDone:
	ld a, [wNPCMovementDirections2Index]
	cp 15
	jr nc, .done
	ld a, [wNPCMovementScriptSpriteOffset]
	add SPRITESTATEDATA1_XPIXELS
	ld l, a
	ld h, HIGH(wSpriteStateData1)
	ld a, [hl]
	cp $f0
	jr z, .done
	ld a, 1
	ld [wSimulatedJoypadStatesIndex], a
	ret
.done
	ld a, HS_GYM_GUY
	ld [wMissableObjectIndex], a
	predef HideObject
	xor a
	ld [wJoyIgnore], a
	jp EndNPCMovementScript

RLEList_PewterGymGuyLeaveTwoDown:
	db NPC_MOVEMENT_DOWN, 1
	; fallthrough
RLEList_PewterGymGuyLeaveOneDown:
	db NPC_MOVEMENT_DOWN, 1
	; fallthrough
RLEList_PewterGymGuyLeave:
	db NPC_MOVEMENT_LEFT, 15
	db -1 ; end

; Sets carry if Pikachu is visible on the tile below the player.
PewterIsPikachuBelowPlayer:
	ld a, [wSpritePikachuStateData1ImageIndex]
	inc a
	jr z, .no
	ld a, [wYCoord]
	add 5
	ld b, a
	ld a, [wSpritePikachuStateData2MapY]
	cp b
	jr nz, .no
	ld a, [wXCoord]
	add 4
	ld b, a
	ld a, [wSpritePikachuStateData2MapX]
	cp b
	jr nz, .no
	scf
	ret
.no
	and a
	ret

INCLUDE "engine/events/pewter_guys.asm"
