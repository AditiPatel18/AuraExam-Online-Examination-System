// Online Examination System MCQ Exam Engine
document.addEventListener("DOMContentLoaded", () => {
    // Exam Data Bindings passed from HTML attributes or global variables
    const examConfigElement = document.getElementById("exam-config");
    if (!examConfigElement) return;

    const attemptId = parseInt(examConfigElement.dataset.attemptId);
    const totalQuestions = parseInt(examConfigElement.dataset.totalQuestions);
    const contextPath = examConfigElement.dataset.contextPath;
    let remainingSeconds = parseInt(examConfigElement.dataset.remainingSeconds);

    let currentIndex = 0;
    const answeredMap = new Map(); // questionId -> optionId
    const reviewedSet = new Set(); // questionId

    // Parse pre-saved answers passed from server
    const savedAnswersData = JSON.parse(examConfigElement.dataset.savedAnswers || "{}");
    Object.keys(savedAnswersData).forEach(qIdStr => {
        const qId = parseInt(qIdStr);
        const optId = savedAnswersData[qIdStr];
        if (optId) {
            answeredMap.set(qId, optId);
        }
    });

    // 1. Timer Setup
    const timerDisplay = document.getElementById("timer-display");
    console.log("[AuraExam Log] Timer started. Remaining seconds: " + remainingSeconds);
    const countdownInterval = setInterval(() => {
        if (remainingSeconds <= 0) {
            clearInterval(countdownInterval);
            autoSubmitExam("timeout");
            return;
        }

        remainingSeconds--;
        updateTimerUI(remainingSeconds);
    }, 1000);

    function updateTimerUI(seconds) {
        if (!timerDisplay) return;

        const hrs = Math.floor(seconds / 3600);
        const mins = Math.floor((seconds % 3600) / 60);
        const secs = seconds % 60;

        const formattedTime = 
            (hrs > 0 ? String(hrs).padStart(2, '0') + ":" : "") +
            String(mins).padStart(2, '0') + ":" +
            String(secs).padStart(2, '0');

        timerDisplay.textContent = formattedTime;

        // Warning state when less than 2 minutes (120 seconds) remain
        const timerContainer = timerDisplay.closest(".timer-container");
        if (seconds <= 120 && timerContainer) {
            timerContainer.classList.add("warning");
        }
    }

    // 2. Navigation Setup
    const questionContainers = document.querySelectorAll(".question-container");
    const prevBtn = document.getElementById("prev-btn");
    const nextBtn = document.getElementById("next-btn");
    const markReviewBtn = document.getElementById("mark-review-btn");
    const clearAnswerBtn = document.getElementById("clear-btn");
    const paletteButtons = document.querySelectorAll(".palette-btn");

    function showQuestion(index) {
        if (index < 0 || index >= totalQuestions) return;

        // Hide current
        questionContainers[currentIndex].style.display = "none";
        paletteButtons[currentIndex].classList.remove("active-q");

        // Set and show new
        currentIndex = index;
        const activeContainer = questionContainers[currentIndex];
        activeContainer.style.display = "block";
        paletteButtons[currentIndex].classList.add("active-q");

        // Mark as Visited in UI if it wasn't answered or reviewed
        const qId = parseInt(activeContainer.dataset.questionId);
        markPaletteVisited(currentIndex, qId);

        // Update button states
        prevBtn.disabled = (currentIndex === 0);
        if (currentIndex === totalQuestions - 1) {
            nextBtn.innerHTML = 'Review & Submit <i class="bi bi-check-all ms-2"></i>';
        } else {
            nextBtn.innerHTML = 'Next Question <i class="bi bi-chevron-right ms-2"></i>';
        }

        // Update review checkbox state
        const isReviewed = reviewedSet.has(qId);
        markReviewBtn.classList.toggle("active", isReviewed);
        if (isReviewed) {
            markReviewBtn.innerHTML = '<i class="bi bi-bookmark-fill me-2"></i>Marked for Review';
        } else {
            markReviewBtn.innerHTML = '<i class="bi bi-bookmark me-2"></i>Mark for Review';
        }

        updateProgressBar();
    }

    function markPaletteVisited(index, qId) {
        const btn = paletteButtons[index];
        if (!answeredMap.has(qId) && !reviewedSet.has(qId)) {
            btn.className = "palette-btn visited active-q";
        }
    }

    // Next button
    nextBtn.addEventListener("click", () => {
        if (currentIndex < totalQuestions - 1) {
            showQuestion(currentIndex + 1);
        } else {
            // If on last question, scroll to panel or prompt submit confirmation modal
            const confirmModal = new bootstrap.Modal(document.getElementById('confirmSubmitModal'));
            confirmModal.show();
        }
    });

    // Previous button
    prevBtn.addEventListener("click", () => {
        if (currentIndex > 0) {
            showQuestion(currentIndex - 1);
        }
    });

    // Click jump using palette
    paletteButtons.forEach((btn, idx) => {
        btn.addEventListener("click", () => {
            showQuestion(idx);
        });
    });

    // 3. Option Selection & Ajax Saving
    const optionCards = document.querySelectorAll(".option-card");
    optionCards.forEach(card => {
        card.addEventListener("click", function() {
            const container = this.closest(".question-container");
            const qId = parseInt(container.dataset.questionId);
            const radio = this.querySelector('input[type="radio"]');
            const optionId = parseInt(radio.value);

            // Toggle active UI state inside this question's cards
            container.querySelectorAll(".option-card").forEach(c => c.classList.remove("selected"));
            this.classList.add("selected");
            radio.checked = true;

            // Save in memory
            answeredMap.set(qId, optionId);

            // Update palette state to answered (green) unless reviewed is active
            const btn = paletteButtons[currentIndex];
            if (!reviewedSet.has(qId)) {
                btn.className = "palette-btn answered active-q";
            }

            // Save to DB via background Ajax Fetch
            saveAnswerToDB(qId, optionId);
            updateProgressBar();
        });
    });

    // Select cloud sync UI elements
    const syncStatus = document.getElementById("sync-status");
    const syncIcon = syncStatus ? syncStatus.querySelector(".sync-icon") : null;
    const syncText = syncStatus ? syncStatus.querySelector(".sync-text") : null;

    function saveAnswerToDB(questionId, selectedOptionId) {
        // Update UI to Syncing state
        if (syncStatus) {
            syncStatus.className = "d-flex align-items-center gap-2 px-3 py-2 bg-warning-light border border-warning rounded-pill small text-warning";
            if (syncIcon) {
                syncIcon.className = "bi bi-cloud-arrow-up-fill text-warning fs-5 spinner-border spinner-border-sm border-0";
                syncIcon.style.animation = "spin 1s linear infinite";
            }
            if (syncText) syncText.textContent = "Syncing...";
        }

        const url = `${contextPath}/user/exam/save-answer`;
        const params = new URLSearchParams();
        params.append("attemptId", attemptId);
        params.append("questionId", questionId);
        params.append("selectedOptionId", selectedOptionId === null ? "" : selectedOptionId);

        fetch(url, {
            method: "POST",
            headers: {
                "Content-Type": "application/x-www-form-urlencoded"
            },
            body: params
        })
        .then(response => response.json())
        .then(data => {
            if (data.success) {
                // Update UI to Saved state
                setTimeout(() => {
                    if (syncStatus) {
                        syncStatus.className = "d-flex align-items-center gap-2 px-3 py-2 bg-primary-light border border-color rounded-pill small text-secondary";
                        if (syncIcon) {
                            syncIcon.className = "bi bi-cloud-check-fill text-success fs-5";
                            syncIcon.style.animation = "";
                        }
                        if (syncText) syncText.textContent = "Saved";
                    }
                }, 500);
            } else {
                console.error("Failed to save answer dynamically:", data.message);
                markSyncOffline();
            }
        })
        .catch(err => {
            console.error("AJAX network error saving answer:", err);
            markSyncOffline();
        });
    }

    function markSyncOffline() {
        if (syncStatus) {
            syncStatus.className = "d-flex align-items-center gap-2 px-3 py-2 bg-danger-light border border-danger rounded-pill small text-danger";
            if (syncIcon) {
                syncIcon.className = "bi bi-cloud-slash-fill text-danger fs-5";
                syncIcon.style.animation = "";
            }
            if (syncText) syncText.textContent = "Offline (Retrying)";
        }
    }

    // 4. Clear Answer response
    clearAnswerBtn.addEventListener("click", () => {
        const container = questionContainers[currentIndex];
        const qId = parseInt(container.dataset.questionId);

        // Deselect radio button options in UI
        container.querySelectorAll(".option-card").forEach(c => c.classList.remove("selected"));
        const checkedRadio = container.querySelector('input[type="radio"]:checked');
        if (checkedRadio) checkedRadio.checked = false;

        // Remove from memory Map
        answeredMap.delete(qId);

        // Update palette back to Visited
        const btn = paletteButtons[currentIndex];
        if (reviewedSet.has(qId)) {
            btn.className = "palette-btn review active-q";
        } else {
            btn.className = "palette-btn visited active-q";
        }

        // Call Ajax to nullify DB value
        saveAnswerToDB(qId, null);
        updateProgressBar();
    });

    // 5. Mark for Review
    markReviewBtn.addEventListener("click", () => {
        const container = questionContainers[currentIndex];
        const qId = parseInt(container.dataset.questionId);
        const btn = paletteButtons[currentIndex];

        if (reviewedSet.has(qId)) {
            // Unmark review
            reviewedSet.delete(qId);
            markReviewBtn.classList.remove("active");
            markReviewBtn.innerHTML = '<i class="bi bi-bookmark me-2"></i>Mark for Review';
            
            // Revert palette state
            if (answeredMap.has(qId)) {
                btn.className = "palette-btn answered active-q";
            } else {
                btn.className = "palette-btn visited active-q";
            }
        } else {
            // Mark review
            reviewedSet.add(qId);
            markReviewBtn.classList.add("active");
            markReviewBtn.innerHTML = '<i class="bi bi-bookmark-fill me-2"></i>Marked for Review';
            
            // Set palette state to purple (review)
            btn.className = "palette-btn review active-q";
        }
        updateProgressBar();
    });

    // 6. Progress Bar Calculations
    const examProgressBar = document.getElementById("exam-progress-bar");
    const progressText = document.getElementById("progress-text");

    function updateProgressBar() {
        if (!examProgressBar) return;
        const answeredCount = answeredMap.size;
        const percentage = Math.round((answeredCount / totalQuestions) * 100);
        
        examProgressBar.style.width = `${percentage}%`;
        examProgressBar.setAttribute("aria-valuenow", percentage);
        if (progressText) {
            progressText.textContent = `${answeredCount} of ${totalQuestions} Questions Answered (${percentage}%)`;
        }
    }

    // 7. Auto Submission
    function autoSubmitExam(source) {
        // Disable secure alerts to prevent beforeunload prompts
        examSubmitted = true;
        clearInterval(countdownInterval);
        
        // Show indicator overlay to avoid confusion
        const overlay = document.createElement("div");
        overlay.style.position = "fixed";
        overlay.style.top = "0";
        overlay.style.left = "0";
        overlay.style.width = "100%";
        overlay.style.height = "100%";
        overlay.style.backgroundColor = "rgba(0,0,0,0.85)";
        overlay.style.color = "#ffffff";
        overlay.style.display = "flex";
        overlay.style.flexDirection = "column";
        overlay.style.alignItems = "center";
        overlay.style.justifyContent = "center";
        overlay.style.zIndex = "9999";
        overlay.style.fontFamily = "var(--font-display)";

        let heading = "Time is up!";
        let description = "Evaluating and saving your answers, please wait...";
        if (source === "security_violation") {
            heading = "Exam Terminated!";
            description = "Multiple security violations detected. Submitting test automatically...";
            overlay.style.color = "#dc3545";
        }

        overlay.innerHTML = `
            <div class="spinner-border text-primary mb-4" role="status" style="width: 3rem; height: 3rem;"></div>
            <h2 class="mb-2">${heading}</h2>
            <p>${description}</p>
        `;
        document.body.appendChild(overlay);

        // Submit form
        setTimeout(() => {
            const form = document.getElementById("exam-form");
            const sourceInput = document.createElement("input");
            sourceInput.type = "hidden";
            sourceInput.name = "source";
            sourceInput.value = source;
            form.appendChild(sourceInput);
            form.submit();
        }, 1500);
    }

    // Bind manual form submission buttons
    const confirmSubmitBtn = document.getElementById("confirm-submit-btn");
    if (confirmSubmitBtn) {
        confirmSubmitBtn.addEventListener("click", () => {
            autoSubmitExam("manual");
        });
    }

    // 8. SECURITY & ANTI-CHEAT SYSTEM
    let examSubmitted = false;
    let warningCount = 0;
    const maxWarnings = 3;
    const securityModalEl = document.getElementById("securityModal");
    let securityModal = null;
    if (securityModalEl) {
        securityModal = new bootstrap.Modal(securityModalEl, {
            backdrop: 'static',
            keyboard: false
        });
    }

    // Pre-create CSS keyframe for sync icon rotation dynamically
    const styleSheet = document.createElement("style");
    styleSheet.type = "text/css";
    styleSheet.innerText = "@keyframes spin { 0% { transform: rotate(0deg); } 100% { transform: rotate(360deg); } }";
    document.head.appendChild(styleSheet);

    // Prevent Back Button Cheating
    history.pushState(null, null, location.href);
    window.addEventListener('popstate', () => {
        history.pushState(null, null, location.href);
        triggerSecurityViolation("Back navigation attempt blocked. Use exam room buttons to navigate.");
    });

    // Prevent Refresh/Tab Close accidental loss
    window.addEventListener('beforeunload', (e) => {
        if (!examSubmitted) {
            e.preventDefault();
            e.returnValue = 'Assessment is in progress. Are you sure you want to leave? Your progress will be saved but time will continue.';
        }
    });

    // Detect Tab Switch/Minimize window
    document.addEventListener("visibilitychange", () => {
        if (document.visibilityState === "hidden" && !examSubmitted) {
            triggerSecurityViolation("Window focus lost (tab switched or application minimized).");
        }
    });

    // Trigger Security Warning UI
    function triggerSecurityViolation(reason) {
        if (examSubmitted) return;
        
        warningCount++;
        
        const warningDisplay = document.getElementById("warning-count-display");
        if (warningDisplay) warningDisplay.textContent = warningCount;

        const warningMsg = document.getElementById("security-warning-msg");
        if (warningMsg) {
            warningMsg.innerHTML = `<span class="text-danger fw-bold">Reason:</span> ${reason}<br><br>Please maintain window focus and fullscreen state at all times.`;
        }

        if (warningCount >= maxWarnings) {
            if (securityModal) securityModal.hide();
            autoSubmitExam("security_violation");
        } else {
            if (securityModal) {
                securityModal.show();
            } else {
                alert(`Security Violation Warn: ${reason}\nWarnings: ${warningCount}/${maxWarnings}`);
            }
        }
    }

    // Resume button on Security Warning Modal
    const resumeTestBtn = document.getElementById("resume-test-btn");
    if (resumeTestBtn) {
        resumeTestBtn.addEventListener("click", () => {
            if (securityModal) securityModal.hide();
            // Try requesting fullscreen again
            requestFullscreenMode();
        });
    }

    // 9. FULLSCREEN MANAGER
    const fullscreenBtn = document.getElementById("fullscreen-btn");
    
    function requestFullscreenMode() {
        const docEl = document.documentElement;
        try {
            if (docEl.requestFullscreen) {
                docEl.requestFullscreen();
            } else if (docEl.mozRequestFullScreen) { // Firefox
                docEl.mozRequestFullScreen();
            } else if (docEl.webkitRequestFullscreen) { // Chrome, Safari, Opera
                docEl.webkitRequestFullscreen();
            } else if (docEl.msRequestFullscreen) { // IE/Edge
                docEl.msRequestFullscreen();
            }
        } catch (e) {
            console.warn("Fullscreen request rejected or not supported by client browser.");
        }
    }

    function toggleFullscreen() {
        if (!document.fullscreenElement) {
            requestFullscreenMode();
        } else {
            if (document.exitFullscreen) {
                document.exitFullscreen();
            }
        }
    }

    if (fullscreenBtn) {
        fullscreenBtn.addEventListener("click", () => {
            toggleFullscreen();
        });
    }

    // Update Fullscreen Button Icon
    document.addEventListener("fullscreenchange", () => {
        const icon = fullscreenBtn ? fullscreenBtn.querySelector("i") : null;
        if (document.fullscreenElement) {
            if (icon) {
                icon.className = "bi bi-fullscreen-exit";
                fullscreenBtn.title = "Exit Fullscreen";
            }
        } else {
            if (icon) {
                icon.className = "bi bi-fullscreen";
                fullscreenBtn.title = "Enter Fullscreen";
            }
            // Violations triggered if user actively exits fullscreen during exam
            if (!examSubmitted && warningCount < maxWarnings) {
                triggerSecurityViolation("Exited fullscreen mode.");
            }
        }
    });

    // Auto prompt fullscreen on first click in body
    document.body.addEventListener("click", function startFullscreenPrompt() {
        if (!document.fullscreenElement && !examSubmitted) {
            requestFullscreenMode();
        }
        document.body.removeEventListener("click", startFullscreenPrompt);
    }, { once: true });

    // Initialize first question UI
    updateTimerUI(remainingSeconds);
    showQuestion(0);
});
