# RA2_1_Ac1 – Formularis i navegació en Flutter

## Requisits implementats
| Requisit | On |
|---|---|
| Navegació bàsica (2 pantalles) | `FormScreen` → `DetailScreen` amb `Navigator.push` |
| Retorn de dades | `Navigator.pop(context, 'CONFIRMAT: …')`, rebut amb `await` i mostrat en una `Card` |
| Formulari Nom + Correu | `Form` + 2 `TextFormField` amb validació (correu amb regex) |
| Checkbox | `CheckboxListTile` "Accepto els termes i condicions" (obligatori) |
| DropdownButton | `DropdownButtonFormField` amb ciutats (Lleida, Barcelona, Girona, Tarragona) |

## Execució
```bash
flutter create .   # genera android/, ios/, web/... si no hi són
flutter pub get
flutter run
```

## Proves
```bash
flutter test
```
- `Validació del formulari buit`: comprova els missatges d'error.
- `Navegació i retorn de dades`: omple el formulari, navega, confirma i verifica el valor retornat.

Evidències: captures a `assets/` (pantalla 1, pantalla 2, valor retornat, sortida de `flutter test`).
