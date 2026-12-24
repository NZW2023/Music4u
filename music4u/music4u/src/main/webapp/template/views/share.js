(() => {
	const dialog = document.getElementById("song-share-dialog");
	const form = document.getElementById("song-share-form");
	const recipientSelect = document.getElementById("song-share-recipient");
	const dialogStatus = document.getElementById("song-share-dialog-status");
	const feedback = document.getElementById("song-share-feedback");
	const submitButton = document.getElementById("song-share-submit");

	function setFeedback(message) {
		if (feedback) {
			feedback.textContent = message;
		}
	}

	async function copyLink(button) {
		const url = new URL(button.dataset.copyUrl, window.location.origin).href;
		try {
			if (navigator.clipboard?.writeText) {
				await navigator.clipboard.writeText(url);
			} else if (!legacyCopy(url)) {
				throw new Error("Clipboard access is unavailable.");
			}
			setFeedback("Song link copied.");
		} catch (error) {
			console.error("Could not copy the song link.", error);
			setFeedback("Could not copy the song link.");
		}
	}

	function legacyCopy(text) {
		const input = document.createElement("textarea");
		input.value = text;
		input.setAttribute("readonly", "");
		input.style.position = "fixed";
		input.style.opacity = "0";
		document.body.appendChild(input);
		input.select();
		const copied = document.execCommand("copy");
		input.remove();
		return copied;
	}

	async function openShareDialog(button) {
		if (!dialog || !recipientSelect || !submitButton) {
			return;
		}

		document.getElementById("song-share-song-id").value = button.dataset.sendSongId;
		recipientSelect.replaceChildren();
		submitButton.disabled = true;
		dialogStatus.textContent = `Loading mutual followers for "${button.dataset.sendSongTitle}"...`;
		setFeedback("");
		dialog.showModal();

		try {
			const recipientsUrl = new URL(dialog.dataset.recipientsUrl, window.location.origin);
			recipientsUrl.searchParams.set("song_id", button.dataset.sendSongId);
			const response = await fetch(recipientsUrl, { headers: { Accept: "application/json" } });
			if (!response.ok) {
				throw new Error(`Could not load share recipients (HTTP ${response.status}).`);
			}

			const recipients = await response.json();
			if (recipients.length === 0) {
				const option = new Option("No mutual followers yet", "");
				option.disabled = true;
				option.selected = true;
				recipientSelect.add(option);
				dialogStatus.textContent = "You can send songs to listeners who mutually follow you.";
				return;
			}

			recipientSelect.add(new Option("Choose a listener", ""));
			for (const recipient of recipients) {
				recipientSelect.add(new Option(recipient.name, String(recipient.id)));
			}
			dialogStatus.textContent = "Choose a listener who mutually follows you.";
			submitButton.disabled = false;
		} catch (error) {
			console.error("Could not load mutual followers.", error);
			dialogStatus.textContent = error.message || "Could not load share recipients.";
		}
	}

	document.addEventListener("click", event => {
		const copyButton = event.target.closest("[data-copy-url]");
		if (copyButton) {
			event.preventDefault();
			event.stopPropagation();
			copyLink(copyButton);
			copyButton.closest("details")?.removeAttribute("open");
			return;
		}

		const sendButton = event.target.closest("[data-send-song-id]");
		if (sendButton) {
			event.preventDefault();
			event.stopPropagation();
			sendButton.closest("details")?.removeAttribute("open");
			openShareDialog(sendButton);
			return;
		}

		if (event.target.closest("[data-close-share-dialog]")) {
			dialog?.close();
			return;
		}

		if (!event.target.closest(".song-actions-menu")) {
			document.querySelectorAll(".song-actions-menu[open]")
				.forEach(menu => menu.removeAttribute("open"));
		}
	});

	form?.addEventListener("submit", async event => {
		event.preventDefault();
		if (!dialog || !recipientSelect.value || !submitButton) {
			return;
		}

		submitButton.disabled = true;
		dialogStatus.textContent = "Sending song...";
		try {
			const response = await fetch(dialog.dataset.messagesUrl, {
				method: "POST",
				headers: {
					"Content-Type": "application/x-www-form-urlencoded;charset=UTF-8",
					"X-CSRF-Token": dialog.dataset.csrfToken
				},
				body: new URLSearchParams(new FormData(form))
			});
			if (!response.ok) {
				throw new Error(`Could not send song (HTTP ${response.status}).`);
			}

			const recipientName = recipientSelect.selectedOptions[0].textContent;
			dialog.close();
			setFeedback(`Song sent to ${recipientName}.`);
		} catch (error) {
			console.error("Could not send the song.", error);
			dialogStatus.textContent = error.message || "Could not send the song.";
			submitButton.disabled = false;
		}
	});
})();
