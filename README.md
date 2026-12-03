# Nabd — a blood donor classroom project

Sara uses the Flutter Android app. Ahmed uses a hospital dashboard in his browser. Follow one request from Ahmed posting it to Sara seeing the completed donation in her history. The project follows the donor and hospital example in the first eight pages of the proposal. [Nabd proposal](https://drive.google.com/file/d/1RlTmSNlLu3mD64-34WHoJJrhM5WlSNuz/view) · [SE442 course slides](https://classroom.google.com/u/1/c/ODg5MzI5NTI2NDI4/m/ODkyODc3MDgyMjA3/details)

## 1. Run it on your Mac

Open the **Nabd** folder in VS Code. Choose **Terminal → New Terminal**. Each terminal below starts in the folder containing `pubspec.yaml` and `start-server.sh`.

**Terminal 1 — start the hospital.** If the dashboard already opens, skip this command. Leave the terminal running while using the app.

```sh
./start-server.sh
```

On the first run, the script installs the PHP packages, creates a local SQLite database and adds the sample accounts and requests. Later runs keep your data. [Open the hospital dashboard](http://127.0.0.1:8765/)

**Terminal 2 — start the phone app.** Use the **+** in the terminal panel to open another terminal.

```sh
flutter pub get                 # Download the app’s Dart packages
flutter devices                 # Find the Android emulator’s device ID
flutter run -d emulator-5554    # Build and open Nabd on this Mac’s Pixel 7
```

If the Pixel is off, run `flutter emulators --launch Pixel_7_API_34`, wait for its home screen, then run `flutter devices` again. Use the ID it prints if yours differs. During `flutter run`, press `r` to see a Dart edit or `q` to stop. [Flutter command reference](https://docs.flutter.dev/reference/flutter-cli)

## 2. Try one complete request

1. **Phone.** Tap **Try Sara’s demo** if asked to sign in. Sara is an O− donor in the Campus area with a 10 km radius. Keep **Requests** open.
2. **Browser.** Sign in as `staff@example.test` with the classroom password `Nabd-demo-26`. At Central Hospital, choose **O-**, **1** unit and **Urgent**. Click **Post request** and note its number on the response board.
3. **Phone.** Tap the refresh icon or wait up to eight seconds. Open the row with that number and tap **Accept request**. The training address appears. You can also decline a request or withdraw an acceptance.
4. **Browser.** When Sara appears on that request, click **Record donation**. The board shows one completed donation and closes this one-unit request.
5. **Phone.** Go back, refresh and open **History**. You’ll see Central Hospital and today’s date. Under **Requests** you’ll see when demo alerts resume. To repeat immediately, use **Profile → Sign out → Create a donor account** with a new fictional email, O−, Campus and an empty last-donation date.

## 3. Read the code in order

In VS Code, press **⌘P**, type a filename and line such as `request_page.dart:109`, then press **Return**.

| Start here | What the line does |
| --- | --- |
| [main.dart, line 14](lib/main.dart#L14) | Starts Flutter and gives the ViewModel its hospital service and navigation service. This is dependency injection. |
| [StaffController.php, line 36](server/app/Http/Controllers/StaffController.php#L36) | Checks the staff form and saves the new request. |
| [Matching.php, line 39](server/app/Services/Matching.php#L39) | Checks the demo contact interval, red-cell group and distance from Sara’s chosen area. |
| [navigation.dart, line 13](lib/navigation.dart#L13) | Opens the detail screen using the request number. Android can restore this route. |
| [request_page.dart, line 109](lib/ui/request_page.dart#L109) | Sends Sara’s **Accept** tap to the ViewModel. |
| [donor_model.dart, line 89](lib/state/donor_model.dart#L89) · [donor_service.dart, line 96](lib/data/donor_service.dart#L96) | The ViewModel asks the service to send the decision. It waits, reloads the dashboard and tells the screen to redraw. |
| [DonationWorkflow.php, line 35](server/app/Services/DonationWorkflow.php#L35) | Records the completion and updates Sara’s last donation together in one database transaction. |

## 4. Connect it to the lessons

- **Weeks 1–2, lifecycle and state.** Edit the radius in Profile and leave it unsaved. Press Android **Home**, run `adb -s emulator-5554 shell am kill edu.se442.nabd` on your Mac, then reopen Nabd from the emulator’s app list. The Profile tab and draft return. The server uses the old radius until you tap **Save profile**. [profile_page.dart, line 36](lib/ui/profile_page.dart#L36)
- **Weeks 3–4, layout and navigation.** A narrow screen uses bottom tabs. At 600 logical pixels the same destinations move to the side. Open a request and use Back to return. [home_page.dart, line 39](lib/ui/home_page.dart#L39)
- **Weeks 5–6, MVVM and testing.** The screen displays the ViewModel’s state. The tests give it a fake hospital service to check what two quick taps do. [donor_model_test.dart, line 37](test/donor_model_test.dart#L37)
- **Weeks 7–8, asynchronous work and review.** The app checks for new requests while it is visible and refreshes on return. Trace the **Accept** path above to explain how a tap reaches the hospital. [main.dart, line 59](lib/main.dart#L59)

Run these from the Nabd folder to check your changes.

```sh
flutter analyze                        # Check the Dart code
flutter test                           # Check validation, double taps and navigation
(cd server && php vendor/bin/phpunit)   # Check matching, permissions and completion
```

This classroom version uses SQLite, sample neighborhood locations and foreground alerts. The proposal’s PostgreSQL deployment, GPS and Firebase background notifications are future work. The 90-day pause is a fictional contact setting for this exercise. Actual donor eligibility is assessed by the blood service. [Red-cell groups used in the example](https://www.blood.ca/en/blood/donating-blood/what-my-blood-type)
