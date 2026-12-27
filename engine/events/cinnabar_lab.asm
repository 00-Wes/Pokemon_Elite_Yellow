GiveFossilToCinnabarLab::
	ld hl, wd730
	set 6, [hl]
	xor a
	ld [wCurrentMenuItem], a
	ld a, A_BUTTON | B_BUTTON
	ld [wMenuWatchedKeys], a
	ld a, [wFilteredBagItemsCount]
	dec a
	ld [wMaxMenuItem], a
	ld a, 2
	ld [wTopMenuItemY], a
	ld a, 1
	ld [wTopMenuItemX], a
	ld a, [wFilteredBagItemsCount]
	dec a
	ld bc, 2
	ld hl, 3
	call AddNTimes
	dec l
	ld b, l
	ld c, $d
	hlcoord 0, 0
	call TextBoxBorder
	call UpdateSprites
	call PrintFossilsInBag
	ld hl, wd730
	res 6, [hl]
	call HandleMenuInput
	bit BIT_B_BUTTON, a
	jr nz, .cancelledGivingFossil
	ld hl, wFilteredBagItems
	ld a, [wCurrentMenuItem]
	ld d, 0
	ld e, a
	add hl, de
	ld a, [hl]
	ldh [hItemToRemoveID], a
	cp DOME_FOSSIL
	jr z, .choseDomeFossil
	cp HELIX_FOSSIL
	jr z, .choseHelixFossil
	ld b, AERODACTYL
	jr .fossilSelected
.choseHelixFossil
	ld b, OMANYTE
	jr .fossilSelected
.choseDomeFossil
	ld b, KABUTO
.fossilSelected
	ld [wFossilItem], a
	ld a, b
	ld [wFossilMon], a
	call LoadFossilItemAndMonName
	ld hl, .ScientistSeesFossilText
	call PrintText
	call YesNoChoice
	ld a, [wCurrentMenuItem]
	and a
	jr nz, .cancelledGivingFossil
	ld hl, .ScientistTakesFossilText
	call PrintText
	ld a, [wFossilItem]
	ldh [hItemToRemoveID], a
	farcall RemoveItemByID
	ld hl, .GoForAWalkText
	call PrintText
	SetEvents EVENT_GAVE_FOSSIL_TO_LAB, EVENT_LAB_STILL_REVIVING_FOSSIL
	ret
.cancelledGivingFossil
	ld hl, .ComeAgainText
	call PrintText
	ret

.ScientistSeesFossilText:
	text_far _CinnabarLabFossilRoomScientist1SeesFossilText
	text_end

.ScientistTakesFossilText:
	text_far _CinnabarLabFossilRoomScientist1TakesFossilText
	text_end

.GoForAWalkText:
	text_far _CinnabarLabFossilRoomScientist1GoForAWalkText2
	text_end

.ComeAgainText:
	text_far _CinnabarLabFossilRoomScientist1ComeAgainText
	text_end

PrintFossilsInBag:
; Prints each fossil in the player's bag on a separate line in the menu.
	ld hl, wFilteredBagItems
	xor a
	ldh [hItemCounter], a
.loop
	ld a, [hli]
	cp $ff
	ret z
	push hl
	ld [wd11e], a
	call GetItemName
	hlcoord 2, 2
	ldh a, [hItemCounter]
	ld bc, SCREEN_WIDTH * 2
	call AddNTimes
	ld de, wcd6d
	call PlaceString
	ld hl, hItemCounter
	inc [hl]
	pop hl
	jr .loop

; loads the names of the fossil item and the resulting mon
LoadFossilItemAndMonName::
	ld a, [wFossilMon]
	ld [wd11e], a
	call GetMonName
	call CopyToStringBuffer
	ld a, [wFossilItem]
	ld [wd11e], a
	call GetItemName
	ret

MuseumScientistResurrectFossil::
	CheckEvent EVENT_MUSEUM_FOSSIL_REVIVED
	jp nz, .awe
	CheckEvent EVENT_MUSEUM_DOME_FOSSIL_PENDING
	jp nz, .pending
	CheckEvent EVENT_MUSEUM_HELIX_FOSSIL_PENDING
	jp nz, .pending
	call .GetFossilsInBag
	ld a, [wFilteredBagItemsCount]
	and a
	jp z, .introOnly
	CheckEvent EVENT_MUSEUM_FOSSIL_OFFERED
	jr nz, .offer
	ld hl, .IntroText
	call PrintText
	call ManualTextScroll
	ld hl, .SeesFossilText
	call PrintText
	SetEvent EVENT_MUSEUM_FOSSIL_OFFERED
	jr .ask
