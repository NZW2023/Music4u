# MUSIC4U Manual Test Cases

## Test information

- **Application:** MUSIC4U
- **Base URL:** `http://localhost:8080/music4u/`
- **Test type:** Manual functional and responsive UI testing
- **Status:** Pending unless marked Pass below.

## Test data and setup

Prepare a dedicated test database or disposable records before running cases that create, edit, or delete data.

- One enabled regular user, one enabled admin user, and one disabled user.
- One artist with at least two albums, and one album with at least three songs.
- At least two valid MP3 files, one valid JPG/PNG image, and one unsupported file type.
- A unique email address and unique names for account and CRUD creation tests.
- Use a desktop browser for functional cases and a mobile viewport (for example, 390 × 844) for responsive cases.

Do not use production accounts or production data. Mark each case **Pass**, **Fail**, or **Blocked** after execution and record any defect.

## Authentication and access control

| ID | Priority | Test case and steps | Expected result | Status |
|---|---|---|---|---|
| AUTH-01 | High | Open Sign Up. Submit a new name, unique email, and password. | Account creation succeeds; the new account is created with the regular-user role and can be used to sign in. | Pending |
| AUTH-02 | Medium | Sign Up using an email address that already exists. | Registration is rejected and an email-already-exists message is shown; the existing account is unchanged. | Pending |
| AUTH-03 | High | Sign in with an enabled account and the correct password. | User is signed in and redirected to Home. | Pending |
| AUTH-04 | High | Sign in with a valid email and an incorrect password. | Login is rejected with an error message; protected pages remain inaccessible. | Pending |
| AUTH-05 | High | Sign in using a disabled account. | Login is rejected and the disabled-account message is displayed. | Pending |
| AUTH-06 | High | Sign in, choose Logout, then open `/home` directly. | Session is logged out and the protected page redirects to Login. | Pending |
| AUTH-07 | High | Sign in as a regular user and open `/admin`, `/artist`, `/album`, and `/song`. Repeat while signed out. | A signed-in non-admin is denied admin routes; a signed-out visitor is redirected to Login. | Pending |

## Home, artist, album, and search

| ID | Priority | Test case and steps | Expected result | Status |
|---|---|---|---|---|
| MUSIC-01 | High | Sign in and open Home. Inspect artist, album, and song cards. | Home loads without an error; available records and their images are displayed. | Pending |
| MUSIC-02 | High | Select an artist from the artist section. | Artist profile opens with the artist image, up to 10 latest-added songs, and albums belonging to that artist. | Pending |
| MUSIC-03 | High | Select an album card by clicking its image, title, and other card area. | Clicking anywhere on the card opens that album's song list. | Pending |
| MUSIC-04 | Medium | Search for a known artist, album, and song using mixed letter case; repeat with surrounding spaces and a term with no match. | Matching artist, album, and song results are shown case-insensitively; song results can be played; surrounding spaces are ignored; no matches show a clear empty state without unrelated content. | Pending |
| MUSIC-05 | Medium | Open an artist profile that has no albums or no songs, if available in test data. | Profile remains usable; the empty section does not break the rest of the page. | Pending |

## Playback and navigation

| ID | Priority | Test case and steps | Expected result | Status |
|---|---|---|---|---|
| PLAYER-01 | High | Open an album song list and select a song. | The mini-player appears, shows the selected title, and starts playback. | Pending |
| PLAYER-02 | High | Use the mini-player pause button, then press it again. | Playback pauses, then resumes; the control label/state updates correctly. | Pending |
| PLAYER-03 | High | While a song is playing, press Space outside an input or button. Press Space again. | Space pauses playback and the next press resumes it. | Pending |
| PLAYER-04 | Medium | Focus the search field (or another text input) and press Space. | Space is entered into the field; playback is not toggled. | Pending |
| PLAYER-05 | High | Use Previous and Next with multiple songs in the current playlist, including at the first and last songs. | The adjacent song plays; moving past either end wraps to the other end of the playlist. | Pending |
| PLAYER-06 | High | Start a song, navigate between Home and an artist/album page using in-app links, then use browser Back and Forward. | The current song continues playing during navigation and the page content/history updates correctly. | Pending |
| PLAYER-07 | Medium | While a song is playing, select Stop and close. | Playback stops, the mini-player closes, and the previous song is no longer playing. | Pending |
| PLAYER-08 | High | As two different signed-in users, play distinct songs and reopen Home. | Home shows up to seven randomly ordered songs from that account's 20 most recently played songs; users do not see each other's history. | Pending |
| PLAYER-09 | High | Play a song and click its title in the mini-player. | The song-details/lyrics page opens without stopping playback and uses the guitar background image. | Pending |
| PLAYER-10 | High | Open lyrics for a song with timestamped lyrics. | The current lyric line is highlighted and scrolls into view while playback advances or is seeked. | Pending |
| PLAYER-11 | High | Adjust the mini-player volume slider and use Mute/Unmute; navigate between pages. | App playback volume changes independently of system volume, mute toggles correctly, and the volume preference persists across pages/reloads. | Pending |
| PLAYER-12 | Medium | Drag the mini-player handle on desktop and mobile, then resize or reload. | Player moves within the viewport, stays at its saved position across pages/reloads, and can be reset with Home when the handle is focused. | Pending |

## Admin CRUD

Run these cases as an admin. Use disposable records and clean them up after testing.

