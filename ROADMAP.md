# Mapa Drogowa i Uczciwy Status Silnika — OpenSpace AGA

## 1. Zweryfikowane i działające w praktyce (`[x]`)
- [x] **Natywny rasteryzer 3D 640×480 AGA (256 kolorów)** z 16-bitowym Z-Bufferem (`614 KB`) i konwerterem C2P (`engine/aura3d_v2.i`).
- [x] **6 modeli 3D floty GTVA i Shivan/Qahtadnan** z mapowaniem tekstur UV `128×128` (`fs2_models.i`, `fs2_texbank.bin`).
- [x] **Dynamiczne oświetlenie kierunkowe 3D + zanik odległościowy w mgławicy** (`engine/aura3d_v2.i`).
- [x] **Własne lasery Subach HL-7 oraz rakiety samonaprowadzające MX-50** z detekcją trafień promień–sfera (`fso_fvi_ray_sphere`), iskrzeniem na pancerzu i licznikiem zestrzeleń (`fs2_world.i`).
- [x] **Wiązki energetyczne okrętów liniowych (`Capital Ship Beam Cannons`)** między okrętami liniowymi w przestrzeni 3D (`fs2_world.i`).
- [x] **Mikser dźwięku Paula 28 000 Hz** (`paula14_dsp.i`) z efektami broni, eksplozjami i strumieniowaną muzyką `.adp`.
- [x] **Interaktywny Hangar (`Mainhall`)** z wyborem 29 misji kampanii (`data/m00.pak .. m28.pak`), Poligonem Testowym (`m29.pak`) oraz trybem **Solaris 3D Workbench** (`./start_workbench.sh`).

## 2. W trakcie prac / wymagające przebudowy (`[?]`)
- [?] **AI walki kołowej i manewrów przestrzennych (`fs2_update_shivan_ai`):** statki AI nadal kręcą się wokół siebie na środku ekranu zamiast latać po szerokich łukach z pełną orientacją wektorową `Forward/Up/Right`.
- [?] **Tor lotu i rzutowanie pocisków AI / skrzydłowych (`fs2_update_and_draw_bolts`):** pojedyncze wiązki laserowe skrzydłowego/wroga nadal potrafią zbiegać się w punkcie celownika `(320, 240)` przy rzutowaniu perspektywicznym.
- [?] **Fizyka lotu 6DoF i kamera zewnętrzna `F2` (`fs2_flight.i`):** sterowanie obrotem w przestrzeni oraz pełne cofnięcie kamery za rufę myśliwca w widoku `F2` wymagają poprawy.
- [?] **Gładka geometria modeli doczytywanych z dysku (`data/shp_6.msh`):** automatyczny parser `.pof` wymaga lepszego łączenia wielokątów dla dużych stacji orbitalnych.
- [?] **Komunikaty głosowe komputera pokładowego *Betty* (`28 kHz`) i zdarzenia misji (`#Events`):** podpięte w kodzie, wymagają weryfikacji odsłuchowej i testów w misjach.
