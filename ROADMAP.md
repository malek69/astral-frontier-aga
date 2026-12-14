# OpenSpace AGA — Plan Rozwoju Silnika (Mapa Drogowa v2.1+)

## Cel nadrzędny: Pełna matematyka przestrzeni 3D i 100% grywalności Misji 1 (*Eyes in the Dark*) od startu do podsumowania

### Kamień Milowy 1 — Kompletna Matematyka 3D, Walka i Uzbrojenie
1. **Wektorowa matematyka 3D (`fs2_math_fso.i`):**
   * Pełny iloczyn skalarny (`vm_vec_dot`) i wektorowy (`vm_vec_cross`) dla macierzy orientacji okrętów `(rvec, uvec, fvec)`.
   * Prawdziwy algorytm przecięcia odcinka lotu pocisku ze sferą okrętu (`fvi_ray_sphere`) z promieniem dopasowanym do klasy jednostki (myśliwiec vs krążownik/stacja).
   * Zaawansowane AI 3D (`ai_turn_towards_vector`): obrót statku w stronę celu w pełnych 3 osiach oraz strzelanie dopiero wtedy, gdy cel znajduje się w przednim stożku ognia (`dot(fvec, to_target) > cos(20°)`).
2. **Systemy walki i uzbrojenie:**
   * Wieżyczki obrony punktowej (`TGUN` / Flak) na wielkich okrętach liniowych (*FNS Artemis*, *Sinarus*).
   * Prawdziwe 4-kwadrantowe tarcze kierunkowe (przód, tył, lewa, prawa burta) oraz zużycie energii broni z paska **ETS**.

### Kamień Milowy 2 — Dynamiczny Loader Modeli z Dysku & Oświetlenie 3D
1. **Doczyt modeli z dysku pod misję (`data/shp_XX.msh`):** ładowanie z dysku tylko tych modeli `.pof` z `packs/slrs-assets`, które biorą udział w bieżącej misji (stacja *Durius Installation*, bramy skoku, *Harrier*, *Comet Gunship*, *Defiant Corvette*).
2. **Dynamiczne światło kierunkowe 3D i przycinanie bliskie:** dynamiczne rozjaśnianie/przyciemnianie ścianek bryły względem wektora słońca sektora + gładkie obcinanie trójkątów przecinających płaszczyznę bliską kamery (`Near-Plane Frustum Clipping`).

### Kamień Milowy 3 — Silnik Zdarzeń Misji (`#Events`) & Pełne Audio Moda
1. **Wykonawca zdarzeń SEXP z pliku `.fs2`:** przylot drugiej fali wrogów z wiru nadprzestrzennego (`Arrival Cue`), dynamiczne komunikaty radiowe w trakcie walki oraz warunki zwycięstwa/porażki powiązane z przetrwaniem okrętu flagowego.
2. **Rozkazy dla skrzydłowych i głos komputera *Betty*:** działające polecenia pod klawiszem `V`/`C` (*Atakuj mój cel*, *Osłaniaj mnie*) oraz komunikaty głosowe z `packs/slrs-audio/data/sounds/betty*.ogg`.
