# Implementation Plan - Embedded Map in Home Menu

This plan integrates a visual Google Map directly into the main menu of the application, providing a persistent "where I am" view that complements the location and weather information.

## User Review Required

> [!IMPORTANT]
> **Google Maps API Key**: You must add your Google Maps API Key to `android/app/src/main/AndroidManifest.xml` for the map to render.
>
> ```xml
> <meta-data android:name="com.google.android.geo.API_KEY"
>                android:value="YOUR_API_KEY_HERE"/>
> ```
> Without this, the map will appear as a blank or gray box.

## Proposed Changes

### Feature: Pharmacies

#### [MODIFY] [pharmacies_list_screen.dart](file:///Users/benja/Desktop/Proyects/computacion_movil/Trabajo_Final/lib/features/pharmacies/presentation/pages/pharmacies_list_screen.dart)
- Import `google_maps_flutter`.
- Add a new section in the `HomeScreen` column to display an embedded `GoogleMap`.
- Wrap the map in a `Card` and `ClipRRect` to maintain the app's visual style (rounded corners and elevation).
- Ensure the map automatically centers and updates its marker based on the `LocationBloc` state.

## Verification Plan

### Manual Verification
- Launch the app and confirm a new card with a map appears between the "Mi Ubicación" and "Clima Local" sections.
- Verify that the map correctly shows a marker at the current location (Santiago, Chile in mock mode).
- Ensure the map follows the app's theme (card elevation and spacing).
