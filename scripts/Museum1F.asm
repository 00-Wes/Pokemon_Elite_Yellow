Museum1F_Script:
	ld a, TRUE
	ld [wAutoTextBoxDrawingControl], a
	xor a
	ld [wDoNotWaitForButtonPressAfterDisplayingText], a
	ld hl, Museum1F_ScriptPointers
	ld a, [wMuseum1FCurScript]
	call CallFunctionInTable
	ret

Museum1F_ScriptPointers:
	def_script_pointers
	dw_const Museum1FDefaultScript, SCRIPT_MUSEUM1F_DEFAULT
	dw_const Museum1FNoopScript,    SCRIPT_MUSEUM1F_NOOP
	dw_const Museum1FScientistLeavesScript, SCRIPT_MUSEUM1F_SCIENTIST_LEAVES
	dw_const Museum1FScientistWaitScript,   SCRIPT_MUSEUM1F_SCIENTIST_WAIT
	dw_const Museum1FScientistReturnScript, SCRIPT_MUSEUM1F_SCIENTIST_RETURN
	EXPORT SCRIPT_MUSEUM1F_SCIENTIST_LEAVES

Museum1FDefaultScript:
	ld a, [wYCoord]
	cp 4
	ret nz
	ld a, [wXCoord]
	cp 9
	jr z, .continue
	ld a, [wXCoord]
	cp 10
	ret nz
.continue
	xor a
	ldh [hJoyHeld], a
	ld a, TEXT_MUSEUM1F_SCIENTIST1
	ldh [hSpriteIndexOrTextID], a
	jp DisplayTextID

Museum1FNoopScript:
	ret

Museum1FScientistLeavesScript:
	ld a, $ff
	ld [wJoyIgnore], a
	ld hl, wCurrentMapScriptFlags
	res 0, [hl]
	call CheckPikachuFollowingPlayer
	jr nz, .findPath
	call DisablePikachuFollowingPlayer
	ld hl, wCurrentMapScriptFlags
	set 0, [hl]
.findPath
	ld hl, Museum1FScientistPaths
.nextPath
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	or e
	jr z, .lastPath
	push hl
	call Museum1FScientistPathIsClear
	pop hl
	jr c, .nextPath
.move
	ld a, MUSEUM1F_RESURRECTIONSCIENTIST
	ldh [hSpriteIndex], a
	call MoveSprite
	ld a, SCRIPT_MUSEUM1F_SCIENTIST_WAIT
	ld [wMuseum1FCurScript], a
	ret
.lastPath
	; The right-hand route is clear if all the other routes are blocked.
	ld de, Museum1FScientistPaths.right
	jr .move

Museum1FScientistPathIsClear:
	ASSERT MUSEUM1F_RESURRECTIONSCIENTIST == 6
	push de
	ld a, [wSprite06StateData2MapY]
	ld b, a
	ld a, [wSprite06StateData2MapX]
	ld c, a
.nextStep
	ld a, [de]
	inc de
	cp -1
	jr z, .clear
	cp NPC_MOVEMENT_UP
	jr z, .up
	cp NPC_MOVEMENT_DOWN
	jr z, .down
	cp NPC_MOVEMENT_LEFT
	jr z, .left
	inc c
	jr .check
.up
	dec b
	jr .check
.down
	inc b
	jr .check
.left
	dec c
.check
	ld a, [wYCoord]
	add 4
	cp b
	jr nz, .checkPikachu
	ld a, [wXCoord]
	add 4
	cp c
	jr z, .blocked
.checkPikachu
	ld a, [wSpritePikachuStateData1ImageIndex]
	inc a
	jr z, .nextStep
	ld a, [wSpritePikachuStateData2MapY]
	cp b
	jr nz, .nextStep
	ld a, [wSpritePikachuStateData2MapX]
	cp c
	jr nz, .nextStep
.blocked
	pop de
	scf
	ret
.clear
	pop de
	and a
	ret

Museum1FScientistPaths:
	dw .left, .downLeft, .around, .downDownLeft, .farLeft, 0
.left
	db NPC_MOVEMENT_LEFT, NPC_MOVEMENT_DOWN, NPC_MOVEMENT_DOWN
	db NPC_MOVEMENT_DOWN, NPC_MOVEMENT_DOWN, -1
.downLeft
	db NPC_MOVEMENT_DOWN, NPC_MOVEMENT_LEFT, NPC_MOVEMENT_DOWN
	db NPC_MOVEMENT_DOWN, NPC_MOVEMENT_DOWN, -1
.around
	db NPC_MOVEMENT_DOWN, NPC_MOVEMENT_LEFT, NPC_MOVEMENT_LEFT
	db NPC_MOVEMENT_DOWN, NPC_MOVEMENT_DOWN, NPC_MOVEMENT_DOWN, -1
.downDownLeft
	db NPC_MOVEMENT_DOWN, NPC_MOVEMENT_DOWN, NPC_MOVEMENT_LEFT
	db NPC_MOVEMENT_DOWN, NPC_MOVEMENT_DOWN, -1
.farLeft
	db NPC_MOVEMENT_LEFT, NPC_MOVEMENT_LEFT, NPC_MOVEMENT_DOWN
	db NPC_MOVEMENT_DOWN, NPC_MOVEMENT_DOWN, NPC_MOVEMENT_DOWN, -1