| ID | Priority | Test case and steps | Expected result | Status |
|---|---|---|---|---|
| ADMIN-01 | High | Open Admin Dashboard, then Artist, Album, and Song management pages. | Each page loads and lists its records; Create and Edit actions are available where applicable. | Pending |
| ADMIN-02 | High | Create an artist with a unique name and valid JPG/PNG image. | Artist is saved, appears in management, and its image is displayed. | Pending |
| ADMIN-03 | High | Edit the test artist's name without selecting a replacement image. | Name is updated, the existing image is retained, and the updated record appears in the list. | Pending |
| ADMIN-04 | Medium | Try creating or updating an artist/album with an unsupported image file. | The operation is rejected with a validation message; invalid media is not saved. | Pending |
| ADMIN-05 | High | Create an album for a valid artist with a valid image; edit its name/artist without replacing the image. | Album is created with the selected artist; edits persist and the existing image is retained when no replacement is selected. | Pending |
| ADMIN-06 | High | Create a song for a valid album with an MP3 file; edit its name/album without replacing the audio file. | Song is created and appears in the selected album; edits persist and the existing audio is retained. | Pending |
| ADMIN-07 | Medium | Try creating or updating a song with an unsupported audio file. | The operation is rejected with a validation message; invalid media is not saved. | Pending |
| ADMIN-08 | High | Delete a disposable song, then a disposable album and artist. Refresh each management list. | Deleted records no longer appear in active lists; deleting a test artist also removes its associated test album/song from active listings. | Pending |
| ADMIN-09 | High | As a regular user, attempt to open each admin management route; repeat while signed out. | Regular users are denied access; signed-out visitors are redirected to Login. | Pending |

## Responsive layout

| ID | Priority | Test case and steps | Expected result | Status |
|---|---|---|---|---|
| UI-01 | High | At a 390 × 844 viewport, inspect Home, artist profile, album song list, and mini-player. Scroll and use the main controls. | Content fits the viewport without unintended horizontal scrolling; cards, navigation, images, and player controls remain visible and usable. | Pending |
| UI-02 | Medium | At desktop and mobile sizes, inspect Home song-card images and spacing. | Images remain aligned within their cards without excessive side gaps or overlap. | Pending |

## Account profile and password

| ID | Priority | Test case and steps | Expected result | Status |
|---|---|---|---|---|
| PROFILE-01 | High | Sign in as an enabled user and open Profile from the navigation. | The signed-in account's name, email, and role are shown; email and role are read-only. | Pass |
| PROFILE-02 | High | Change the profile name and save without choosing an image. Refresh the page. | The new name is saved and displayed; the existing profile image remains unchanged. | Pending |
| PROFILE-03 | Medium | Choose a valid JPG/PNG image and save the profile. Refresh Home and Profile. | Image preview is shown before saving; the saved image appears on Profile and as the navigation avatar. | Pending |
| PROFILE-04 | Medium | Attempt to upload an unsupported file or an image larger than 5 MB. | Upload is rejected; the profile image and other saved profile data remain unchanged. | Pending |
| PROFILE-05 | High | Change password with the correct current password and matching new passwords of at least 8 characters. Sign out and sign in with the new password. | Password change succeeds; the new password works and the old password no longer works. | Pending |
| PROFILE-06 | High | Try changing password with an incorrect current password. | Password change is rejected and the existing password remains valid. | Pass |
| PROFILE-07 | Medium | Enter different values in the new-password and confirmation fields, then submit. | Password change is rejected with a mismatch message; the password remains unchanged. | Pending |
| PROFILE-08 | High | Open `/profile` while signed out; repeat while signed in as a regular user and as an admin. | Signed-out access redirects to Login; both signed-in roles can access and modify only their own profile. | Pending |

## Lyrics and song details

Run write cases as an admin. Lyrics can be saved as plain text or as synced `MM:SS.mmm|lyrics` lines.

| ID | Priority | Test case and steps | Expected result | Status |
|---|---|---|---|---|
| LYRICS-01 | High | While a song is playing, click its mini-player title, then use Next/Previous. | The lyrics page updates the song title, artist, album and lyrics for the newly playing track without interrupting playback. | Pending |
| LYRICS-02 | High | As an admin, paste multiple timestamped lines and save. Reopen the page. | Lines persist, display in timestamp order, and the editor is prefilled with timestamps. | Pending |
| LYRICS-03 | High | Play/seek through a song with saved timestamped lyrics. | The matching line is highlighted and scrolls into view. | Pending |
| LYRICS-04 | High | Sign in as a regular user and open the song lyrics page. Try submitting a direct lyrics-save request. | Lyrics can be viewed, but the regular user receives HTTP 403 when trying to save them. | Pending |
| LYRICS-05 | Medium | As an admin, submit timestamped lyrics with seconds greater than 59 or mix timestamped rows with untimestamped rows. | Save is rejected with a line-specific validation message; existing lyrics remain unchanged. | Pending |
| LYRICS-06 | Medium | As an admin, save an empty lyrics field, then refresh. | Timed and legacy lyrics are cleared and the editor remains available. | Pending |
| LYRICS-07 | High | As an admin, paste plain lyrics without timestamps and save. Reopen the page and edit the lyrics. | The text saves and displays with its line breaks, the editor is prefilled for edits, and no synced-line highlighting is attempted. | Pending |
| LYRICS-08 | High | As an admin, paste one lyric per line, use Play song and Restart from beginning, then click Mark current time as each line begins. Save after all lines are marked. | The editor inserts `MM:SS.mmm|lyrics` timestamps in line order; after saving, playback highlights the matching line. | Pending |

## Execution notes

- Search matches artist, album, and song names case-insensitively; searching an artist or album also includes its related albums and songs.
- The artist page's song list is based on latest-added songs, not listening-history or play-count data.
- For deletion and upload cases, use disposable records/files because the actions modify database or media state.
