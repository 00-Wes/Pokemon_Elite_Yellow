CinnabarLabTradeRoom_Script:
	ld hl, wd492
	bit 7, [hl]
	jr nz, .enableText
	set 7, [hl]
	CheckEitherEventSet EVENT_GOT_DOME_FOSSIL, EVENT_GOT_HELIX_FOSSIL
	ld a, HS_CINNABARLABTRADEROOM_SUPER_NERD
	ld [wMissableObjectIndex], a
	jr z, .hideSuperNerd
	predef ShowObject
	jr .enableText
.hideSuperNerd
	predef HideObject
.enableText
	jp EnableAutoTextBoxDrawing

CinnabarLabTradeRoom_TextPointers:
	def_text_pointers
	dw_const CinnabarLabTradeRoomSuperNerdText, TEXT_CINNABARLABTRADEROOM_SUPER_NERD
	dw_const CinnabarLabTradeRoomGrampsText,    TEXT_CINNABARLABTRADEROOM_GRAMPS
	dw_const CinnabarLabTradeRoomBeautyText,    TEXT_CINNABARLABTRADEROOM_BEAUTY

CinnabarLabTradeRoomSuperNerdText:
	text_asm
	CheckEvent EVENT_GOT_DOME_FOSSIL
	jr z, .gotHelixFossil
	ld hl, .DomeFossilText
	jr .printText
.gotHelixFossil
	ld hl, .HelixFossilText
.printText
	call PrintText
	jp TextScriptEnd

.DomeFossilText:
	text_far _CinnabarLabTradeRoomSuperNerdDomeFossilText
	text_end

.HelixFossilText:
	text_far _CinnabarLabTradeRoomSuperNerdHelixFossilText
	text_end

CinnabarLabTradeRoomGrampsText:
	text_asm
	ld a, TRADE_FOR_BUFFY
	ld [wWhichTrade], a
	jr CinnabarLabTradeRoomDoTrade

CinnabarLabTradeRoomBeautyText:
	text_asm
	ld a, TRADE_FOR_CEZANNE
	ld [wWhichTrade], a
CinnabarLabTradeRoomDoTrade:
	predef DoInGameTradeDialogue
	jp TextScriptEnd
