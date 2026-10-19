    PRESERVE8
    THUMB
IGNORAR_ADC    EQU 0
RCC_AHB2ENR   EQU 0x4002104C
GPIOA_BASE    EQU 0x48000000
GPIOB_BASE    EQU 0x48000400
ADC2_BASE     EQU 0x50000100
ADC12_CCR     EQU 0x50000308
LED_MASK      EQU 0x71

    AREA lab_adc, CODE, READONLY
    EXPORT main
    EXPORT __main
    EXPORT adc_config
    EXPORT led_config
    EXPORT adc_read
    EXPORT led_write

__main
main
    BL led_config
    BL adc_config
loop
    BL adc_read                 ; R0 = lectura de 12 bits.
    BL led_write
    B loop

led_config
    ; Habilitar reloj de GPIOB.
    LDR R0, =RCC_AHB2ENR
    LDR R1, [R0]
    ORR R1, R1, #2
    STR R1, [R0]
    LDR R1, [R0]

    ; D3 = PB0, D12 = PB4, D11 = PB5 y D6 = PB6: salidas digitales.
    LDR R0, =GPIOB_BASE
    MOV R1, #LED_MASK
    LSL R1, R1, #16
    STR R1, [R0, #0x18]        ; Precargar salidas apagadas.
    LDR R1, [R0]
    LDR R2, =0x00003F03
    BIC R1, R1, R2
    LDR R2, =0x00001501
    ORR R1, R1, R2
    STR R1, [R0]

    LDR R0, =0x48000404       ; GPIOB_OTYPER
    LDR R1, [R0]
    BIC R1, R1, #0x71
    STR R1, [R0]

    LDR R0, =GPIOB_BASE
    LDR R1, [R0, #0x0C]
    LDR R2, =0x00003F03
    BIC R1, R1, R2             ; Sin pull-up/pull-down en los LEDs.
    STR R1, [R0, #0x0C]
    BX LR

adc_config
    LDR R0, =RCC_AHB2ENR
    LDR R1, [R0]
    LDR R2, =0x00002001        ; GPIOAEN y ADC12EN.
    ORR R1, R1, R2
    STR R1, [R0]
    LDR R1, [R0]

    LDR R0, =GPIOA_BASE
    LDR R1, [R0, #0x00]
    ORR R1, R1, #3             ; PA0 analogico (MODER0 = 11).
    STR R1, [R0, #0x00]
    LDR R1, [R0, #0x0C]
    BIC R1, R1, #3             ; Sin resistencias internas en PA0.
    STR R1, [R0, #0x0C]

    LDR R0, =ADC12_CCR
    LDR R1, [R0]
    LDR R2, =0x00030000
    BIC R1, R1, R2
    ORR R1, R1, R2             ; CKMODE = 11: HCLK/4.
    STR R1, [R0]

    LDR R0, =ADC2_BASE
    MOV R1, #0
    STR R1, [R0, #0x04]        ; IER: polling, sin interrupciones.
    STR R1, [R0, #0x0C]        ; CFGR: 12 bits, alineado derecha,
                              ; conversion individual por software.
    STR R1, [R0, #0x10]        ; CFGR2: sin sobremuestreo.
    STR R1, [R0, #0xB0]        ; DIFSEL: single-ended.
    MOV R1, #0x30
    STR R1, [R0, #0x14]        ; Canal 1: muestreo de 247.5 ciclos.
    MOV R1, #0x40
    STR R1, [R0, #0x30]        ; SQR1: una conversion, SQ1 = canal 1.

    LDR R1, [R0, #0x08]
    BIC R1, R1, #0x20000000    ; Salir de deep-power-down.
    STR R1, [R0, #0x08]
    ORR R1, R1, #0x10000000    ; Habilitar regulador del ADC.
    STR R1, [R0, #0x08]
    LDR R2, =10000             ; Supera los 20 us con HSI de 16 MHz.
regulator_wait
    SUBS R2, R2, #1
    BNE regulator_wait
    LDR R1, [R0, #0x08]
    BIC R1, R1, #0x40000000    ; Calibracion single-ended.
    ORR R1, R1, #0x80000000    ; Iniciar calibracion con ADC apagado.
    STR R1, [R0, #0x08]
calibration_wait
    LDR R1, [R0, #0x08]
    TST R1, #0x80000000
    BNE calibration_wait
    MOV R2, #100               ; Esperar mas de 4 ciclos del ADC.
calibration_delay
    SUBS R2, R2, #1
    BNE calibration_delay

    MOV R1, #1
    STR R1, [R0, #0x00]        ; Limpiar ADRDY (escribir 1).
    LDR R1, [R0, #0x08]
    ORR R1, R1, #1             ; ADEN: habilitar ADC2.
    STR R1, [R0, #0x08]
adc_ready_wait
    LDR R1, [R0, #0x00]
    TST R1, #1
    BEQ adc_ready_wait
    BX LR

adc_read
    LDR R1, =ADC2_BASE
    MOV R2, #0x1C
    STR R2, [R1, #0x00]        ; Limpiar EOC, EOS y OVR.
    LDR R2, [R1, #0x08]
    ORR R2, R2, #4             ; ADSTART: iniciar conversion.
    STR R2, [R1, #0x08]
conversion_wait
    LDR R2, [R1, #0x00]
    TST R2, #4                 ; Esperar EOC.
    BEQ conversion_wait
    LDR R0, [R1, #0x40]        ; DR: lectura del potenciometro.
    BX LR

led_write
    
    MOV R1, #0
    LDR R2, =820
    CMP R0, R2
    BLO update_leds
    ORR R1, R1, #0x40          ; LED4 = D6/PB6.
    LDR R2, =1639
    CMP R0, R2
    BLO update_leds
    ORR R1, R1, #0x20          ; LED3 = D11/PB5.
    LDR R2, =2458
    CMP R0, R2
    BLO update_leds
    ORR R1, R1, #0x10          ; LED2 = D12/PB4.
    LDR R2, =3277
    CMP R0, R2
    BLO update_leds
    ORR R1, R1, #0x01          ; LED1 = D3/PB0.
update_leds
    MOV R2, #LED_MASK
    BIC R2, R2, R1
    LSL R2, R2, #16            ; Apagar los LEDs no seleccionados.
    ORR R1, R1, R2
    LDR R3, =GPIOB_BASE
    IF IGNORAR_ADC = 0
    STR R1, [R3, #0x18]        
    ENDIF
    BX LR

    ALIGN
    END
