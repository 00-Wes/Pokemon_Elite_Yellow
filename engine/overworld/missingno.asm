CheckMissingNoFlyDestination::
	ld a, [wMissingNoCoastState]
	cp 1
	jr nz, .clear
	ld a, [wCurMap]
	cp VIRIDIAN_CITY
	jr nz, .clear
	ld a, [wDestinationMap]
	cp CINNABAR_ISLAND
	jr z, .arm
	cp FUCHSIA_CITY
	jr nz, .clear
.arm
	ld a, 2
	ld [wMissingNoCoastState], a
	ret
.clear
	xor a
	ld [wMissingNoCoastState], a
	ret

MissingNoLoadWildData::
	callfar LoadWildData
	ld a, [wMissingNoCoastState]
	and a
	ret z
	cp 1
	jr nz, .traveling
	ld a, [wCurMap]
	cp VIRIDIAN_CITY
	ret z
	jr .clear
.traveling
	ld a, [wGrassRate]
	and a
	jr nz, .clear
	ld a, [wCurMap]
	cp CINNABAR_ISLAND
	ret z
	cp FUCHSIA_CITY
	ret z
	cp ROUTE_19
	ret z
	cp ROUTE_20
	ret z
.clear
	xor a
	ld [wMissingNoCoastState], a
	ret

MaintainMissingNoCoast::
	ld a, [wMissingNoCoastState]
	cp 2
	ret c
	call IsMissingNoCoast
	jr nc, .notCoast
	ld a, 3
	ld [wMissingNoCoastState], a
	ret
.notCoast
	ld a, [wMissingNoCoastState]
	cp 3
	ret nz
	xor a
	ld [wMissingNoCoastState], a
	ret

IsMissingNoCoast:
	ld a, [wCurMap]
	cp ROUTE_20
	jr nz, .no
	ld a, [wWalkBikeSurfState]
	cp 2
	jr nz, .no
	ld a, [wXCoord]
	and a
	jr z, .cinnabar
	cp 62
	jr nz, .no
	ld a, [wYCoord]
	cp 2
	jr c, .no
	cp 10
	jr c, .yes
	jr .no
.cinnabar
	ld a, [wYCoord]
	cp 2
	jr c, .no
	cp 14
	jr nc, .no
.yes
	scf
	ret
.no
	and a
	ret

CheckMissingNoTutorialResidue::
	call IsMissingNoCoast
	ret nc
	ld hl, wPlayerName + 1
	ld de, wGrassMons
	ld b, NAME_LENGTH - 1
.loop
	ld a, [de]
	cp [hl]
	jr nz, .no
	inc de
	inc hl
	dec b
	jr nz, .loop
	scf
	ret
.no
	and a
	ret

SelectMissingNoCoastEncounter::
	push bc
	call CheckMissingNoTutorialResidue
	pop bc
	jr nc, .missingNo
	ld hl, wGrassMons
	ld b, 0
	add hl, bc
	ld a, [hli]
	and a
	jr z, .missingNo
	ld [wCurEnemyLVL], a
	ld a, [hl]
	and a
	jr z, .missingNo
	cp NUM_POKEMON_INDEXES + 1
	jr nc, .missingNo
	ld [wEnemyMonSpecies2], a
	ld a, [wd11e]
	push af
	ld a, [wEnemyMonSpecies2]
	ld [wd11e], a
	predef IndexToPokedex
	ld a, [wd11e]
	and a
	pop bc
	ld a, b
	ld [wd11e], a
	jr z, .missingNo
	ld a, [wEnemyMonSpecies2]
	ld [wcf91], a
	ret
.missingNo
	ld a, 80
	ld [wCurEnemyLVL], a
	ld a, MISSINGNO
	ld [wcf91], a
	ld [wEnemyMonSpecies2], a
	ret

GetStoredMonLevel::
	; Experience can wrap at high levels, so retain the saved box level.
	ld a, [wLoadedMonBoxLevel]
	cp MAX_LEVEL + 1
	jr c, .fromExperience
	ld d, a
	ret
.fromExperience
	farjp CalcLevelFromExperience

DuplicateMissingNoItem::
	ld a, [wNumBagItems]
	cp 6
	ret c
	ld hl, wBagItems + 11
	set 7, [hl]
	ret

DuplicateMissingNoOnCapture::
	ld a, [wEnemyMonSpecies]
	cp MISSINGNO
	ret nz
	call DuplicateMissingNoItem
	xor a
	ret

PartyHasMissingNo::
	ld hl, wPartySpecies
	ld a, [wPartyCount]
	ld c, a
	and a
	ret z
.loop
	ld a, [hli]
	cp MISSINGNO
	jr z, .found
	dec c
	jr nz, .loop
	and a
	ret
.found
	scf
	ret
