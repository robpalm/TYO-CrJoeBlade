; Copper-generated two-colour gradient, two bitplanes, and the original
; 32x28 two-plane font with a four-pixel-per-frame Blitter scroller.
PrepareDisplay:
        lea CopperProgram,a2
        lea CopperHead(pc),a0
        move.w #(CopperHeadEnd-CopperHead)/4-1,d0
.head:
        move.l (a0)+,(a2)+
        dbra d0,.head
        move.l #$2901fffe,d0
        move.w #189,d2
.next:
        lea GradientOrange(pc),a3
        lea GradientBlue(pc),a5
        moveq #13,d1
.row:
        move.l d0,(a2)+
        move.w #$0184,(a2)+
        move.w (a3)+,(a2)+
        move.w #$0182,(a2)+
        move.w (a5)+,(a2)+
        addi.l #$01000000,d0
        dbra d2,.more
        bra.s .done
.more:
        dbra d1,.row
        bra.s .next
.done:
        lea CopperTail(pc),a0
        move.w #(CopperTailEnd-CopperTail)/4-1,d0
.tail:
        move.l (a0)+,(a2)+
        dbra d0,.tail
        lea CopperProgram,a0
        move.l #LogoPlanes,d0
        bsr.s CopperPointer
        lea 8(a0),a0
        move.l #LogoPlanes+$1d10,d0
        bsr.s CopperPointer
        lea CopperProgram+(CopperHeadEnd-CopperHead)+190*12+(ScrollPointers-CopperTail),a0
        move.l #ScrollPlaneA+2,d0
        bsr.s CopperPointer
        lea 8(a0),a0
        move.l #ScrollPlaneB+2,d0
        bsr.s CopperPointer
        move.l #ScrollText,ScrollCursor
        clr.w ScrollTick
        clr.w ScrollBlank
        rts
CopperPointer:
        move.w d0,6(a0)
        swap d0
        move.w d0,2(a0)
        rts

; The historical routine revealed/erased random byte/word columns across
; 255 rows with a stride of 42 bytes. Keep that geometry and sweep count.
; Use a private deterministic LFSR rather than modifying the OS CIA timer.
; D6 = 0 reveal, nonzero erase; guard buffers cover the negative offsets.
DissolveLogo:
        move.w #$ace1,RandomState
        move.w #250,d5
.sweep:
        moveq #0,d0
        move.w RandomState,d0
        lsr.w #1,d0
        bcc.s .feedbackDone
        eori.w #$b400,d0
.feedbackDone:
        move.w d0,RandomState
        andi.w #$ff,d0
        lea LogoArtworkGuard,a0
        lea LogoGuard,a1
        lea LogoArtworkGuard+$1d10,a2
        lea LogoGuard+$1d10,a3
        tst.w d6
        beq.s .copyInit
        andi.w #$fe,d0
.copyInit:
        adda.w d0,a0
        adda.w d0,a1
        adda.w d0,a2
        adda.w d0,a3
        move.w #254,d1
.row:
        tst.w d6
        bne.s .erase
        move.b (a0),(a1)
        move.b (a2),(a3)
        bra.s .advance
.erase:
        clr.w (a1)
        clr.w (a3)
.advance:
        lea 42(a0),a0
        lea 42(a1),a1
        lea 42(a2),a2
        lea 42(a3),a3
        dbra d1,.row
        move.w d5,d4
.delay:
        subq.w #1,d4
        bne.s .delay
        subq.w #1,d5
        bne.s .sweep
        lea LogoArtwork,a0
        lea LogoPlanes,a1
        move.w #$4000/4-1,d0
.finish:
        tst.w d6
        bne.s .clear
        move.l (a0)+,(a1)+
        bra.s .nextLong
.clear:
        clr.l (a1)+
.nextLong:
        dbra d0,.finish
        rts

TickScroller:
        bsr.w WaitBlitter
        move.w #$c9f0,BLTCON0
        clr.w BLTCON1
        move.l #$ffffffff,BLTAFWM
        clr.w BLTAMOD
        clr.w BLTDMOD
        move.l #ScrollPlaneA+2,BLTAPTH
        move.l #ScrollPlaneA,BLTDPTH
        move.w #$0799,BLTSIZE
        bsr.w WaitBlitter
        move.l #ScrollPlaneB+2,BLTAPTH
        move.l #ScrollPlaneB,BLTDPTH
        move.w #$0799,BLTSIZE
        bsr.w WaitBlitter
        addq.w #1,ScrollTick
        cmpi.w #8,ScrollTick
        bne.s .done
        clr.w ScrollTick
        bsr.s InsertGlyph
.done:
        rts

InsertGlyph:
        moveq #32,d0
        tst.w ScrollBlank
        bne.s .space
        move.l ScrollCursor,a0
        move.b (a0)+,d0
        cmpa.l #ScrollTextEnd,a0
        bne.s .store
        lea ScrollText,a0
.store:
        move.l a0,ScrollCursor
.space:
        andi.w #$ff,d0
        sub.w #32,d0
        divu #10,d0
        moveq #0,d1
        move.w d0,d1
        mulu #1120,d1
        swap d0
        andi.l #$ffff,d0
        lsl.l #2,d0
        add.l d1,d0
        lea ScrollFont,a0
        adda.l d0,a0
        lea ScrollPlaneA+2+46,a1
        bsr.s CopyGlyph
        lea $1a40(a0),a0
        lea ScrollPlaneB+2+46,a1
CopyGlyph:
        movea.l a0,a2
        moveq #27,d1
.rows:
        move.l (a2),(a1)
        lea 40(a2),a2
        lea 48(a1),a1
        dbra d1,.rows
        rts

WaitBlitter:
        tst.w DMACONR
.wait:
        btst #6,DMACONR
        bne.s .wait
        rts

        even
GradientBlue:
        dc.w $008f,$029f,$04af,$06bf,$09cf,$0bdf,$0def,$0fff
        dc.w $0def,$0bdf,$09cf,$06bf,$04af,$029f
GradientOrange:
        dc.w $0f90,$0e80,$0d60,$0c50,$0b40,$0a30,$0920,$0820
        dc.w $0920,$0a30,$0b40,$0c50,$0d60,$0e80
CopperHead:
        dc.w $e0,0,$e2,0,$e4,0,$e6,0
        dc.w $120,0,$122,0
        dc.w $180,0,$184,0,$104,0,$102,0,$108,0,$10a,0
        dc.w $100,$2200,$8e,$2c81,$90,$f4c1,$92,$38,$94,$d0
CopperHeadEnd:
CopperTail:
        dc.w $100,$0200,$f001,$fffe,$186,$0710,$184,$0930,$182,$008f,$100,$2200
ScrollPointers:
        dc.w $e0,0,$e2,0,$e4,0,$e6,0
        dc.w $108,2,$10a,2,$8e,$2c61,$90,$2ce1,$92,$28,$94,$e0
        dc.l $fffffffe
CopperTailEnd:
