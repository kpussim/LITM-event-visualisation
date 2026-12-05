# LITM — Love Is The Message (Event Visualization App)

A Flutter Web + Firebase application built for **LITM (Love Is The Message)** that enables users to create accounts, select a supported city, discover curated local gatherings, manage real-time RSVPs, and control their account lifecycle.

---

## Prerequisites

- **Flutter SDK** (`3.x` or newer) with Web support enabled
- **Google Chrome** (for local web debugging)

---

## How to Run Locally

1. **Download or Clone the Project:**
   - **Direct ZIP Download:** [Download LITM-event-visualisation.zip](https://github.com/kpussim/LITM-event-visualisation/releases/download/V1.0.0/LITM-event-visualisation.zip)
   - **Or clone via Git:**
   ```bash
   git clone [https://github.com/kpussim/LITM-event-visualisation.git](https://github.com/kpussim/LITM-event-visualisation.git)
   cd LITM-event-visualisation
   ```

3. **Install Flutter dependencies:**
   ```bash
   flutter pub get
   ```

4. **Run the web app in Chrome:**
   ```bash
   flutter run -d chrome
   ```

> **Note:** `lib/firebase_options.dart` is pre-configured and connected to the live `litm-task` Firebase project, so no manual `.env` or API key configuration is needed.

---

## End-to-End Testing Walkthrough

1. **Register & Select a City:**
   - Click **Don't have an account? Register**, enter a **Full Name**, **Email**, and **Password** (minimum 6 characters), and submit.
   - Choose any city from the **Select Your City** dropdown (`New York`, `San Diego`, `Tallinn`, `London`, `San Francisco`, or `Sao Paolo`) and click **Continue to Events**.
2. **Explore Events & Toggle RSVPs:**
   - View the 3 local events for your chosen city.
   - Click any event card to inspect its date, time, street address, organizer, and description.
   - Click **RSVP to Attend**, and the button updates immediately and a **Going** badge appears on the home feed card.
3. **Switch Cities:**
   - Click the city pill in the top-right AppBar to switch to another supported city.
   - Verify that distinct local events and street addresses load and that RSVP states remain isolated per city.
4. **Test Session Persistence & Account Deletion:**
   - Open the top-right profile menu and click **Log Out** to verify immediate redirection to the login screen.
   - Log back in with the same credentials to confirm returning users bypass the initial city prompt and land directly on their saved city.
   - Use **Delete Account** from the profile menu to confirm clean removal of both the Firestore user document and Firebase Authentication user.

---
