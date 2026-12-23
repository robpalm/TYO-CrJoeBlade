        section ReplayCode,code
; Original 15-instrument Soundtracker replay, relocated from $40030-$40499.
; The six-tick row schedule, Paula DMA sequencing and effects are retained.
; Caller owns all four audio channels and invokes MusicTick once per PAL VBlank.

MusicInitSamples:
        MOVE.L #MusicSamples+$0,Instrument1
        MOVE.L #MusicSamples+$1bbc,Instrument2
        MOVE.L #MusicSamples+$3ee4,Instrument3
        MOVE.L #MusicSamples+$6144,Instrument4
        MOVE.L #MusicSamples+$85fc,Instrument5
        MOVE.L #MusicSamples+$aca8,Instrument6
        MOVE.L #MusicSamples+$d354,Instrument7
        MOVE.L #MusicSamples+$d354,Instrument8
        MOVE.L #MusicSamples+$d354,Instrument9
        MOVE.L #MusicSamples+$d354,Instrument10
        MOVE.L #MusicSamples+$d354,Instrument11
        MOVE.L #MusicSamples+$e2f4,Instrument12
        MOVE.L #MusicSamples+$ebf0,Instrument13
        MOVE.L #MusicSamples+$f168,Instrument14
        MOVE.L #MusicSamples+$f618,Instrument15
        MOVEA.L #Instrument1,A0
        CLR.L D0
ClearSampleStarts:
        MOVEA.L 0(A0,D0.L),A1
        CLR.L (A1)
        ADDQ.L #4,D0
        CMPI.L #$0000003c,D0
        BNE.W ClearSampleStarts
        LEA MusicScore+$0,A0
        MOVE.B 470(A0),SongLength
        RTS
MusicStart:
        MOVE.W #$ffff,ReplayEnabled
        MOVE.W #$0000,AUD0VOL
        MOVE.W #$0000,AUD1VOL
        MOVE.W #$0000,AUD2VOL
        MOVE.W #$0000,AUD3VOL
        CLR.W ReplayTickCounter
        CLR.L SongPosition
        CLR.L PatternOffset
        RTS
MusicStop:
        CLR.W ReplayEnabled
        MOVE.W #$0000,AUD0VOL
        MOVE.W #$0000,AUD1VOL
        MOVE.W #$0000,AUD2VOL
        MOVE.W #$0000,AUD3VOL
        MOVE.W #$000f,DMACON
        RTS
MusicTick:
        MOVEM.L D0-D7/A0-A6,-(A7)
        CMPI.W #$0000,ReplayEnabled
        BEQ.S TickReturn
        ADDQ.W #1,ReplayTickCounter
        CMPI.W #$0006,ReplayTickCounter
        BNE.S ApplyEffects
        CLR.W ReplayTickCounter
        BRA.W ReadPatternRow
TickReturn:
        MOVEM.L (A7)+,D0-D7/A0-A6
        RTS
ApplyEffects:
        LEA Channel0,A6
        CMPI.B #$00,3(A6)
        BEQ.S EffectChannel1
        MOVEA.L #$00dff0a0,A5
        BSR.S ChannelEffect
EffectChannel1:
        LEA Channel1,A6
        CMPI.B #$00,3(A6)
        BEQ.S EffectChannel2
        MOVEA.L #$00dff0b0,A5
        BSR.S ChannelEffect
EffectChannel2:
        LEA Channel2,A6
        CMPI.B #$00,3(A6)
        BEQ.S EffectChannel3
        MOVEA.L #$00dff0c0,A5
        BSR.S ChannelEffect
EffectChannel3:
        LEA Channel3,A6
        CMPI.B #$00,3(A6)
        BEQ.S EffectsReturn
        MOVEA.L #$00dff0d0,A5
        BSR.S ChannelEffect
EffectsReturn:
        MOVEM.L (A7)+,D0-D7/A0-A6
        RTS
ChannelEffect:
        MOVE.B 2(A6),D0
        ANDI.B #$0f,D0
        CMPI.B #$01,D0
        BEQ.W Arpeggio
        CMPI.B #$02,D0
        BEQ.W PitchSlide
        RTS
Arpeggio:
        CMPI.W #$0001,ReplayTickCounter
        BEQ.S ArpeggioHigh
        CMPI.W #$0002,ReplayTickCounter
        BEQ.S ArpeggioLow
        CMPI.W #$0003,ReplayTickCounter
        BEQ.S ArpeggioBase
        CMPI.W #$0004,ReplayTickCounter
        BEQ.S ArpeggioHigh
