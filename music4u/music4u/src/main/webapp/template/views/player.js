(() => {
	const player = document.getElementById("mini-player");
	const audio = document.getElementById("mini-player-audio");
	const title = document.getElementById("mini-player-title");
	const previousButton = document.getElementById("mini-player-previous");
	const toggleButton = document.getElementById("mini-player-toggle");
	const nextButton = document.getElementById("mini-player-next");
	const closeButton = document.getElementById("mini-player-close");
	const dragButton = document.getElementById("mini-player-drag");
	const muteButton = document.getElementById("mini-player-mute");
	const volumeSlider = document.getElementById("mini-player-volume");
	const rewindButton = document.getElementById("mini-player-rewind");
	const forwardButton = document.getElementById("mini-player-forward");
	const seekSlider = document.getElementById("mini-player-seek");
	const elapsedOutput = document.getElementById("mini-player-current");
	const durationOutput = document.getElementById("mini-player-duration");
	const trackLink = document.getElementById("mini-player-track-link");
	const playHistoryUrl = player?.dataset.playHistoryUrl;
	const lyricsUrl = player?.dataset.lyricsUrl;

	if (!player || !audio || !title || !previousButton || !toggleButton
		|| !nextButton || !closeButton || !dragButton || !muteButton || !volumeSlider) {
		return;
	}

	const volumeStorageKey = "music4u-player-volume";
	const mutedStorageKey = "music4u-player-muted";
	const positionStorageKey = "music4u-player-position";
	const playbackStorageKey = "music4u-player-playback";
	let songs = [];
	let currentSongIndex = -1;
	let activeSongId = null;
	let resumePlaybackOnReload = false;
	let lastSavedPlaybackSecond = -1;
	let lyricsNavigationRequest = 0;
	let lastNonZeroVolume = 1;
	let hasCustomPosition = false;
	let dragState = null;
	let lyricsTimingCleanup = null;

	function updateVolumeControls() {
		volumeSlider.value = String(audio.volume);
		const isMuted = audio.muted || audio.volume === 0;
		player.classList.toggle("is-muted", isMuted);
		muteButton.setAttribute("aria-label", isMuted ? "Unmute" : "Mute");
		muteButton.setAttribute("title", isMuted ? "Unmute" : "Mute");
	}

	function saveVolumeSettings() {
		try {
			localStorage.setItem(volumeStorageKey, String(audio.volume));
			localStorage.setItem(mutedStorageKey, String(audio.muted));
		} catch (error) {
			console.warn("Could not save player volume settings.", error);
		}
	}

	function restoreVolumeSettings() {
		try {
			const savedVolume = Number(localStorage.getItem(volumeStorageKey));
			if (Number.isFinite(savedVolume) && savedVolume >= 0 && savedVolume <= 1) {
				audio.volume = savedVolume;
			}
			lastNonZeroVolume = audio.volume > 0 ? audio.volume : 1;
			audio.muted = localStorage.getItem(mutedStorageKey) === "true";
		} catch (error) {
			console.warn("Could not restore player volume settings.", error);
		}
		updateVolumeControls();
	}

	function setPlayerPosition(left, top, save = false) {
		const margin = 10;
		const maxLeft = Math.max(margin, window.innerWidth - player.offsetWidth - margin);
		const maxTop = Math.max(margin, window.innerHeight - player.offsetHeight - margin);
		player.style.left = `${Math.min(Math.max(margin, left), maxLeft)}px`;
		player.style.top = `${Math.min(Math.max(margin, top), maxTop)}px`;
		player.style.right = "auto";
		player.style.bottom = "auto";
		hasCustomPosition = true;

		if (save) {
			try {
				localStorage.setItem(positionStorageKey, JSON.stringify({
					left: Number.parseFloat(player.style.left),
					top: Number.parseFloat(player.style.top)
				}));
			} catch (error) {
				console.warn("Could not save mini-player position.", error);
			}
		}
	}

	function restorePlayerPosition() {
		try {
			const savedPosition = JSON.parse(localStorage.getItem(positionStorageKey));
			if (Number.isFinite(savedPosition?.left) && Number.isFinite(savedPosition?.top)) {
				setPlayerPosition(savedPosition.left, savedPosition.top);
			}
		} catch (error) {
			console.warn("Could not restore mini-player position.", error);
		}
	}

	function resetPlayerPosition() {
		player.style.left = "";
		player.style.top = "";
		player.style.right = "";
		player.style.bottom = "";
		hasCustomPosition = false;
		try {
			localStorage.removeItem(positionStorageKey);
		} catch (error) {
			console.warn("Could not reset mini-player position.", error);
		}
	}

	function clearSavedPlayback() {
		try {
			sessionStorage.removeItem(playbackStorageKey);
		} catch (error) {
			console.warn("Could not clear saved player state.", error);
		}
	}

	function savePlaybackState() {
		if (!audio.src || !title.textContent) {
			return;
		}

		try {
			sessionStorage.setItem(playbackStorageKey, JSON.stringify({
				songId: activeSongId,
				title: title.textContent,
				src: audio.src,
				currentTime: Number.isFinite(audio.currentTime) ? audio.currentTime : 0,
				shouldResume: resumePlaybackOnReload
			}));
		} catch (error) {
			console.warn("Could not save current player state.", error);
		}
	}

	function restorePlaybackState() {
		let savedState;
		try {
			const serializedState = sessionStorage.getItem(playbackStorageKey);
			if (!serializedState) {
				return;
			}
			savedState = JSON.parse(serializedState);
		} catch (error) {
			console.warn("Could not read saved player state.", error);
			clearSavedPlayback();
			return;
		}

		if (typeof savedState?.src !== "string"
			|| typeof savedState.title !== "string"
			|| !Number.isFinite(savedState.currentTime)
			|| savedState.currentTime < 0) {
			clearSavedPlayback();
			return;
		}

		let songUrl;
		try {
			songUrl = new URL(savedState.src, window.location.href);
		} catch (error) {
			console.warn("Saved player URL is invalid.", error);
			clearSavedPlayback();
			return;
		}
		if (songUrl.origin !== window.location.origin) {
			clearSavedPlayback();
			return;
		}

		activeSongId = typeof savedState.songId === "string" ? savedState.songId : null;
		title.textContent = savedState.title;
		if (trackLink && lyricsUrl && activeSongId) {
			trackLink.href = `${lyricsUrl}${encodeURIComponent(activeSongId)}`;
		}
		player.hidden = false;

		const currentMode = new URL(window.location.href).searchParams.get("mode");
		const isAlbumRefresh = currentMode === "ALBUM" || currentMode === "SONGLIST";
		resumePlaybackOnReload = savedState.shouldResume === true && !isAlbumRefresh;
		let restored = false;
		const restorePosition = () => {
			if (restored) {
				return;
			}
			restored = true;
			const duration = Number.isFinite(audio.duration) ? audio.duration : savedState.currentTime;
			audio.currentTime = Math.max(0, Math.min(savedState.currentTime, duration));
			updateProgressControls();
			if (resumePlaybackOnReload) {
				audio.play().catch((error) => {
					resumePlaybackOnReload = false;
					updateControls();
					savePlaybackState();
					console.warn("Could not resume playback after refresh.", error);
				});
			} else {
				savePlaybackState();
			}
		};

		audio.addEventListener("loadedmetadata", restorePosition, { once: true });
		audio.src = songUrl.href;
		if (audio.readyState >= 1) {
			restorePosition();
		}
	}

	function updateControls() {
		player.classList.toggle("is-playing", !audio.paused);
		toggleButton.setAttribute("aria-label", audio.paused ? "Play" : "Pause");
	}

	function formatPlayerTime(seconds) {
		if (!Number.isFinite(seconds) || seconds < 0) {
			return "0:00";
		}
		const totalSeconds = Math.floor(seconds);
		const minutes = Math.floor(totalSeconds / 60);
		const remainingSeconds = totalSeconds % 60;
		return `${minutes}:${String(remainingSeconds).padStart(2, "0")}`;
	}

	function updateProgressControls() {
		if (!seekSlider || !elapsedOutput || !durationOutput) {
			return;
		}
		const duration = Number.isFinite(audio.duration) ? audio.duration : 0;
		const current = Number.isFinite(audio.currentTime) ? audio.currentTime : 0;
		seekSlider.max = String(duration > 0 ? duration : 0);
		seekSlider.value = String(Math.min(current, duration || current));
		elapsedOutput.textContent = formatPlayerTime(current);
		durationOutput.textContent = formatPlayerTime(duration);
	}

	function seekBy(seconds) {
		if (!audio.src) {
			return;
		}
		const duration = Number.isFinite(audio.duration) ? audio.duration : Number.POSITIVE_INFINITY;
		audio.currentTime = Math.max(0, Math.min(duration, audio.currentTime + seconds));
		updateProgressControls();
		updateLyricsHighlight();
	}

	function readPlaylist(root = document) {
		const list = root.querySelector("#song-list");
		if (list) {
			songs = Array.from(list.querySelectorAll("li[data-song-src]"))
				.map((item) => ({
					id: item.dataset.songId,
					title: item.dataset.songTitle,
					src: item.dataset.songSrc,
					albumId: item.dataset.songAlbumId
				}));
			currentSongIndex = songs.findIndex((song) =>
				new URL(song.src, window.location.href).href === audio.src);
		}

		previousButton.disabled = songs.length === 0;
		nextButton.disabled = songs.length === 0;
	}

	function playSong(index) {
		const song = songs[index];
		if (!song) {
			return;
		}

		currentSongIndex = index;
		activeSongId = song.id || null;
		title.textContent = song.title;
		if (trackLink && lyricsUrl && song.id) {
			trackLink.href = `${lyricsUrl}${encodeURIComponent(song.id)}`;
		}
		refreshLyricsPage(song);

		if (audio.src !== new URL(song.src, window.location.href).href) {
			audio.src = song.src;
		}

		player.hidden = false;
		resumePlaybackOnReload = true;
		savePlaybackState();
		if (hasCustomPosition) {
			const bounds = player.getBoundingClientRect();
			setPlayerPosition(bounds.left, bounds.top, true);
		}
		audio.play().catch((error) => {
			resumePlaybackOnReload = false;
			updateControls();
			savePlaybackState();
			console.error("Could not play the selected song.", error);
		});
	}

	function playLyricsSong(song, restart = false) {
		if (!song?.id || !song?.src) {
			console.error("Could not start lyrics timing: song details are unavailable.");
			return;
		}

		let index = songs.findIndex((item) => item.id === song.id);
		if (index === -1) {
			songs = [...songs, song];
			index = songs.length - 1;
			previousButton.disabled = false;
			nextButton.disabled = false;
		}

		if (restart && audio.src === new URL(songs[index].src, window.location.href).href) {
			audio.currentTime = 0;
		}
		playSong(index);
	}

	function initializeLyricsTimingEditor() {
		if (lyricsTimingCleanup) {
			lyricsTimingCleanup();
			lyricsTimingCleanup = null;
		}

		const controls = document.getElementById("lyrics-timing-controls");
		if (!controls) {
			return;
		}

		const textarea = document.getElementById("lyrics-input");
		const playButton = document.getElementById("lyrics-timing-play");
		const restartButton = document.getElementById("lyrics-timing-restart");
		const markButton = document.getElementById("lyrics-mark-time");
		const saveButton = document.getElementById("lyrics-save-button");
		const position = document.getElementById("lyrics-timing-position");
		const status = document.getElementById("lyrics-timing-status");
		if (!textarea || !playButton || !restartButton || !markButton
			|| !saveButton || !position || !status) {
			return;
		}

		const song = {
			id: controls.dataset.songId,
			title: controls.dataset.songTitle,
			src: controls.dataset.songSrc,
			albumId: controls.dataset.songAlbumId
		};
		const songUrl = new URL(song.src, window.location.href).href;

		function formatTimestamp(seconds) {
			const totalMilliseconds = Math.max(0, Math.floor(seconds * 1000));
			const minutes = Math.floor(totalMilliseconds / 60_000);
			const remainingSeconds = Math.floor(totalMilliseconds / 1000) % 60;
			const milliseconds = totalMilliseconds % 1000;
			return `${String(minutes).padStart(2, "0")}:${String(remainingSeconds).padStart(2, "0")}.${String(milliseconds).padStart(3, "0")}`;
		}

		function isTimestampedLine(line) {
			const separator = line.indexOf("|");
			if (separator < 0 || !line.slice(separator + 1).trim()) {
				return false;
			}
			const timestamp = line.slice(0, separator).trim();
			const match = timestamp.match(/^\d+:(\d{2})(?:\.\d{1,3})?$/);
			return Boolean(match && Number(match[1]) <= 59);
		}

		function getLineState() {
			const nonBlankLines = textarea.value.split(/\r?\n/).filter((line) => line.trim());
			const timestamped = nonBlankLines.filter(isTimestampedLine).length;
			return {
				total: nonBlankLines.length,
				timestamped,
				untimestamped: nonBlankLines.length - timestamped
			};
		}

		function updateControls() {
			const usingTargetSong = audio.src === songUrl;
			const isPlaying = usingTargetSong && !audio.paused;
			playButton.textContent = isPlaying ? "Pause song" : "Play song";
			markButton.disabled = !isPlaying;
			position.textContent = formatTimestamp(usingTargetSong ? audio.currentTime : 0);

			const lines = getLineState();
			saveButton.disabled = lines.timestamped > 0 && lines.untimestamped > 0;
			if (lines.total === 0) {
				status.textContent = "Paste one lyric line per row, then play the song.";
			} else if (lines.untimestamped === 0) {
				status.textContent = `All ${lines.total} lyric lines have timestamps. Save to sync them.`;
			} else if (lines.timestamped > 0) {
				status.textContent = `Marked ${lines.timestamped} of ${lines.total} lines. Mark every line before saving synced lyrics.`;
			} else {
				status.textContent = "Play the song and click Mark current time when each lyric line begins.";
			}
		}

		playButton.addEventListener("click", () => {
			if (audio.src === songUrl && !audio.paused) {
				audio.pause();
				return;
			}
			document.dispatchEvent(new CustomEvent("music4u:play-lyrics-song", { detail: song }));
		});

		restartButton.addEventListener("click", () => {
			document.dispatchEvent(new CustomEvent("music4u:play-lyrics-song", {
				detail: { ...song, restart: true }
			}));
		});

		markButton.addEventListener("click", () => {
			const lines = textarea.value.split(/\r?\n/);
			const lineIndex = lines.findIndex((line) => line.trim() && !isTimestampedLine(line));
			if (lineIndex < 0) {
				updateControls();
				return;
			}
			lines[lineIndex] = `${formatTimestamp(audio.currentTime)}|${lines[lineIndex].trim()}`;
			textarea.value = lines.join("\n");
			textarea.dispatchEvent(new Event("input", { bubbles: true }));
			updateControls();
		});

		const timingEvents = ["play", "pause", "timeupdate", "seeked"];
		textarea.addEventListener("input", updateControls);
		timingEvents.forEach((eventName) => audio.addEventListener(eventName, updateControls));
		lyricsTimingCleanup = () => {
			textarea.removeEventListener("input", updateControls);
			timingEvents.forEach((eventName) => audio.removeEventListener(eventName, updateControls));
		};
		updateControls();
	}

	document.addEventListener("music4u:play-lyrics-song", (event) => {
		playLyricsSong(event.detail, event.detail?.restart === true);
	});

	function refreshLyricsPage(song) {
		if (!song?.id || !lyricsUrl || !window.location.pathname.endsWith("/lyrics")) {
			return;
		}

		const url = new URL(`${lyricsUrl}${encodeURIComponent(song.id)}`, window.location.href);
		if (new URL(window.location.href).searchParams.get("song_id") === song.id) {
			return;
		}

		const requestId = ++lyricsNavigationRequest;
		fetch(url.href, { headers: { "X-Requested-With": "XMLHttpRequest" } })
			.then((response) => {
				if (!response.ok) {
					throw new Error(`Lyrics page request failed: ${response.status}`);
				}
				return response.text();
			})
			.then((html) => {
				if (requestId !== lyricsNavigationRequest
					|| songs[currentSongIndex]?.id !== song.id) {
					return;
				}
				renderPage(html, url.href, false);
				window.history.replaceState({}, "", url.href);
			})
			.catch((error) => {
				if (requestId === lyricsNavigationRequest) {
					console.error("Could not update song details for the current track.", error);
				}
			});
	}

	function recordRecentlyPlayed() {
		const song = songs[currentSongIndex];
		if (!song?.id || !playHistoryUrl) {
			console.error("Could not record playback history: song or endpoint is unavailable.");
			return;
		}

		fetch(playHistoryUrl, {
			method: "POST",
			headers: { "Content-Type": "application/x-www-form-urlencoded;charset=UTF-8" },
			body: new URLSearchParams({ song_id: song.id })
		}).then((response) => {
			if (!response.ok) {
				throw new Error(`Playback history request failed: ${response.status}`);
			}
		}).catch((error) => {
			console.error("Could not save recently played song.", error);
		});
	}

	function playAdjacentSong(direction) {
		if (!songs.length) {
			return;
		}

		if (currentSongIndex === -1) {
			currentSongIndex = direction > 0 ? 0 : songs.length - 1;
		} else {
			currentSongIndex = (currentSongIndex + direction + songs.length) % songs.length;
		}
		playSong(currentSongIndex);
	}

	function togglePlayback() {
		if (!audio.src) {
			return;
		}

		if (audio.paused) {
			audio.play().catch((error) => {
				updateControls();
				console.error("Could not resume the selected song.", error);
			});
		} else {
			audio.pause();
		}
	}

	function updateLyricsHighlight() {
		// Step 4: Select the latest lyric timestamp reached by the current playback position.
		const container = document.getElementById("synced-lyrics");
		const lines = Array.from(container?.querySelectorAll(".lyrics-line[data-time-ms]") || []);
		if (!lines.length) {
			return;
		}

		const currentTimeMs = audio.currentTime * 1000;
		let activeIndex = -1;
		lines.forEach((line, index) => {
			if (Number(line.dataset.timeMs) <= currentTimeMs) {
				activeIndex = index;
			}
		});
		lines.forEach((line, index) => line.classList.toggle("is-active", index === activeIndex));
		if (activeIndex < 0) {
			activeIndex = 0;
			lines.forEach((line) => line.classList.remove("is-active"));
			lines[0].classList.add("is-active");
			container.scrollTop = 0;
			lines.forEach((line) => line.removeAttribute("data-active"));
			lines[0].dataset.active = "true";
		}
		if (lines[activeIndex].dataset.active !== "true") {
			lines.forEach((line) => line.removeAttribute("data-active"));
			lines[activeIndex].dataset.active = "true";
			requestAnimationFrame(() => {
				const containerRect = container.getBoundingClientRect();
				const lineRect = lines[activeIndex].getBoundingClientRect();
				const targetTop = container.scrollTop
					+ lineRect.top - containerRect.top
					- (container.clientHeight - lineRect.height) / 2;
				container.scrollTo({
					top: Math.max(0, targetTop),
					behavior: "smooth"
				});
			});
		}
	}

	function initializeLyricsLineSeek() {
		const container = document.getElementById("synced-lyrics");
		if (!container) {
			return;
		}

		container.querySelectorAll(".lyrics-line[data-time-ms]").forEach((line) => {
			line.tabIndex = 0;
			line.setAttribute("role", "button");
			line.addEventListener("click", () => seekToLyricsLine(line));
			line.addEventListener("keydown", (event) => {
				if (event.key === "Enter" || event.key === " ") {
					event.preventDefault();
					seekToLyricsLine(line);
				}
			});
		});
	}

	function seekToLyricsLine(line) {
		const timestampMs = Number(line.dataset.timeMs);
		if (!Number.isFinite(timestampMs) || timestampMs < 0) {
			return;
		}

		const controls = document.getElementById("lyrics-timing-controls")
			|| document.getElementById("lyrics-song-context");
		const seekAndPlay = () => {
			try {
				audio.currentTime = timestampMs / 1000;
			} catch (error) {
				console.error("Could not seek to the selected lyric timestamp.", error);
				return;
			}
			updateLyricsHighlight();
			audio.play().catch((error) => {
				console.error("Could not start playback at the selected lyric.", error);
			});
		};

		if (controls?.dataset.songSrc) {
			const songUrl = new URL(controls.dataset.songSrc, window.location.href).href;
			if (audio.src !== songUrl) {
				title.textContent = controls.dataset.songTitle || title.textContent;
				if (trackLink && lyricsUrl) {
					trackLink.href = `${lyricsUrl}${encodeURIComponent(controls.dataset.songId || "")}`;
				}
				player.hidden = false;
				audio.src = songUrl;
				audio.addEventListener("loadedmetadata", seekAndPlay, { once: true });
				return;
			}
		}

		seekAndPlay();
	}

	function renderPage(html, url, addHistoryEntry) {
		const nextDocument = new DOMParser().parseFromString(html, "text/html");
		const preservedPlayer = document.getElementById("mini-player");
		const nextPlayer = nextDocument.getElementById("mini-player");

		if (!nextDocument.body || !nextPlayer || !preservedPlayer) {
			window.location.assign(url);
			return;
		}

		nextPlayer.remove();
		nextDocument.querySelectorAll("script").forEach((script) => script.remove());

		for (const node of Array.from(document.body.childNodes)) {
			if (node !== preservedPlayer) {
				node.remove();
			}
		}
		for (const node of Array.from(nextDocument.body.childNodes)) {
			document.body.insertBefore(document.adoptNode(node), preservedPlayer);
		}

		const nextStyles = nextDocument.getElementById("page-styles");
		const currentStyles = document.getElementById("page-styles");
		if (nextStyles && currentStyles) {
			currentStyles.textContent = nextStyles.textContent;
		}

		document.title = nextDocument.title;
		readPlaylist();
		updateControls();
		updateLyricsHighlight();
		initializeLyricsTimingEditor();
		initializeLyricsLineSeek();

		if (addHistoryEntry) {
			window.history.pushState({}, "", url);
		}
	}

	function navigate(url, addHistoryEntry = true) {
		fetch(url, { headers: { "X-Requested-With": "XMLHttpRequest" } })
			.then((response) => {
				if (!response.ok) {
					throw new Error(`Page request failed: ${response.status}`);
				}
				return response.text();
			})
			.then((html) => renderPage(html, url, addHistoryEntry))
			.catch((error) => {
				console.error("Could not navigate without stopping playback.", error);
				window.location.assign(url);
			});
	}

	document.addEventListener("click", (event) => {
		if (!(event.target instanceof Element)) {
			return;
		}

		const homeSong = event.target.closest(".song-entry[data-home-song-id]");
		if (homeSong) {
			const index = songs.findIndex((song) => song.id === homeSong.dataset.homeSongId);
			if (index === -1) {
				console.error("Could not find the selected homepage song in the playlist.", {
					songId: homeSong.dataset.homeSongId
				});
				return;
			}
			playSong(index);
			return;
		}

		const songItem = event.target.closest("#song-list li[data-song-src]");
		if (songItem) {
			const index = songs.findIndex((item) => item.src === songItem.dataset.songSrc);
			if (index !== -1) {
				playSong(index);
			}
			return;
		}

		const link = event.target.closest("a[href]");
		if (!link || event.defaultPrevented || event.button !== 0
			|| event.ctrlKey || event.metaKey || event.shiftKey || event.altKey
			|| link.target || link.hasAttribute("download")
			|| link.getAttribute("href").startsWith("#")) {
			return;
		}

		const url = new URL(link.href, window.location.href);
		if (url.origin === window.location.origin && /\/(home|profile|lyrics)$/.test(url.pathname)) {
			event.preventDefault();
			navigate(url.href);
		}
	});

	document.addEventListener("change", (event) => {
		const input = event.target;
		if (!(input instanceof HTMLInputElement) || input.id !== "profile-image") {
			return;
		}

		const file = input.files[0];
		const preview = document.getElementById("profile-preview");
		if (!file || !(preview instanceof HTMLImageElement)) {
			return;
		}

		preview.src = URL.createObjectURL(file);
		preview.hidden = false;
		const placeholder = document.getElementById("profile-placeholder");
		if (placeholder) {
			placeholder.hidden = true;
		}
	});

	document.addEventListener("submit", (event) => {
		const form = event.target;
		if (!(form instanceof HTMLFormElement)) {
			return;
		}

		const url = new URL(form.action, window.location.href);
		if (url.origin !== window.location.origin) {
			return;
		}

		if (/\/lyrics$/.test(url.pathname) && form.method.toUpperCase() === "POST") {
			event.preventDefault();
			fetch(url.href, {
				method: "POST",
				body: new URLSearchParams(new FormData(form)),
				headers: { "X-Requested-With": "XMLHttpRequest" }
			}).then((response) => {
				if (!response.ok) {
					throw new Error(`Lyrics save failed: ${response.status}`);
				}
				return response.text().then((html) => renderPage(html, response.url, true));
			}).catch((error) => {
				console.error("Could not save lyrics without stopping playback.", error);
				const status = document.getElementById("lyrics-save-status");
				if (status) {
					status.textContent = "Could not save lyrics. Please try again.";
				}
			});
			return;
		}

		if (!/\/home$/.test(url.pathname)) {
			return;
		}

		event.preventDefault();
		for (const [key, value] of new FormData(form)) {
			url.searchParams.set(key, value.toString());
		}
		navigate(url.href);
	});

	previousButton.addEventListener("click", () => playAdjacentSong(-1));

	toggleButton.addEventListener("click", () => {
		togglePlayback();
	});

	nextButton.addEventListener("click", () => playAdjacentSong(1));

	document.addEventListener("keydown", (event) => {
		if (event.code !== "Space" || event.repeat || event.ctrlKey || event.altKey
			|| event.metaKey || event.target instanceof Element
				&& event.target.closest("input, textarea, select, button, [contenteditable='true']")) {
			return;
		}

		event.preventDefault();
		togglePlayback();
	});

	closeButton.addEventListener("click", () => {
		resumePlaybackOnReload = false;
		audio.pause();
		audio.removeAttribute("src");
		audio.load();
		player.hidden = true;
		title.textContent = "";
		activeSongId = null;
		clearSavedPlayback();
	});

	dragButton.addEventListener("pointerdown", (event) => {
		if (event.pointerType === "mouse" && event.button !== 0) {
			return;
		}
		const bounds = player.getBoundingClientRect();
		dragState = {
			pointerId: event.pointerId,
			startX: event.clientX,
			startY: event.clientY,
			startLeft: bounds.left,
			startTop: bounds.top,
			moved: false
		};
		dragButton.setPointerCapture(event.pointerId);
		event.preventDefault();
	});

	dragButton.addEventListener("pointermove", (event) => {
		if (!dragState || dragState.pointerId !== event.pointerId) {
			return;
		}
		const deltaX = event.clientX - dragState.startX;
		const deltaY = event.clientY - dragState.startY;
		if (!dragState.moved && Math.hypot(deltaX, deltaY) < 4) {
			return;
		}
		dragState.moved = true;
		setPlayerPosition(dragState.startLeft + deltaX, dragState.startTop + deltaY);
	});

	function finishPlayerDrag(event) {
		if (!dragState || dragState.pointerId !== event.pointerId) {
			return;
		}
		if (dragState.moved) {
			setPlayerPosition(
				Number.parseFloat(player.style.left),
				Number.parseFloat(player.style.top),
				true
			);
		}
		dragState = null;
	}

	dragButton.addEventListener("pointerup", finishPlayerDrag);
	dragButton.addEventListener("pointercancel", finishPlayerDrag);
	dragButton.addEventListener("keydown", (event) => {
		if (event.key === "Home") {
			event.preventDefault();
			resetPlayerPosition();
			return;
		}
		const offsets = {
			ArrowUp: [0, -10],
			ArrowDown: [0, 10],
			ArrowLeft: [-10, 0],
			ArrowRight: [10, 0]
		};
		const offset = offsets[event.key];
		if (!offset) {
			return;
		}
		event.preventDefault();
		const bounds = player.getBoundingClientRect();
		const multiplier = event.shiftKey ? 3 : 1;
		setPlayerPosition(
			bounds.left + offset[0] * multiplier,
			bounds.top + offset[1] * multiplier,
			true
		);
	});
	window.addEventListener("resize", () => {
		if (hasCustomPosition) {
			const bounds = player.getBoundingClientRect();
			setPlayerPosition(bounds.left, bounds.top, true);
		}
	});

	muteButton.addEventListener("click", () => {
		if (audio.muted || audio.volume === 0) {
			audio.volume = lastNonZeroVolume;
			audio.muted = false;
		} else {
			lastNonZeroVolume = audio.volume;
			audio.muted = true;
		}
		updateVolumeControls();
		saveVolumeSettings();
	});

	volumeSlider.addEventListener("input", () => {
		const volume = Number(volumeSlider.value);
		audio.volume = volume;
		audio.muted = volume === 0;
		if (volume > 0) {
			lastNonZeroVolume = volume;
		}
		updateVolumeControls();
		saveVolumeSettings();
	});

	rewindButton?.addEventListener("click", () => seekBy(-10));
	forwardButton?.addEventListener("click", () => seekBy(10));
	seekSlider?.addEventListener("input", () => {
		if (!audio.src) {
			return;
		}
		audio.currentTime = Number(seekSlider.value);
		updateProgressControls();
		updateLyricsHighlight();
	});

	audio.addEventListener("play", () => {
		resumePlaybackOnReload = true;
		updateControls();
		savePlaybackState();
	});
	audio.addEventListener("play", recordRecentlyPlayed);
	audio.addEventListener("timeupdate", () => {
		updateProgressControls();
		const currentSecond = Math.floor(audio.currentTime);
		if (currentSecond !== lastSavedPlaybackSecond) {
			lastSavedPlaybackSecond = currentSecond;
			savePlaybackState();
		}
	});
	audio.addEventListener("loadedmetadata", updateProgressControls);
	audio.addEventListener("durationchange", updateProgressControls);
	audio.addEventListener("timeupdate", updateLyricsHighlight);
	audio.addEventListener("seeked", updateLyricsHighlight);
	audio.addEventListener("loadedmetadata", updateLyricsHighlight);
	audio.addEventListener("loadeddata", updateLyricsHighlight);
	audio.addEventListener("pause", () => {
		if (document.visibilityState !== "hidden") {
			resumePlaybackOnReload = false;
			savePlaybackState();
		}
		updateControls();
	});
	audio.addEventListener("ended", () => {
		resumePlaybackOnReload = false;
		savePlaybackState();
		playAdjacentSong(1);
	});
	window.addEventListener("popstate", () => navigate(window.location.href, false));
	window.addEventListener("pagehide", savePlaybackState);

	restoreVolumeSettings();
	restorePlayerPosition();
	restorePlaybackState();
	readPlaylist();
	const currentLyricsControls = document.getElementById("lyrics-timing-controls")
		|| document.getElementById("lyrics-song-context");
	if (!audio.src && currentLyricsControls?.dataset.songSrc) {
		const currentSongUrl = new URL(currentLyricsControls.dataset.songSrc, window.location.href).href;
		activeSongId = currentLyricsControls.dataset.songId || null;
		title.textContent = currentLyricsControls.dataset.songTitle || title.textContent;
		if (trackLink && lyricsUrl && currentLyricsControls.dataset.songId) {
			trackLink.href = `${lyricsUrl}${encodeURIComponent(currentLyricsControls.dataset.songId)}`;
		}
		audio.src = currentSongUrl;
		player.hidden = false;
	}
	updateControls();
	updateProgressControls();
	initializeLyricsTimingEditor();
	initializeLyricsLineSeek();
	requestAnimationFrame(updateLyricsHighlight);
	window.setTimeout(updateLyricsHighlight, 300);
})();
