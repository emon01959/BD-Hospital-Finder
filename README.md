# BD Hospital Finder

A Flutter Android app for discovering hospitals and health facilities across Bangladesh.

## MVP scope
- Bangla-first dashboard with English labels where useful
- Search hospitals by name
- Filter by division, district and upazila
- Hospital detail page with address, phone, services and verification status
- Open directions in Google Maps and call the listed phone number
- Save favorites locally
- Clear notice that emergency contact and facility data must be verified
- AdMob integration is prepared but disabled until real ad unit IDs are supplied

## Build
The GitHub Actions workflow builds a debug APK on pushes to `main` and manual dispatches. The APK is uploaded as an artifact.

## Data quality
The sample records are illustrative only. Do not treat them as a complete or verified directory. Before public launch, replace them with verified facility records from authoritative sources and maintain a last-verified date and correction channel.

## Local development
Install Flutter (stable), then:
```bash
flutter pub get
flutter run
```

## AdMob
Set real AdMob App ID / Ad Unit IDs only after creating the app in AdMob and reviewing current Google Play and AdMob policies. Test with Google's test ad units during development.


## Official data source and coverage

Starter facility records in the app were transcribed from the publicly visible DGHS / Ministry of Health Facility Registry:
https://hris.mohfw.gov.bd/public/facility-registry/reports/organization-list

The current bundled list is a partial import of records visible in the public report pages, not the complete national registry. The registry includes many non-hospital facility types; only hospital and relevant health-facility entries were selected. Phone numbers, coordinates, service availability and current operating status are not inferred. Verify these details with the facility before relying on them.

The official Facility Registry API documentation describes access using an assigned X-Auth-Token and client_id. Do not add credentials to the public repository. For a complete automated import, the data owner must provide an authorized export or API credentials through secure GitHub Secrets / a private backend.
