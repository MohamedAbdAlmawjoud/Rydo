# Rydo

A ride-hailing demo built with Flutter: a **user app** where you pick a
destination on an OpenStreetMap map and request a ride, and a **driver app**
where drivers see requests live, accept them, and complete the trip.


## Features

### User app
- OpenStreetMap map with the user's location and a marker
- Place names for the start and the destination (Nominatim reverse geocoding)
- Choose a destination by **tapping the map** or **searching by name**
- **Shortest route** drawn on the map, with distance and estimated time
- Request a ride, then follow it live: searching, driver on the way,
  arrived, trip in progress, completed
- Cancel while searching or before the driver arrives
- Live driver marker moving on the map

### Driver app
- Go online / offline
- Ride requests appear instantly (Firestore realtime stream)
- Accept or decline; accepting uses a **transaction**, so two drivers can
  never take the same ride
- Route to the pickup, then to the destination
- "I've Arrived", "Start Trip", "Complete Trip" update the user's screen live
- Earnings summary after each trip

## How the shortest route works

OSRM's default route is the *fastest* one. The app requests the main route
plus alternatives (`alternatives=true`) and picks the one with the smallest
distance. Note that the public OSRM server returns the main route and at most
one alternative.

## Architecture

One Flutter project with **two entry points** and shared code:

```
lib/
  main_user.dart        # runs the user app
  main_driver.dart      # runs the driver app
  core/                 # shared by both apps
    constants/ theme/ models/ utils/
    services/           # location, geocoding, routing, rides (Firestore)
    widgets/            # map, place card, route info card, car marker
  user/                 # user app: map/ and ride/ (cubit + view + widgets)
  driver/               # driver app: home/ and ride/ (cubit + view + widgets)
```

- **State management:** Bloc / Cubit (`flutter_bloc`) with `equatable`
- **Dependency injection:** services are provided with `RepositoryProvider`
  and read by the cubits
- **Realtime:** the two apps communicate only through one Firestore document

### Ride lifecycle

```
requested -> accepted -> arrived -> inProgress -> completed
    \            \
     +------------+--> cancelled   (by the user)
```

### Firestore model: `rides/{id}`

| Field | Type |
|---|---|
| userId, driverId | string (driverId is null until accepted) |
| pickup, dropoff, driverLocation | geopoint |
| pickupName, dropoffName | string |
| distanceM, price | number |
| status | requested, accepted, arrived, inProgress, completed, cancelled |
| createdAt | timestamp |

## Tech stack

| Purpose | Package / service |
|---|---|
| Map | `flutter_map` + OpenStreetMap tiles |
| Location | `geolocator` |
| Place names and search | Nominatim (OpenStreetMap) |
| Routing | OSRM public API |
| Backend | Firebase Firestore |
| State management | `flutter_bloc`, `equatable` |

## Run it

Requirements: Flutter (stable), Xcode or Android Studio.

```bash
flutter pub get
```

Run the two apps on **two devices or simulators** (both apps share one
package ID, so one device can only hold one of them at a time):

```bash
flutter devices
flutter run -t lib/main_user.dart   -d <device-1>
flutter run -t lib/main_driver.dart -d <device-2>
```

Tips for simulators: set a different location on each one (iOS Simulator:
Features > Location > Custom Location), a few hundred meters apart in the
same city, so the roads connect.

**Try it:** driver taps *Go Online*, user picks a destination and taps
*Request Ride*, driver taps *Accept* and then *I've Arrived*, *Start Trip*,
*Complete Trip*.

### Firebase

The Firebase configuration for the demo project is included, so the app runs
as is. To use your own project: create a Firebase project, enable Firestore,
and run `flutterfire configure`.

## Known limitations

- **No authentication:** the user (`user_1`) and the driver (`driver_1`) are
  hard-coded.
- **Driving is simulated:** the driver app steps through the OSRM route
  points and writes a new position every second. A real app would stream GPS
  with `Geolocator.getPositionStream()`; the rest would stay the same.
- **Fake data:** the fare is distance x a fixed rate, and the driver's name,
  rating and car are demo values.
- **Free public services:** Nominatim and the OSRM demo server are rate
  limited and meant for light use.
- **Open Firestore rules** for the demo period. A real app needs
  authentication and per-user rules.
- A ride requested while offline is queued by Firestore and may be created
  later when the connection returns.

## What I would add with more time

- Authentication and per-user security rules
- Real GPS tracking and driver matching by distance
- Push notifications for ride updates
- Payments, ratings, and ride history
- Unit tests for the cubits (`bloc_test`)
- Android product flavors so both apps can be installed on the same phone
