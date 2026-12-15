# Mapa Drogowa i Uczciwy Status Silnika — OpenSpace AGA

## 1. Zweryfikowane i działające w praktyce (`[x]`)
- [x] **Natywny rasteryzer 3D 640×480 AGA (256 kolorów)** z 16-bitowym Z-Bufferem (`614 KB`) i konwerterem C2P (`engine/aura3d_v2.i`).
- [x] **6 modeli 3D floty GTVA i Shivan/Qahtadnan** z mapowaniem tekstur UV `128×128` (`fs2_models.i`, `fs2_texbank.bin`).
- [x] **Dynamiczne oświetlenie kierunkowe 3D + zanik odległościowy w mgławicy** (`engine/aura3d_v2.i`).
- [x] **Własne lasery Subach HL-7 oraz rakiety samonaprowadzające MX-50** z detekcją trafień promień–sfera (`fso_fvi_ray_sphere`), iskrzeniem na pancerzu i licznikiem zestrzeleń (`fs2_world.i`).
- [x] **Wiązki energetyczne okrętów liniowych (`Capital Ship Beam Cannons`)** między okrętami liniowymi w przestrzeni 3D (`fs2_world.i`).
- [x] **Mikser dźwięku Paula 28 000 Hz** (`paula14_dsp.i`) z efektami broni, eksplozjami i strumieniowaną muzyką `.adp`.
- [x] **Stanowe AI walki kołowej i okrętów liniowych (`fs2_update_shivan_ai`):** maszyna stanów `ATTACK_RUN -> BREAK_OFF -> RE_ENGAGE_TURN` z przelotami i szerokimi łukami 3D dla myśliwców oraz stabilnym kursem i wieżyczkami `TGUN` dla okrętów liniowych (`fs2_world.i`).
- [x] **Czyste rzutowanie pocisków 3D (`fs2_update_and_draw_bolts`):** rozszerzenie 32-bitowego dzielnika `divs.l`, *guard-band* kąta widzenia dla ogona i głowy pocisku (usunięcie przyklejania wiązek do celownika `320,240`) oraz ochrona licznika pętli kolizji (`fs2_world.i`).
- [x] **Fizyka lotu 6DoF 360° i kamera pościgu `F2` (`fs2_flight.i`, `fs2_world.i`):** lokalna integracja bazy wektorowej `Right/Up/Forward` z re-ortonormalizacją Grama-Schmidta (pełne pętle i beczki `Z`/`X` bez blokowania osi) oraz kamera `F2` cofnięta `480` jedn. za rufą i `115` jedn. ponad myśliwcem.
- [x] **Interaktywny Hangar (`Mainhall`)** z wyborem 29 misji kampanii (`data/m00.pak .. m28.pak`), Poligonem Testowym (`m29.pak`) oraz trybem **Solaris 3D Workbench** (`./start_workbench.sh`).

## 2. W trakcie prac / wymagające przebudowy (`[?]`)

- [?] **Gładka geometria modeli doczytywanych z dysku (`data/shp_6.msh`):** automatyczny parser `.pof` wymaga lepszego łączenia wielokątów dla dużych stacji orbitalnych.
- [?] **Komunikaty głosowe komputera pokładowego *Betty* (`28 kHz`) i zdarzenia misji (`#Events`):** podpięte w kodzie, wymagają weryfikacji odsłuchowej i testów w misjach.
