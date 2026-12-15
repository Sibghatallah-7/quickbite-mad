# QuickBite (combined app)

One Flutter app for both customers and admins. The old `user_app` and `admin_app`
are merged here; the originals are left untouched next to this folder.

## How role detection works
- Everyone signs in on the same Login screen.
- `AuthService.login()` looks the account up and returns an `AppUser` with a `role`
  (`UserRole.customer` or `UserRole.admin`).
- The login screen opens the **Admin Dashboard** for admins and the **Customer Home**
  for everyone else. Logout from either panel returns to the same Login screen.
- New sign-ups are always customers.

## Demo accounts
| Role | Email | Password |
|------|-------|----------|
| Admin | admin@quickbite.com | admin123 |
| Admin | manager@quickbite.com | manager123 |
| Customer | any other email | any password |

Accounts are a mock table in `lib/services/auth_service.dart` (`_accounts`). When you
add a real backend (e.g. Firebase), store `role: "admin" | "customer"` on the user's
profile and read it there instead.

## Structure
- `lib/screens`, `lib/services`, `lib/models`, `lib/widgets` – customer app
- `lib/admin/...` – admin panel (dashboard, manage food, manage orders)

## Run
```
flutter pub get
flutter run
```
