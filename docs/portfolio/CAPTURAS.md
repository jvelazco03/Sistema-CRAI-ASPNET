# Galería funcional
Capturas reales de Microsoft Edge ejecutado contra IIS Express en localhost y SQL LocalDB desechable. [CI F6](https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/51668293298) · [Trabajo Windows 2025](https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/51668293298/job/159714078018). Commit ejecutado: `d661359fa56b9f6763a9f1b9c18078d5601aafbc`.

Todas las pantallas se revisaron visualmente; credenciales vacías en acceso, cuentas y libros ficticios, sin información personal. El navegador bloqueó recursos externos: se observan portadas e iconos ausentes, no se maquillaron las imágenes. La bandeja fue capturada antes de confirmar la operación; no se efectuó ningún pago.

## Acceso (1280 × 900)
![Formulario de acceso con campos vacíos](screenshots/login.jpg)

## Catálogo de administrador (1280 × 900)
![Catálogo con libros ficticios y disponibilidad](screenshots/catalog.jpg)

## Bandeja (1280 × 900)
![Bandeja de reserva con una línea ficticia y total simulado](screenshots/cart.jpg)

## Catálogo de alumno móvil (390 × 844)
![Catálogo en viewport móvil](screenshots/mobile.jpg)

## Integridad
| Archivo | Bytes | SHA-256 |
|---|---:|---|
| login.jpg | 18760 | `65a855b5921e874e226be7a54aa63f32c1051731349a4f1c4d8742b17f88b01c` |
| catalog.jpg | 67384 | `7936938665a1a17d03d77672e8cee0d0963d044e4bcb4c896c25457a2901c3ac` |
| cart.jpg | 44688 | `dd4130ce22cc13575401d976de012c67ab4eb89941916603166742e351dceea0` |
| mobile.jpg | 22550 | `5e08b29c12c2117a97daa3177c872388a94d240a94b690c5106b369b5a40b9ec` |

Los cuatro SHA-256 coinciden con los generados por CI. No son diseños ni mockups. Reproducción: establecer `CRAI_PORTFOLIO_CAPTURE=1` exclusivamente en el laboratorio indicado en README y ejecutar el arnés de regresión. El trabajo no carga artefactos de Actions; las imágenes acotadas se recuperaron del log y se guardaron como archivos Git.
