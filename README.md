
# Pet App Flutter (Token-only user binding)

This project demonstrates:
- Login screen -> POST `/api/auth/login` (expects `{ "token": "..." }`)
- Pets screen with Create/Read/Update/Delete
- Authorization header automatically includes `Bearer <token>`
- No `ownerEmail` parameter; backend derives user from JWT
- Lottie animation banner on the Pets screen

## Quick Start

1) Start your Spring Boot backend at `http://localhost:8080`.
   Ensure endpoints:
   - POST `/api/auth/login` -> `{ "token": "..." }`
   - GET `/api/pets` -> list current user's pets (from token)
   - POST `/api/pets`
   - PUT `/api/pets/{id}`
   - DELETE `/api/pets/{id}`

2) Unzip and open in Android Studio (or VS Code). If platform folders are missing, run:
   ```bash
   flutter create .
   flutter pub get
   flutter run -d emulator-5554
   ```

3) Android emulator automatically uses `http://10.0.2.2:8080/api` to reach your host's `localhost`;
   other platforms use `http://localhost:8080/api`.

4) If you see cleartext (HTTP) network errors on Android, set in
   `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <application android:usesCleartextTraffic="true" ...>
   ```

## Notes

- Replace `assets/animations/pet.json` with your own Lottie for nicer animation.
