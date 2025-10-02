# 🎵 MiniMuse - A Flutter Music Experience

Welcome to MiniMuse, a stylish, full-stack, Spotify-like music application built with Flutter. MiniMuse offers two distinct user profiles: **Listeners**, who can discover and stream music, and **Creators**, who can upload and manage their own tracks.

> ### A Note for the Evaluator
>
> To make your evaluation process as seamless as possible, **the backend for this project has already been deployed on Render**. You do not need to run the Node.js server locally.
>
> The GitHub repository for the backend is available [here](https://github.com/Ishteee/minimuse-backend).
>
> After deploying the backend, the API calls in this frontend were updated to point to the Render deployment, so all requests go directly to the live backend.
>
> The provided APK is pre-configured to connect to this live backend automatically. This ensures you can explore the app's full functionality right away.

---

## 🎥 Live Demo & Screenshots

| ![Screenshot 1](https://github.com/user-attachments/assets/195f8b16-844f-46e8-a43d-fea8f14b8d9f) | ![Screenshot 2](https://github.com/user-attachments/assets/d974a67a-51b0-48c6-9006-f9c04fd78c62) | ![Screenshot 3](https://github.com/user-attachments/assets/46d3d48b-2265-4210-ac31-36a763bc7ba3) | ![Screenshot 4](https://github.com/user-attachments/assets/dcc3148d-b3b8-45c7-9e21-5e0cc96f5b37) |
| --- | --- | --- | --- |
| ![Screenshot 5](https://github.com/user-attachments/assets/236c9183-deaf-4bdc-ad44-155bc4b4e66e) | ![Screenshot 6](https://github.com/user-attachments/assets/633b9c6f-dd03-428a-94a9-0ce0ec47748a) | ![Screenshot 7](https://github.com/user-attachments/assets/711a5118-a895-4198-83ec-b5adaedeb639) | ![Screenshot 8](https://github.com/user-attachments/assets/92f96ffc-671a-4956-bdb0-ac0d9a6c58ac) |
| ![Screenshot 9](https://github.com/user-attachments/assets/e6169063-fb56-46fa-89b8-5874d6ac93b0) | ![Screenshot 10](https://github.com/user-attachments/assets/47a4fc05-55c2-44dd-ace1-bc4f224da867) | ![Screenshot 11](https://github.com/user-attachments/assets/ff263bd6-63e0-4cd9-8524-aae172240fd7) | ![Screenshot 12](https://github.com/user-attachments/assets/b6a06a40-911d-4e89-921d-3fb76c762b58) |
| ![Screenshot 13](https://github.com/user-attachments/assets/9d384c05-f8e1-4548-8797-11ae9ccd7dd6) | ![Screenshot 14](https://github.com/user-attachments/assets/9c3c290e-7c47-455f-b439-5e9b8e375dcc) | ![Screenshot 15](https://github.com/user-attachments/assets/1ad4cd79-bf20-48fc-adf8-097efe8a87ea) | ![Screenshot 16](https://github.com/user-attachments/assets/ce647091-5675-4b79-9870-293ba607b7dc) |

---

## ✨ Features Implemented

### Listener Experience
- ✅ **Dynamic & Responsive Home Feed:** A multi-section "Home" view with a "Quick Picks" grid, "Recently Played," and "Featured Creator" carousels that adapt to screen size.
- ✅ **Discovery Mode:** An alternative "Discovery" view presenting a shuffled grid of tracks for pure music exploration.
- ✅ **Advanced Audio Player:** A beautiful, full-screen player with a blurred gradient background, draggable progress bar, and full playback controls (including working Shuffle and Repeat).
- ✅ **Persistent MiniPlayer:** A persistent mini player at the bottom of the screen for uninterrupted control while navigating the app.
- ✅ **Full Playlist Management:** Users can create, delete, and add tracks to custom playlists. The UI features a dedicated detail screen for each playlist with a dynamic cover image.
- ✅ **Seamless Navigation:** A modern overlay system keeps the bottom navigation bar visible when viewing account or playlist details, creating a fluid, single-app experience.
- ✅ **Search & Browse:** A dedicated search screen with a "Browse All" section featuring dynamic, tappable genre cards that lead to genre-specific pages.
- ✅ **Following System:** Users can follow (subscribe to) their favorite creators and view them in a dedicated "Following" screen.

### Creator Experience
- ✅ **Responsive Creator Dashboard:** A stylish home base for creators to view key analytics like total plays and subscriber counts, which adapts cleanly to different screen sizes.
- ✅ **Full Music Management:** A dedicated "My Music" screen with a clean list of all uploaded tracks, with edit and delete actions neatly tucked into a menu.
- ✅ **Comprehensive Upload & Edit:** An intuitive upload screen allowing creators to provide a title, genre, and both audio and thumbnail files (via URL or direct file upload).
- ✅ **Secure Track Deletion:** Creators can securely delete tracks with a confirmation dialog. The backend automatically removes the associated files from Supabase storage.

---

## 🛠️ Packages Used & Why

### Core Packages
- **`provider`**: Chosen for its simplicity and power in managing state reactively across the application, making it easy to keep the UI in sync.
- **`audioplayers`**: A reliable and straightforward package for handling core audio playback (play, pause, seek).
- **`http`**: The standard for making network requests to the backend API.
- **`hive` / `hive_flutter`**: Selected for fast, native, key-value database storage on the device. Perfect for caching user data and creating playlists.

### UI & Styling Packages
- **`google_fonts`**: To ensure a consistent and stylish typography across the app.
- **`flutter_animate`**: Used to create fluid, declarative animations that make the UI feel alive and responsive.
- **`cached_network_image`**: Essential for efficiently loading and caching network images, which is critical for a media-heavy app like this.
- **`palette_generator_master`**: A powerful tool used to extract dominant colors from images, enabling the beautiful, dynamic gradients on the Creator and Playlist detail screens.

---

## 🚀 Run Instructions

### Prerequisites
- Flutter SDK (version 3.x or higher)
- A code editor like VS Code or Android Studio

### Local Setup
1. **Clone the Repository:**
    ```bash
    git clone [https://github.com/Ishteee/minimuse-frontend]
    cd minimuse-frontend
    ```

2. **Set Up Environment Variables:**  
   This project uses Supabase for file storage.
   - In the project root, create a file named `.env`.
   - Add your Supabase URL and Anon Key:
     ```env
     SUPABASE_URL=YOUR_SUPABASE_URL
     SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
     ```

3. **Install Dependencies:**
    ```bash
    flutter pub get
    ```

4. **Run Code Generation (for Hive):**
    ```bash
    flutter pub run build_runner build
    ```

5. **Run the App:**
    ```bash
    flutter run
    ```

---

## 📝 Assumptions & Clarifications

### Assumptions
- The primary focus of this project was on the **frontend UI/UX, animations, and state management**, as requested.
- The backend authentication is simplified (name/password check) for demonstration purposes.
- The user's listening history and playlists are stored locally on the device using Hive and are not synced across devices.

### Gaps
- **Lock Screen Controls:** While initially explored, the native setup for background audio services was found to be complex and brittle. The decision was made to focus on perfecting the in-app experience rather than risk an unstable feature. The current implementation uses the `audioplayers` package, which does not support background execution.
