# Backups and restore

MotoScan's data lives in Cloud Firestore (shops, items, chats, reviews,
login history, activity logs, reports). Photos live in Cloudinary or Firebase
Storage. This page says how the data is backed up, who does it, and how to
bring it back.

**Responsible:** the project admin (the owner of the Firebase project).

Scheduled backups need the Firebase **Blaze** (pay-as-you-go) plan and the
[Google Cloud CLI](https://cloud.google.com/sdk/docs/install). Replace
`PROJECT_ID` with the Firebase project ID from `.firebaserc`.

## 1. Turn on daily backups (once)

```bash
gcloud auth login
gcloud config set project PROJECT_ID

# A backup every day, each kept for 7 days.
gcloud firestore backups schedules create \
  --database='(default)' \
  --recurrence=daily \
  --retention=7d
```

Check that it is on:

```bash
gcloud firestore backups schedules list --database='(default)'
```

## 2. Check the backups (every month)

```bash
gcloud firestore backups list
```

There should be one backup per day for the last 7 days, each with state
`READY`. Write the date of the check in the table at the bottom.

## 3. Restore after data is lost, damaged or the system fails

A backup is restored into a **new** database, so the damaged one is never
overwritten by mistake.

```bash
# 1. Pick the backup to restore (copy its full name).
gcloud firestore backups list

# 2. Restore it into a new database.
gcloud firestore databases restore \
  --source-backup=projects/PROJECT_ID/locations/LOCATION/backups/BACKUP_ID \
  --destination-database='restored'
```

3. Open the Firebase console, look at the `restored` database and confirm
   the shops, items and chats are there.
4. Copy the data back into the `(default)` database that the app uses:

```bash
gcloud firestore export gs://PROJECT_ID-backups/restore --database='restored'
gcloud firestore import gs://PROJECT_ID-backups/restore --database='(default)'
```

5. Deploy the security rules again, then open the app and check a shop, a
   chat and a seller sign-in:

```bash
firebase deploy --only firestore:rules
```

6. Delete the `restored` database once everything is confirmed.

## One-off backup before a risky change

```bash
gcloud firestore export gs://PROJECT_ID-backups/manual-$(date +%Y-%m-%d)
```

## What is not in these backups

- Seller accounts (email and password) are in Firebase Authentication.
  Export them with `firebase auth:export accounts.json --format=json` and
  keep the file somewhere private; never commit it.
- Item and shop photos. Cloudinary keeps its own copies; Firebase Storage
  files can be copied with `gsutil -m cp -r gs://PROJECT_ID.appspot.com ./photos`.

## Log

| Date | What was done (schedule checked / restore tested) | By |
|------|---------------------------------------------------|----|
|      |                                                   |    |
