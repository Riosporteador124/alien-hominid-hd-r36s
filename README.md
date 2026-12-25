# Alien Hominid HD · R36S

![Alien Hominid HD · Dani](alien-hominid-hd.webp)

**[Descargar alien-hominid-hd-r36s.zip](https://github.com/Riosporteador124/alien-hominid-hd-r36s/releases/download/r36s-2026-12-23/alien-hominid-hd-r36s.zip)** · [Releases](https://github.com/Riosporteador124/alien-hominid-hd-r36s/releases) · [SHA-256](SHA256SUMS.txt)

> **Copia original** · Necesitas tu propia copia original del juego de PC. El adaptador utiliza los archivos directamente. El ZIP del adaptador no incluye el juego.

Adquiere el juego en [Steam](https://store.steampowered.com/app/1285360/Alien_Hominid_HD/?l=spanish).

**Versión requerida** · Windows de 32 bits · The Behemoth

**Probado por Dani en dArkOSRE, dArkOSClone, dArkOSEN y ArkOSClone.**

**Rendimiento en R36S** · Hasta 60 FPS mediante interpolación según Dani. La lógica conserva 30 pasos por segundo. El contador mide los cuadros presentados y puede variar según la escena.

## Código del adaptador

[Explorar el código en GitHub](src/) · [Alien Hominid HD.sh](src/Alien%20Hominid%20HD.sh)

El lanzador comprueba los datos originales y configura la ejecución. Los scripts de compatibilidad preparan la memoria, los gráficos y las bibliotecas.

- [memory-session.sh](src/alienhominidhd/compat/memory-session.sh)
- [native-graphics.sh](src/alienhominidhd/compat/native-graphics.sh)
- [portcompat.sh](src/alienhominidhd/compat/portcompat.sh)
- [portlibs.sh](src/alienhominidhd/compat/portlibs.sh)

La carpeta `src/` reúne los archivos de código disponibles en el paquete de distribución. Es una publicación parcial. Faltan componentes para recompilar el port completo desde cero. Para jugar, descarga el ZIP de [Releases](https://github.com/Riosporteador124/alien-hominid-hd-r36s/releases/latest) y usa tu propia copia del juego.

## Instalación

1. Extrae alien-hominid-hd-r36s.zip en ports/ de la microSD. Deja Alien Hominid HD.sh junto a la carpeta alienhominidhd/.
2. Copia la carpeta data completa en ports/alienhominidhd/gamedata/. Comprueba que exista data/game/alien.pak y conserva game, levels, fonts, loc, sounds y music dentro de data.
3. Abre Alien Hominid HD desde Ports. El lanzador reconoce los paquetes automáticamente. Mantén los .pak sin extraer.

## Controles

- Cruceta o stick izquierdo · movimiento
- A · saltar o aceptar / B · granada o volver
- X · disparar / Y · interactuar o usar vehículos
- Abajo + Y · cavar / L1 y R1 · rodar
- Start · pausar o saltar la introducción / Select · continuar con una moneda
- R3 · mostrar u ocultar los FPS
- Select + Start · salir

## Cómo se adaptó

El motor Linux ARM64 lee los paquetes COK6.BREC de la edición HD y usa EGL y OpenGL ES 2 con búfer de esténcil. La interpolación suaviza la imagen sin acelerar la física. La pantalla completa conserva el HUD. Para mantener la proporción original, crea un archivo vacío llamado `formato_original.txt` en `alienhominidhd/`. El juego es local.

## Si no arranca

Comprueba la edición de PC y consulta `alienhominidhd/log.txt`. Conserva `alienhominidhd/state/` al actualizar.

SHA-256 de referencia de `data/game/alien.pak`

```text
6c20ceca4b3f1d6639bc910f9fe1e6c67a31066910ed13b938308c83649d20fc
```