ArpeggioTick5:
        CMPI.W #$0005,ReplayTickCounter
        BEQ.S ArpeggioLow
        RTS
ArpeggioHigh:
        CLR.L D0
        MOVE.B 3(A6),D0
        LSR.B #4,D0
        BRA.S FindArpeggioPeriod
ArpeggioLow:
        CLR.L D0
        MOVE.B 3(A6),D0
        ANDI.B #$0f,D0
        BRA.S FindArpeggioPeriod
ArpeggioBase:
        MOVE.W 16(A6),D2
        BRA.S WriteArpeggioPeriod
FindArpeggioPeriod:
        LSL.L #1,D0
        CLR.L D1
        MOVE.W 16(A6),D1
        LEA PeriodTable+$0,A0
SearchPeriod:
        MOVE.W 0(A0,D0.L),D2
        CMP.W (A0),D1
        BEQ.S WriteArpeggioPeriod
        ADDQ.L #2,A0
        BRA.S SearchPeriod
WriteArpeggioPeriod:
        MOVE.W D2,6(A5)
        RTS
PitchSlide:
        CLR.L D0
        MOVE.B 3(A6),D0
        LSR.B #4,D0
        CMPI.B #$00,D0
        BEQ.S SlideDown
        ADD.W D0,(A6)
        MOVE.W (A6),6(A5)
        RTS
SlideDown:
        CLR.L D0
        MOVE.B 3(A6),D0
        ANDI.B #$0f,D0
        CMPI.B #$00,D0
        BEQ.S SlideReturn
        SUB.W D0,(A6)
        MOVE.W (A6),6(A5)
SlideReturn:
        RTS
ReadPatternRow:
        LEA MusicScore+$0,A0
        MOVEA.L A0,A3
        ADDA.L #$0000000c,A3
        MOVEA.L A0,A2
        ADDA.L #$000001d8,A2
        ADDA.L #$00000258,A0
        MOVE.L SongPosition,D0
        CLR.L D1
        MOVE.B 0(A2,D0.L),D1
        MULU #$0400,D1
        ADD.L PatternOffset,D1
        CLR.W PendingDMA
        MOVEA.L #$00dff0a0,A5
        LEA Channel0,A6
        BSR.W PlayChannel
        MOVEA.L #$00dff0b0,A5
        LEA Channel1,A6
        BSR.W PlayChannel
        MOVEA.L #$00dff0c0,A5
        LEA Channel2,A6
        BSR.W PlayChannel
        MOVEA.L #$00dff0d0,A5
        LEA Channel3,A6
        BSR.W PlayChannel
        MOVE.L #$0000012c,D0
WaitSampleRestart:
        DBF D0,WaitSampleRestart
        MOVE.L #$00008000,D0
        ADD.W PendingDMA,D0
        MOVE.W D0,DMACON
        MOVEA.L #Channel3,A6
        CMPI.W #$0001,14(A6)
        BNE.S SetChannel2Loop
        MOVE.L 10(A6),AUD3LCH
        MOVE.W 14(A6),AUD3LEN
SetChannel2Loop:
        MOVEA.L #Channel2,A6
        CMPI.W #$0001,14(A6)
        BNE.S SetChannel1Loop
        MOVE.L 10(A6),AUD2LCH
        MOVE.W 14(A6),AUD2LEN
SetChannel1Loop:
        MOVEA.L #Channel1,A6
        CMPI.W #$0001,14(A6)
        BNE.S SetChannel0Loop
        MOVE.L 10(A6),AUD1LCH
        MOVE.W 14(A6),AUD1LEN
SetChannel0Loop:
        MOVEA.L #Channel0,A6
        CMPI.W #$0001,14(A6)
        BNE.S AdvanceRow
        MOVE.L 10(A6),AUD0LCH
        MOVE.W 14(A6),AUD0LEN
AdvanceRow:
        ADDI.L #$00000010,PatternOffset
        CMPI.L #$00000400,PatternOffset
        BNE.S RowReturn
        CLR.L PatternOffset
        ADDQ.L #1,SongPosition
        CLR.L D0
        MOVE.W SongLengthWord,D0
        MOVE.L SongPosition,D1
        CMP.W D0,D1
        BNE.S RowReturn
        CLR.L SongPosition
