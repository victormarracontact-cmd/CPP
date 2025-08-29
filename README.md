# CPP - Cestno Prometni Predpisi

## Opis aplikacije

CPP je napredna iOS aplikacija za učenje cestno prometnih predpisov, ki je posebej prilagojena slovenskim predpisom. Aplikacija omogoča uporabnikom lažji dostop do informacij, bolj zanesljivo učenje in vključuje funkcionalnost umetne inteligence za dodatno pomoč pri učenju.

## Glavne funkcionalnosti

### 🏠 **Domov**
- Pregled vseh kategorij
- Hitri dostop do testov in AI pomoči
- Navigacija po glavnih funkcijah aplikacije

### 📚 **Učenje**
- Organizirano učenje po kategorijah
- Podrobne razlage vsakega vprašanja
- Indikator težavnosti (1-5 zvezdic)
- Možnost testiranja po kategorijah

### ❓ **Testiranje**
- Naključni testi z 10 vprašanji
- Testi po specifičnih kategorijah
- Takojšnja povratna informacija
- Razlage pravilnih odgovorov
- Shranjevanje napredka

### 🤖 **AI Pomoč**
- Inteligentni odgovori na vprašanja
- Predlagana vprašanja za vsako kategorijo
- Zgodovina pogovorov
- Kontekstualna pomoč glede na izbrano kategorijo

### 📊 **Napredek**
- Splošna statistika uspešnosti
- Napredek po kategorijah
- Grafični prikaz rezultatov
- Nedavni rezultati testov
- Filtri po kategorijah

## Kategorije vprašanj

Aplikacija vključuje naslednje kategorije cestno prometnih predpisov:

1. **Semaforji in prometne luči** - Osnovna pravila o semaforjih
2. **Hitrosti** - Omejitve hitrosti v različnih območjih
3. **Prometni znaki** - Razlaga različnih prometnih znakov
4. **Križišča** - Pravila o prednosti in križiščih
5. **Prehitevanje** - Pravila za varno prehitevanje
6. **Svetlobe in signalizacija** - Smerne luči in druge svetlobe
7. **Pešci in peš prehodi** - Pravila o pešcih
8. **Varnost in oprema** - Varnostne funkcije vozil
9. **Prednost in sodelovanje** - Pravila o prednosti

## Tehnologije

- **SwiftUI** - Moderna UI framework
- **SwiftData** - Lokalna podatkovna baza
- **Charts** - Grafični prikaz podatkov
- **Async/Await** - Asinhrono programiranje

## Značilnosti AI pomoči

AI sistem v aplikaciji:

- **Analizira vprašanja** uporabnikov
- **Ponuja kontekstualne odgovore** glede na izbrano kategorijo
- **Predlaga povezana vprašanja** za nadaljnje učenje
- **Shranjuje zgodovino pogovorov** za lažji dostop
- **Prilagaja odgovore** glede na slovenske predpise

## Namestitev in uporaba

1. **Odprite projekt** v Xcode
2. **Zgradite aplikacijo** (⌘+B)
3. **Zaženite na simulatorju** ali napravi (⌘+R)

## Struktura projekta

```
CPP/
├── Models/
│   └── TrafficRule.swift          # Modeli podatkov
├── Services/
│   ├── TrafficRuleService.swift   # Servis za vprašanja
│   └── AIService.swift           # AI servis
├── Views/
│   ├── MainView.swift            # Glavni pogled
│   ├── LearningView.swift        # Pogled za učenje
│   ├── QuizView.swift            # Pogled za testiranje
│   ├── AIHelpView.swift          # AI pomoč
│   └── ProgressView.swift        # Napredek
└── CPPApp.swift                  # Glavna aplikacija
```

## Razvoj

Aplikacija je razvita z uporabo najnovejših iOS tehnologij in sledi Apple-ovim smernicam za dizajn. Koda je modularna in enostavna za razširitev z novimi vprašanji in funkcionalnostmi.

## Licenca

Ta projekt je razvit za izobraževalne namene in je namenjen pomoči pri učenju cestno prometnih predpisov v Sloveniji.

## Kontakt

Za vprašanja ali predloge glede aplikacije se obrnite na razvijalca.

---

**Opomba**: Aplikacija je namenjena izobraževalnim namenom in ne nadomešča uradnih virov informacij o cestno prometnih predpisih.