.right
	db NPC_MOVEMENT_RIGHT, NPC_MOVEMENT_DOWN, NPC_MOVEMENT_DOWN
	db NPC_MOVEMENT_LEFT, NPC_MOVEMENT_LEFT, NPC_MOVEMENT_DOWN, NPC_MOVEMENT_DOWN, -1

Museum1FScientistWaitScript:
	ld a, [wd730]
	bit 0, a
	ret nz
	ld a, [wSprite06StateData2ImageBaseOffset]
	; The longest return path leaves the last byte of this buffer free.
	ld [wNPCMovementDirections2 + 9], a
	xor a
	ld [wSprite06StateData2ImageBaseOffset], a
	dec a
	ld [wSprite06StateData1ImageIndex], a
	call UpdateSprites
	ld c, 180
	call DelayFrames
	ld a, [wNPCMovementDirections2 + 9]
	ld [wSprite06StateData2ImageBaseOffset], a
	ld hl, wNPCMovementDirections
.findEnd
	ld a, [hli]
	cp -1
	jr nz, .findEnd
	dec hl
	ld de, wNPCMovementDirections2
.reverse
	dec hl
	ld a, [hl]
	xor $40 ; reverse the movement direction
	ld [de], a
	inc de
	ld a, l
	cp LOW(wNPCMovementDirections)
	jr nz, .reverse
	ld a, h
	cp HIGH(wNPCMovementDirections)
	jr nz, .reverse
	ld a, -1
	ld [de], a
	ld de, wNPCMovementDirections2
	ld a, MUSEUM1F_RESURRECTIONSCIENTIST
	ldh [hSpriteIndex], a
	call MoveSprite
	ld a, SCRIPT_MUSEUM1F_SCIENTIST_RETURN
	ld [wMuseum1FCurScript], a
	ret

Museum1FScientistReturnScript:
	ld a, [wd730]
	bit 0, a
	ret nz
	ld a, [wXCoord]
	cp 18
	ld a, SPRITE_FACING_LEFT
	jr c, .facePlayer
	ld a, SPRITE_FACING_RIGHT
	jr nz, .facePlayer
	ld a, [wYCoord]
	cp 3
	ld a, SPRITE_FACING_UP
	jr c, .facePlayer
	ld a, SPRITE_FACING_DOWN
.facePlayer
	ldh [hSpriteFacingDirection], a
	ld a, MUSEUM1F_RESURRECTIONSCIENTIST
	ldh [hSpriteIndex], a
	call SetSpriteFacingDirection
	SetEvent EVENT_MUSEUM_FOSSIL_RETURNED
	call Museum1FRestorePikachuFollowing
	call Museum1FRestoreScript
	ld a, TEXT_MUSEUM1F_SCIENTIST_DELIVERY
	ldh [hSpriteIndexOrTextID], a
	jp DisplayTextID

Museum1FRestorePikachuFollowing:
	ld hl, wCurrentMapScriptFlags
	bit 0, [hl]
	ret z
	res 0, [hl]
	call EnablePikachuFollowingPlayer
	ld a, [wSpritePikachuStateData1ImageIndex]
	inc a
	ret z
	callfar RefreshPikachuFollow
	ret

Museum1FRestoreScript:
	xor a
	ld [wJoyIgnore], a
	CheckEvent EVENT_BOUGHT_MUSEUM_TICKET
	ld a, SCRIPT_MUSEUM1F_DEFAULT
	jr z, .done
	ld a, SCRIPT_MUSEUM1F_NOOP
.done
	ld [wMuseum1FCurScript], a
	ret

Museum1F_TextPointers:
	def_text_pointers
	dw_const Museum1FScientist1Text, TEXT_MUSEUM1F_SCIENTIST1
	dw_const Museum1FGamblerText,    TEXT_MUSEUM1F_GAMBLER
	dw_const Museum1FScientist2Text, TEXT_MUSEUM1F_SCIENTIST2
	dw_const Museum1FScientist3Text, TEXT_MUSEUM1F_SCIENTIST3
	dw_const Museum1FOldAmberText,   TEXT_MUSEUM1F_OLD_AMBER
	dw_const Museum1FResurrectionScientistText, TEXT_MUSEUM1F_RESURRECTIONSCIENTIST
	dw_const Museum1FScientistDeliveryText, TEXT_MUSEUM1F_SCIENTIST_DELIVERY

Museum1FScientist1Text:
	text_asm
	farcall Museum1FPrintScientist1Text
	jp TextScriptEnd

Museum1FGamblerText:
	text_asm
	farcall Museum1FPrintGamblerText
	jp TextScriptEnd

Museum1FScientist2Text:
	text_asm
	farcall Museum1FPrintScientist2Text
	jp TextScriptEnd

Museum1FScientist3Text:
	text_asm
	farcall Museum1FPrintScientist3Text
	jp TextScriptEnd

Museum1FOldAmberText:
	text_asm
	farcall Museum1FPrintOldAmberText
	jp TextScriptEnd

Museum1FResurrectionScientistText:
	text_asm
	farcall MuseumScientistResurrectFossil
	jp TextScriptEnd

Museum1FScientistDeliveryText:
	text_asm
	farcall MuseumScientistDeliverFossil
	jp TextScriptEnd