RowReturn:
        MOVEM.L (A7)+,D0-D7/A0-A6
        RTS
PlayChannel:
        MOVE.L 0(A0,D1.L),(A6)
        ADDQ.L #4,D1
        CLR.L D2
        MOVE.B 2(A6),D2
        ANDI.B #$f0,D2
        LSR.B #4,D2
        CMPI.B #$00,D2
        BEQ.S TriggerNote
        CLR.L D3
        LEA InstrumentPointers,A1
        MOVE.L D2,D4
        MULU #$0004,D2
        MULU #$001e,D4
        MOVE.L 0(A1,D2.L),4(A6)
        MOVE.W 0(A3,D4.L),8(A6)
        MOVE.W 2(A3,D4.L),18(A6)
        MOVE.W 4(A3,D4.L),D3
        CMPI.W #$0000,D3
        BEQ.S NoRepeatOffset
        MOVE.L 4(A6),D2
        ADD.L D3,D2
        MOVE.L D2,4(A6)
        MOVE.L D2,10(A6)
        MOVE.W 6(A3,D4.L),8(A6)
        MOVE.W 6(A3,D4.L),14(A6)
        MOVE.W 18(A6),8(A5)
        BRA.S TriggerNote
NoRepeatOffset:
        MOVE.L 4(A6),D2
        ADD.L D3,D2
        MOVE.L D2,10(A6)
        MOVE.W 6(A3,D4.L),14(A6)
        MOVE.W 18(A6),8(A5)
TriggerNote:
        CMPI.W #$0000,(A6)
        BEQ.S ChannelReturn
        MOVE.W (A6),16(A6)
        MOVE.W 20(A6),DMACON
        MOVE.L 4(A6),0(A5)
        MOVE.W 8(A6),4(A5)
        MOVE.W 0(A6),6(A5)
        MOVE.W 20(A6),D0
        OR.W D0,PendingDMA
ChannelReturn:
        RTS

        section ReplayData,data
ReplayState:
Channel0 equ ReplayState+$0
Channel1 equ ReplayState+$16
Channel2 equ ReplayState+$2c
Channel3 equ ReplayState+$42
InstrumentPointers equ ReplayState+$54
Instrument1 equ ReplayState+$58
Instrument2 equ ReplayState+$5c
Instrument3 equ ReplayState+$60
Instrument4 equ ReplayState+$64
Instrument5 equ ReplayState+$68
Instrument6 equ ReplayState+$6c
Instrument7 equ ReplayState+$70
Instrument8 equ ReplayState+$74
Instrument9 equ ReplayState+$78
Instrument10 equ ReplayState+$7c
Instrument11 equ ReplayState+$80
Instrument12 equ ReplayState+$84
Instrument13 equ ReplayState+$88
Instrument14 equ ReplayState+$8c
Instrument15 equ ReplayState+$90
PatternOffset equ ReplayState+$94
SongPosition equ ReplayState+$98
ReplayTickCounter equ ReplayState+$9c
PendingDMA equ ReplayState+$9e
SongLengthWord equ ReplayState+$a0
SongLength equ ReplayState+$a1
ReplayEnabled equ ReplayState+$a2
; Four 22-byte channel records followed by instrument pointers and sequencer counters.
        dc.w $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w $0000,$0000,$0001,$0000,$0000,$0000,$0000,$0000
        dc.w $0000,$0000,$0000,$0000,$0000,$0002,$0000,$0000
        dc.w $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w $0004,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w $0000,$0000,$0000,$0008,$0000,$0000,$0000,$0000
        dc.w $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
        dc.w $0000,$0000

PeriodTable:
        dc.w $0358,$0328,$02fa,$02d0,$02a6,$0280,$025c,$023a
        dc.w $021a,$01fc,$01e0,$01c5,$01ac,$cdb1,$ece6,$f00a
        dc.w $0bf6,$cbda,$d1d2,$e6ff,$1733,$4b53,$5639,$1ac6
        dc.w $a6ae,$c3d4,$f615,$2435,$3a2c,$1b2b,$07e6,$f008
        dc.w $05ea,$cbd8,$cfd2,$e502,$1333

MusicScore: incbin "assets/audio/bluesong-score.bin"
        even
        section ReplaySamples,data_c
MusicSamples: incbin "assets/audio/bluesong-samples.s8"
        even
