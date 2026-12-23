**Wiki:** [Home](Home.md) | [Architektura](Architecture.md) | [Mapa Pamieci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [WHDLoad](WHDLoad-HAL.md) | [API](API-Reference.md)

---

# Standard WHDLoad Slave & Potok Budowania

## Wymagania dla pliku `.slave`
1. **Kod 100% pozycyjnie niezalezny (`-pic`):** Kompilacja `vasmm68k_mot` z flaga `-pic` wymusza adresowanie wzgledne `(pc)` i calkowicie eliminuje blok `HUNK_RELOC32` (`$000003EC`).
2. **Brak wzorca `$000003EC` w bajtach:** Stale porownawcze w kodzie slave'a sa budowane dynamicznie (`move.w #$03ec,d0`), aby audyt binarny nie wykrywal falszywych naglowkow relokacji.
3. **Tagi `resload_Control`:** Uzywany jest czysty znacznik `TAG_DONE` bez przestarzalego `WHDLTAG_CHIPPTR`.
4. **Obsluga przerwan VBL:** Wektor poziomu 3 (`$6C.w`) kieruje do `vbl_irq` z odblokowanym przerwaniem `VERTB` (`$C020` w `INTENA`).

## Jednohunkowy plik wykonywalny (`vlink -mall`)
* `vasmm68k_mot` generuje plik obiektowy `-Fhunk`, a `vlink -bamigahunk -mall -s` scala wszystkie 18 sekcji silnika i gry w **1 spojny hunk (`hunks=1`)**.
* Po linkowaniu skrypt `tools/build_fs2.py` zeruje bit `0x40000000` (`MEMF_CHIP`) w pierwszym slowie tablicy rozmiarow hunka (`offset 20`), wymuszajac alokacje `MEMF_ANY` w `ExpMem`.
