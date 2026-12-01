# LAB3_PAM — MediCare (Flutter + Cubit)

Aplicație medicală Flutter care încarcă asincron datele dintr-un fișier JSON local
(`assets/data/medical_data.json`) și gestionează starea cu **flutter_bloc (Cubit)**.

## Funcționalități

| Cerință | Implementare |
|---|---|
| Încărcare asincronă JSON | `LocalJsonDataSource` — `rootBundle.loadString` + `compute(jsonDecode)` într-un isolate separat, cu o întârziere simulată |
| Stări Loading / Success / Empty / Error | `HomeStatus` în `HomeState`; widget-uri `LoadingView`, `EmptyView`, `ErrorView` (cu „Try again”) |
| Căutare | `HomeCubit.searchChanged` cu debounce de 300 ms (nume, specialitate, adresă) |
| Filtrare | atingerea unui „Health Service” (Tooth / Eye / Lungs / Ear) filtrează medicii după `serviceId` |
| Sortare | nume A-Z, nume Z-A, cel mai apropiat (distanța e extrasă din text, ex. „500M”) |
| Favorite | `FavoritesCubit` — inimioară pe card și în pagina de detalii, tab separat „Favorites” cu Undo |
| Navigare la detalii | rute denumite (`AppRouter`), pagina `AppointmentDetailsScreen` cu `AppointmentDetailsCubit` propriu |
| Programare | selectare oră și dată, buton „Book an Appointment” cu stare de încărcare și dialog de confirmare |

## Structura proiectului

```
lib/
├── main.dart                     # punctul de intrare, creează repository-ul
├── app.dart                      # MaterialApp + RepositoryProvider + MultiBlocProvider
├── core/
│   ├── app_router.dart           # rute denumite
│   └── theme/                    # culori și temă
├── data/
│   ├── datasources/              # citirea fișierului JSON
│   ├── models/                   # modele imutabile (Equatable) cu fromJson
│   └── repositories/             # MedicalRepository (abstract) + implementarea JSON
├── logic/                        # Cubit + State
│   ├── home/                     # încărcare, căutare, filtrare, sortare
│   ├── favorites/                # lista de favorite
│   └── appointment/              # detalii + programare
└── presentation/
    ├── screens/                  # MainShell, Home, Favorites, AppointmentDetails
    └── widgets/                  # componente reutilizabile (DoctorCard, SlotSelector, ...)
```

## Rulare

```bash
flutter pub get
flutter run        # pe un emulator / dispozitiv Android
flutter test       # teste pentru modele, cubit-uri și UI
```

> Imaginile și iconițele SVG sunt încărcate din internet; dacă nu există conexiune,
> se afișează inițiale sau o iconiță implicită.
