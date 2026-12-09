# BEACON Teacher

Installed React Native for Windows application for teachers. It provides Supabase Auth sign-in, class/student lists, lesson and quiz publication management, synchronized results, student progress, basic reports, and offline status/error visibility.

The app stores its working cache and outbox in `beacon_teacher.db` using `react-native-turbo-sqlite`. Pending changes are retried without discarding unsynchronized work. Windows uses the document directory; Android uses its app-private files directory.

## Configure

The public Supabase project URL and publishable key are configured in
`src/config.ts`. A publishable key is a client identifier; Row Level Security
protects the data. Never add the service-role key to this application.

### Teacher account registration

The header offers **Sign In / Register**. New teachers enter their name, email,
and a password. The app creates a Supabase email/password account when online.
Apply `../supabase/migrations/202612080005_teacher_self_registration.sql` to the
connected Supabase project before using registration; it creates a teacher
profile for new email accounts while keeping anonymous learner accounts as
students. The existing class-scoped policies still limit each teacher's data
to their assigned classes. This project is configured for open teacher
registration: any person who creates an email account can become a teacher.

If Supabase email confirmation is enabled, the teacher confirms their email
and signs in. After the first verified sign-in, the local SQLite cache remains
available without a network connection. Synchronization resumes automatically
when the device is online and the Supabase session remains valid. Passwords are
sent to Supabase Auth and are not stored in the local teacher database.

## Run

```powershell
npm install
npm run windows
```

This installs a standalone Release build with its JavaScript bundle included.
It opens without a Metro server, including when the computer is offline.

For development with Fast Refresh, start Metro first:

```powershell
npm start
```

In another terminal, install and run the Debug build:

```powershell
npm run windows:dev
```

The Debug build requires Metro to stay running. `windows:standalone` is an
explicit alias for the default `windows` command.

Use `npm run android` only when extending/validating the optional Android target. Full workspace and Supabase instructions are in `../docs/SETUP.md`.

## Check

```powershell
npm run typecheck
npm test -- --runInBand
npm run lint
npm run windows -- --no-launch --no-packager
```

The first local rows are explicitly labeled sample data so the offline dashboard can be reviewed before the first authorized sync.