.offer
	ld hl, .OfferText
	call PrintText
.ask
	call YesNoChoice
	ld a, [wCurrentMenuItem]
	and a
	jp nz, .comeAgain
	ld hl, wd730
	set 6, [hl]
	xor a
	ld [wCurrentMenuItem], a
	ld a, A_BUTTON | B_BUTTON
	ld [wMenuWatchedKeys], a
	ld a, [wFilteredBagItemsCount]
	dec a
	ld [wMaxMenuItem], a
	ld a, 2
	ld [wTopMenuItemY], a
	ld a, 1
	ld [wTopMenuItemX], a
	ld a, [wFilteredBagItemsCount]
	dec a
	ld bc, 2
	ld hl, 3
	call AddNTimes
	dec l
	ld b, l
	ld c, $d
	hlcoord 0, 0
	call TextBoxBorder
	call UpdateSprites
	call PrintFossilsInBag
	ld hl, wd730
	res 6, [hl]
	call HandleMenuInput
	bit BIT_B_BUTTON, a
	jr nz, .comeAgain
	ld hl, wFilteredBagItems
	ld a, [wCurrentMenuItem]
	ld d, 0
	ld e, a
	add hl, de
	ld a, [hl]
	ldh [hItemToRemoveID], a
	cp HELIX_FOSSIL
	jr z, .helixSelected
	SetEvent EVENT_MUSEUM_DOME_FOSSIL_PENDING
	jr .takeFossil
.helixSelected
	SetEvent EVENT_MUSEUM_HELIX_FOSSIL_PENDING
.takeFossil
	farcall RemoveItemByID
.startScene
	ld hl, .AcceptText
	call PrintText
	ld a, SCRIPT_MUSEUM1F_SCIENTIST_LEAVES
	ld [wMuseum1FCurScript], a
	ret
.pending
	CheckEvent EVENT_MUSEUM_FOSSIL_RETURNED
	jr z, .startScene
	jp MuseumScientistDeliverFossil
.comeAgain
	ld hl, .RefuseText
	call PrintText
	ret
.introOnly
	ld hl, .IntroText
	call PrintText
	ret
.awe
	ld hl, .AweText
	call PrintText
	ret

.GetFossilsInBag
; fills wFilteredBagItems with the DOME and HELIX fossils in the player's bag
	xor a
	ld [wFilteredBagItemsCount], a
	ld de, wFilteredBagItems
	ld hl, .FossilsList
.loop
	ld a, [hli]
	and a
	jr z, .done
	push hl
	push de
	ld [wd11e], a
	ld b, a
	predef GetQuantityOfItemInBag
	pop de
	pop hl
	ld a, b
	and a
	jr z, .loop

	; A fossil's in the bag
	ld a, [wd11e]
	ld [de], a
	inc de
	push hl
	ld hl, wFilteredBagItemsCount
	inc [hl]
	pop hl
	jr .loop
.done
	ld a, $ff
	ld [de], a
	ret

.FossilsList:
	db DOME_FOSSIL
	db HELIX_FOSSIL
	db 0 ; end

.IntroText:
	text_far _Museum1FResurrectionScientistIntroText
	text_end

.SeesFossilText:
	text_far _Museum1FResurrectionScientistSeesFossilText
	text_end

.OfferText:
	text_far _Museum1FResurrectionScientistOfferText
	text_end

.AcceptText:
	text_far _Museum1FResurrectionScientistAcceptText
	text_end

.RefuseText:
	text_far _Museum1FResurrectionScientistRefuseText
	text_end

.AweText:
	text_far _Museum1FResurrectionScientistAweText
	text_end

MuseumScientistDeliverFossil::
	ld hl, .ReturnText
	call PrintText
	ld b, KABUTO
	CheckEvent EVENT_MUSEUM_HELIX_FOSSIL_PENDING
	jr z, .givePokemon
	ld b, OMANYTE
.givePokemon
	ld c, 20
	call GivePokemon
	ret nc
	ResetEvents EVENT_MUSEUM_DOME_FOSSIL_PENDING, EVENT_MUSEUM_HELIX_FOSSIL_PENDING
	SetEvent EVENT_MUSEUM_FOSSIL_REVIVED
	ret

.ReturnText:
	text_far _Museum1FResurrectionScientistReturnText
	text_end
