# Laboratorio 8 — Microprocesadores

Práctica bare-metal en **ensamblador ARM Thumb** para el STM32G431KB. El programa toma lecturas analógicas con ADC2 y representa el nivel leído usando LEDs conectados a GPIOB.

## Contenido

- `Project/main.s`: configuración del ADC, lectura por polling y actualización de LEDs.
- `Project/Device/`: archivos de inicio y definición del dispositivo STM32G431.
- `Reporte laboratorio 8.pdf`: reporte de la práctica.
- Archivos `.csolution.yml` y `.cproject.yml`: configuración de CMSIS-Toolbox.

## Requisitos

- CMSIS-Toolbox 2.12 o compatible.
- ARM Compiler 6 (AC6) y los packs ARM CMSIS y Keil STM32G4xx DFP.
- STM32G431KB y el circuito/placa correspondiente para observar las entradas y salidas físicas.

## Compilación

Desde la raíz del repositorio:

```bash
csolution convert Lab8_AngelCamargo_24003664.csolution.yml
cbuild Lab8_AngelCamargo_24003664.csolution.yml -c Project.Debug+STM32G431KB
```

La práctica configura PA0 como entrada analógica y usa PB0, PB4, PB5 y PB6 para las salidas de LEDs. Verifica el cableado antes de ejecutar el programa en hardware.
