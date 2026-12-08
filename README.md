# GYM TRACKER — Cloud starter

Dark-mode workout journal built with Vite + Supabase Auth + Postgres + RLS. Deployable to Vercel.

## Included
- Email/password registration and login
- Per-user cloud profiles and workout history
- Row Level Security policies restricting records to their owner
- Exercise catalog (barbell, dumbbells, cables, machines, bodyweight, cardio)
- Custom exercises, editable sets, weight, reps and RPE
- Profile, baseline metrics, goals, workout notes
- JSON export of profile and history

## 1. Create Supabase project
1. Create a project at https://supabase.com/ and keep its database password private.
2. Open **SQL Editor → New query**.
3. Paste and run all of `supabase/schema.sql`.
4. In **Project Settings → API**, copy the Project URL and the publishable key (or legacy anon public key). Never use the `service_role` key in the browser.

## 2. Run locally
1. Install Node.js LTS from https://nodejs.org/.
2. Extract this ZIP and open its folder in a terminal.
3. Run `npm install`.
4. Copy `.env.example` to `.env`.
5. Fill in `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY`.
6. Run `npm run dev`, then open the local URL printed in the terminal.

## 3. Configure email auth
In Supabase **Authentication → URL Configuration**, set the local Site URL while developing (the Vite URL, commonly `http://localhost:5173`). Before deployment, add the final Vercel URL to Site URL / Redirect URLs. If email confirmation is enabled, users must confirm their address before their first sign-in.

## 4. Deploy to Vercel
1. Push this folder to a GitHub repository.
2. Import that repository at https://vercel.com/.
3. Framework preset: Vite. Build command: `npm run build`. Output directory: `dist`.
4. Add environment variables `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` in Vercel Project Settings → Environment Variables.
5. Deploy.
6. Add the deployed `https://...vercel.app` URL to Supabase Authentication → URL Configuration, then redeploy if needed.

## Important
- This is a deployable starter, not a deployment already connected to your accounts. You must create the Supabase project and Vercel project and supply their public client settings.
- Supabase publishable/anon keys are intended for browser use when RLS is correctly configured. Never paste a `service_role` secret into `.env` or frontend code.
- Data is stored in your Supabase project. Keep account access private and use a strong unique password.
- The initial release keeps exercise sets and profile metrics in JSONB for easier iteration. For advanced analytics, exercise taxonomy and per-set querying, migrate to normalized tables.


## Android APK через GitHub Actions

Проект содержит Capacitor-конфигурацию и workflow `.github/workflows/android-apk.yml`. APK собирается в GitHub Actions, поэтому Android Studio на телефоне не нужна.

### Подготовка GitHub

1. Создай GitHub-репозиторий и загрузи **содержимое** этой папки в корень репозитория.
2. В репозитории открой **Settings → Secrets and variables → Actions → New repository secret**.
3. Создай два секрета:
   - `VITE_SUPABASE_URL` — URL проекта Supabase, например `https://YOUR_PROJECT_REF.supabase.co`.
   - `VITE_SUPABASE_ANON_KEY` — Supabase Publishable key (`sb_publishable_...`).
4. Открой вкладку **Actions**, выбери **Build Android APK** и нажми **Run workflow**. Workflow также запускается при push в ветку `main`.
5. После успешной сборки открой запуск workflow, прокрути до **Artifacts** и скачай `gym-tracker-debug-apk`.
6. Распакуй скачанный artifact ZIP. Внутри будет `app-debug.apk`, который можно установить на Android.

### Важно

- В репозитории не хранится `.env`; ключи передаются сборке через GitHub Secrets.
- Publishable key предназначен для клиентского приложения. Никогда не добавляй `service_role` или Secret key в приложение.
- Это debug APK для личного тестирования. Для публикации в Google Play потребуется отдельная release-сборка и подпись.
- Данные аккаунтов и тренировок продолжают храниться в Supabase; APK сам по себе не заменяет облачную базу.

## Android email confirmation deep link

This build uses `gymtracker://auth/callback` as the Supabase email confirmation redirect. Add this exact URL to Supabase Dashboard → Authentication → URL Configuration → Redirect URLs. After `npx cap add android`, run:

```bash
python3 scripts/patch-android-manifest.py android/app/src/main/AndroidManifest.xml
```

Then continue with `npx cap sync android` and the Gradle build. The app handles the PKCE callback and exchanges the code for a Supabase session.
