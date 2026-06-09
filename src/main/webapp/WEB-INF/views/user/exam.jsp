<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.google.gson.Gson" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en" data-theme="dark">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${requestScope.exam.title} | Assessment Room</title>
    
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.0/font/bootstrap-icons.css" rel="stylesheet">
    <!-- Google Fonts Poppins/Inter -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <!-- Custom Style CSS -->
    <link href="${pageContext.request.contextPath}/assets/css/style.css" rel="stylesheet">
</head>
<body class="bg-primary" style="user-select: none;">

    <!-- Passing Workspace Parameters to exam.js -->
    <div id="exam-config" 
         data-attempt-id="${requestScope.attempt.id}" 
         data-total-questions="${requestScope.questions.size()}" 
         data-context-path="${pageContext.request.contextPath}" 
         data-remaining-seconds="${requestScope.remainingSeconds}" 
         data-saved-answers='<%= new Gson().toJson(request.getAttribute("savedAnswers")) %>'>
    </div>

    <!-- Pinned Top Focused Header -->
    <header class="navbar navbar-custom py-3 px-4 glass-panel border-0 border-bottom border-color sticky-top" style="border-radius: 0;">
        <div class="container-fluid d-flex justify-content-between align-items-center">
            <div class="d-flex align-items-center">
                <i class="bi bi-rocket-takeoff-fill text-primary fs-3 me-3"></i>
                <div>
                    <h5 class="fw-bold mb-0 text-primary" style="font-family: var(--font-display);">${requestScope.exam.title}</h5>
                    <small class="text-secondary small" style="font-weight: 500;">Candidate: ${sessionScope.user.name}</small>
                </div>
            </div>
            
            <div class="d-flex align-items-center gap-3">
                <!-- AJAX Sync Badge Indicator -->
                <div id="sync-status" class="d-flex align-items-center gap-2 px-3 py-2 bg-primary-light border border-color rounded-pill small text-secondary">
                    <i class="bi bi-cloud-check-fill text-success fs-5 sync-icon"></i>
                    <span class="sync-text fw-semibold" style="font-size: 0.8rem;">All Saved</span>
                </div>

                <!-- Fullscreen Toggler -->
                <button type="button" id="fullscreen-btn" class="theme-toggle-btn border border-color" title="Toggle Fullscreen" style="width: 38px; height: 38px; border-radius: 50%; display: flex; align-items: center; justify-content: center;">
                    <i class="bi bi-fullscreen"></i>
                </button>

                <!-- Persistent Timer Container -->
                <div class="timer-container shadow-sm">
                    <i class="bi bi-hourglass-split"></i>
                    <span id="timer-display">00:00</span>
                </div>
            </div>
        </div>
    </header>

    <!-- Main Assessment Canvas -->
    <main class="container-fluid py-4 px-lg-5">
        
        <!-- Live Progress Slider Tracker -->
        <div class="row mb-4">
            <div class="col-12">
                <div class="glass-panel p-3" style="border-radius: var(--radius-md);">
                    <div class="d-flex justify-content-between mb-2 small text-secondary">
                        <span id="progress-text" class="fw-semibold">0 of ${requestScope.questions.size()} Questions Answered (0%)</span>
                        <span class="fw-semibold text-primary">Progress Tracker</span>
                    </div>
                    <div class="progress bg-primary-light" style="height: 6px; border-radius: var(--radius-pill);">
                        <div id="exam-progress-bar" class="progress-bar bg-primary progress-bar-striped progress-bar-animated" role="progressbar" style="width: 0%;" aria-valuenow="0" aria-valuemin="0" aria-valuemax="100"></div>
                    </div>
                </div>
            </div>
        </div>

        <div class="row g-4">
            <!-- Left Canvas: Active MCQ Slide card -->
            <div class="col-lg-8">
                <form id="exam-form" action="${pageContext.request.contextPath}/user/exam/submit" method="POST" autocomplete="off">
                    <input type="hidden" name="attemptId" value="${requestScope.attempt.id}">
                    
                    <c:forEach var="q" items="${requestScope.questions}" varStatus="status">
                        <!-- Single Slide Wrapper -->
                        <div class="question-container fade-in" 
                             id="q-container-${status.index}" 
                             data-question-id="${q.id}" 
                             style="display: none;">
                             
                            <div class="card-custom p-4 mb-4" style="border-radius: var(--radius-lg); background-color: var(--bg-secondary);">
                                <div class="d-flex justify-content-between align-items-center border-bottom border-color pb-3 mb-4 flex-wrap gap-2">
                                    <span class="badge bg-primary-light text-primary py-2 px-3 fw-bold rounded-pill border border-color" style="font-size: 0.75rem;">
                                        Question ${status.index + 1} of ${requestScope.questions.size()}
                                    </span>
                                    <div class="d-flex gap-2 align-items-center">
                                        <span class="badge bg-success-light text-success px-2.5 py-1.5 rounded border border-success" style="font-size: 0.7rem;">
                                            <i class="bi bi-shield-check me-1"></i> Core Topic
                                        </span>
                                        <span class="text-secondary small fw-semibold">
                                            <i class="bi bi-award-fill me-1 text-primary"></i> ${q.marks} Marks
                                        </span>
                                    </div>
                                </div>
                                
                                <h4 class="fw-semibold mb-4 lh-base text-primary" style="font-family: var(--font-primary); font-size: 1.2rem; font-weight: 500;">
                                    ${q.questionText}
                                </h4>

                                <!-- Interactive MCQ Option Buttons -->
                                <div class="options-group">
                                    <c:forEach var="opt" items="${q.options}">
                                        <c:set var="isSaved" value="${requestScope.savedAnswers[q.id] == opt.id}" />
                                        
                                        <div class="option-card ${isSaved ? 'selected' : ''}" style="border-radius: var(--radius-md);">
                                            <input type="radio" 
                                                   name="answers[${q.id}]" 
                                                   id="opt-${opt.id}" 
                                                   value="${opt.id}" 
                                                   ${isSaved ? 'checked' : ''}>
                                            <label for="opt-${opt.id}" class="w-100 d-flex align-items-center mb-0 cursor-pointer">
                                                <span class="option-letter-badge">${opt.optionLetter}</span>
                                                <span class="option-text fw-medium text-secondary" style="font-size: 0.95rem;">${opt.optionText}</span>
                                            </label>
                                        </div>
                                    </c:forEach>
                                </div>
                            </div>
                        </div>
                    </c:forEach>

                    <!-- Exam Navigation Bar -->
                    <div class="card-custom p-3 d-flex justify-content-between align-items-center flex-wrap gap-2" style="border-radius: var(--radius-md);">
                        <button type="button" id="prev-btn" class="btn btn-outline-secondary border-color text-primary px-4 py-2.5 fw-semibold" style="border-radius: var(--radius-sm); border: 1px solid var(--border-color);">
                            <i class="bi bi-chevron-left me-1"></i> Previous
                        </button>
                        
                        <div class="d-flex gap-2">
                            <button type="button" id="clear-btn" class="btn btn-outline-danger border-0 px-3 py-2 fw-semibold" style="border-radius: var(--radius-sm);">
                                <i class="bi bi-trash3 me-1"></i> Clear Response
                            </button>
                            <button type="button" id="mark-review-btn" class="btn btn-outline-warning border-0 px-3 py-2 fw-semibold" style="border-radius: var(--radius-sm);">
                                <i class="bi bi-bookmark me-1"></i> Mark for Review
                            </button>
                        </div>

                        <button type="button" id="next-btn" class="btn btn-primary-custom px-4 py-2.5">
                            Next Question <i class="bi bi-chevron-right ms-1"></i>
                        </button>
                    </div>
                </form>
            </div>

            <!-- Right Sidebar: Interactive Question Palette Mapping & Submit Panel -->
            <div class="col-lg-4">
                <!-- Palette Layout -->
                <div class="card-custom p-4 mb-4" style="border-radius: var(--radius-lg);">
                    <h5 class="fw-bold mb-4" style="font-family: var(--font-display);">Question Palette</h5>
                    
                    <div class="d-flex flex-wrap gap-2 mb-4">
                        <c:forEach var="q" items="${requestScope.questions}" varStatus="status">
                            <c:set var="optSaved" value="${requestScope.savedAnswers[q.id]}" />
                            <c:choose>
                                <c:when test="${not empty optSaved}">
                                    <c:set var="palClass" value="answered" />
                                </c:when>
                                <c:otherwise>
                                    <c:set var="palClass" value="unvisited" />
                                </c:otherwise>
                            </c:choose>
                            <button type="button" class="palette-btn ${palClass}" id="pal-btn-${status.index}">
                                ${status.index + 1}
                            </button>
                        </c:forEach>
                    </div>

                    <!-- Legend Codes -->
                    <div class="border-top border-color pt-4 small">
                        <h6 class="fw-bold text-secondary small mb-3">STATE CODES LEGEND</h6>
                        <div class="row g-2">
                            <div class="col-6 d-flex align-items-center gap-2">
                                <span class="palette-btn answered" style="width: 16px; height: 16px; font-size: 0;"></span>
                                <span class="text-secondary small" style="font-size: 0.8rem;">Answered</span>
                            </div>
                            <div class="col-6 d-flex align-items-center gap-2">
                                <span class="palette-btn visited" style="width: 16px; height: 16px; font-size: 0;"></span>
                                <span class="text-secondary small" style="font-size: 0.8rem;">Visited</span>
                            </div>
                            <div class="col-6 d-flex align-items-center gap-2">
                                <span class="palette-btn review" style="width: 16px; height: 16px; font-size: 0;"></span>
                                <span class="text-secondary small" style="font-size: 0.8rem;">For Review</span>
                            </div>
                            <div class="col-6 d-flex align-items-center gap-2">
                                <span class="palette-btn unvisited" style="width: 16px; height: 16px; font-size: 0;"></span>
                                <span class="text-secondary small" style="font-size: 0.8rem;">Unvisited</span>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Submit Activation Card -->
                <div class="card-custom p-4 text-center" style="border-radius: var(--radius-lg);">
                    <h6 class="fw-semibold text-secondary mb-2 small">FINISHED YOUR WORK?</h6>
                    <p class="text-muted small mb-4" style="line-height: 1.5;">You can submit and evaluate your attempt at any point prior to countdown expiry.</p>
                    <button type="button" class="btn btn-primary-custom w-100 py-3" data-bs-toggle="modal" data-bs-target="#confirmSubmitModal">
                        Submit Examination <i class="bi bi-check-all fs-5"></i>
                    </button>
                </div>
            </div>
        </div>
    </main>

    <!-- Submission Modal -->
    <div class="modal fade" id="confirmSubmitModal" tabindex="-1" aria-labelledby="confirmSubmitModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content glass-panel" style="background-color: var(--bg-secondary); border-color: var(--border-color); overflow: hidden;">
                <div class="modal-header border-bottom border-color p-4">
                    <h5 class="modal-title fw-bold" id="confirmSubmitModalLabel">Confirm Submission</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close" style="filter: invert(var(--theme-invert, 0));"></button>
                </div>
                <div class="modal-body p-4 text-secondary small" style="line-height: 1.7;">
                    Are you absolutely sure you wish to submit and finalize your examination attempt? <br><br>
                    Once submitted, you will immediately be redirected to your evaluation scorecard report and **cannot** modify your selected answers or re-enter this assessment room.
                </div>
                <div class="modal-footer border-top border-color p-3 bg-primary-light">
                    <button type="button" class="btn btn-outline-secondary border-color text-primary px-3 rounded-pill" data-bs-dismiss="modal" style="border: 1px solid var(--border-color); padding: 8px 16px;">Resume Test</button>
                    <button type="button" id="confirm-submit-btn" class="btn btn-primary-custom px-4 rounded-pill">
                        Submit & Evaluate <i class="bi bi-check-circle-fill"></i>
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- Visibility Tab Security Modal Overlay -->
    <div class="modal fade" id="securityModal" data-bs-backdrop="static" data-bs-keyboard="false" tabindex="-1" aria-labelledby="securityModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content glass-panel" style="background-color: var(--bg-secondary); border-color: var(--border-color); border: 2px solid #ef4444; overflow: hidden;">
                <div class="modal-header border-bottom border-color p-4">
                    <h5 class="modal-title fw-bold text-danger animate-pulse" id="securityModalLabel">
                        <i class="bi bi-exclamation-triangle-fill me-2 text-danger"></i> Proctored Security Warning
                    </h5>
                </div>
                <div class="modal-body p-4 text-secondary small" style="line-height: 1.7;">
                    <p id="security-warning-msg">You have switched tabs, minimized the window, or exited fullscreen mode. This violates secure assessment policies!</p>
                    <div class="alert bg-danger-light text-danger border border-color p-3 rounded-md mt-3" style="background-color: var(--danger-light); border-color: var(--danger);">
                        <strong>Warnings Count: </strong> <span id="warning-count-display" class="fw-bold fs-5 text-danger">0</span> / 3 <br>
                        <span class="small text-muted mt-1 d-block text-secondary">Note: Reaching 3 warnings will trigger automatic paper submission immediately.</span>
                    </div>
                </div>
                <div class="modal-footer border-top border-color p-3 bg-primary-light">
                    <button type="button" id="resume-test-btn" class="btn btn-danger w-100 py-2.5 rounded-pill fw-semibold text-white">
                        I Understand & Resume Test <i class="bi bi-play-circle-fill ms-2"></i>
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- Bootstrap 5 Bundle with Popper JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <!-- Custom Theme JS -->
    <script src="${pageContext.request.contextPath}/assets/js/theme.js"></script>
    <!-- Core Proctoring/Exam Logic JS -->
    <script src="${pageContext.request.contextPath}/assets/js/exam.js"></script>
</body>
</html>
