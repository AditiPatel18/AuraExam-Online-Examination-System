<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en" data-theme="dark">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>AuraExam | Premium Online Examination & Timed MCQ Platform</title>
    
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.0/font/bootstrap-icons.css" rel="stylesheet">
    <!-- Google Fonts Poppins/Inter -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <!-- Custom Style CSS -->
    <link href="${pageContext.request.contextPath}/assets/css/style.css" rel="stylesheet">
</head>
<body>

    <!-- Transparent Sticky Navbar -->
    <nav class="navbar navbar-expand-lg navbar-custom sticky-top">
        <div class="container">
            <a class="navbar-brand d-flex align-items-center text-decoration-none text-reset" href="${pageContext.request.contextPath}/index.jsp">
                <i class="bi bi-rocket-takeoff-fill text-primary me-2 fs-3"></i>
                <span class="fs-4 fw-bold" style="font-family: var(--font-display);">AURA<span class="text-primary">EXAM</span></span>
            </a>
            
            <button class="navbar-toggler border-0" type="button" data-bs-toggle="collapse" data-bs-target="#landingNavbar" aria-controls="landingNavbar" aria-expanded="false" aria-label="Toggle navigation">
                <span class="navbar-toggler-icon"></span>
            </button>
            
            <div class="collapse navbar-collapse" id="landingNavbar">
                <ul class="navbar-nav ms-auto mb-2 mb-lg-0 align-items-center gap-3">
                    <li>
                        <button id="theme-toggle" class="theme-toggle-btn" title="Toggle Theme">
                            <i class="bi bi-sun-fill text-warning"></i>
                        </button>
                    </li>
                    <c:choose>
                        <c:when test="${not empty sessionScope.user}">
                            <li>
                                <a href="${pageContext.request.contextPath}/user/dashboard" class="btn btn-primary-custom px-4">
                                    Student Workspace <i class="bi bi-grid-1x2-fill ms-2"></i>
                                </a>
                            </li>
                        </c:when>
                        <c:when test="${not empty sessionScope.admin}">
                            <li>
                                <a href="${pageContext.request.contextPath}/admin/dashboard" class="btn btn-primary-custom px-4">
                                    Admin Dashboard <i class="bi bi-shield-lock-fill ms-2"></i>
                                </a>
                            </li>
                        </c:when>
                        <c:otherwise>
                            <li>
                                <a href="${pageContext.request.contextPath}/login.jsp" class="btn btn-link text-secondary text-decoration-none fw-semibold px-3 py-2">Sign In</a>
                            </li>
                            <li>
                                <a href="${pageContext.request.contextPath}/register.jsp" class="btn btn-primary-custom px-4">Get Started</a>
                            </li>
                        </c:otherwise>
                    </c:choose>
                </ul>
            </div>
        </div>
    </nav>

    <!-- Main Hero Workspace Section -->
    <div class="container py-5 mt-4">
        <div class="row align-items-center py-5">
            <!-- Left hero: text & badges -->
            <div class="col-lg-6 mb-5 mb-lg-0 fade-in">
                <div class="badge bg-primary-light text-primary px-3 py-2 rounded-pill fw-semibold mb-3 border border-color" style="font-size: 0.8rem;">
                    <i class="bi bi-shield-lock-fill me-2 text-primary"></i>SECURE TIMED ASSESSMENT PORTAL
                </div>
                <h1 class="display-3 fw-bold mb-4 lh-tight" style="font-family: var(--font-display); font-weight: 800; font-size: 3.2rem;">
                    The Ultimate <br>
                    <span class="text-gradient">Online Examination</span><br>
                    Workspace.
                </h1>
                <p class="fs-6 text-secondary mb-5" style="max-width: 520px; line-height: 1.7;">
                    Experience professional CBT testing designed with complete proctoring integrity. Features secure real-time countdown sync, background autosaves, interactive question palettes, and robust BCrypt database credentials.
                </p>
                
                <div class="d-flex flex-wrap gap-3">
                    <c:choose>
                        <c:when test="${not empty sessionScope.user}">
                            <a href="${pageContext.request.contextPath}/user/dashboard" class="btn btn-primary-custom btn-lg px-5 py-3" style="font-size: 1rem;">
                                Access Assessment Room <i class="bi bi-arrow-right-circle"></i>
                            </a>
                        </c:when>
                        <c:when test="${not empty sessionScope.admin}">
                            <a href="${pageContext.request.contextPath}/admin/dashboard" class="btn btn-primary-custom btn-lg px-5 py-3" style="font-size: 1rem;">
                                Manage Question Bank <i class="bi bi-shield-lock-fill"></i>
                            </a>
                        </c:when>
                        <c:otherwise>
                            <a href="${pageContext.request.contextPath}/login.jsp" class="btn btn-primary-custom btn-lg px-5 py-3" style="font-size: 1rem;">
                                Start Examination <i class="bi-chevron-right"></i>
                            </a>
                            <a href="${pageContext.request.contextPath}/register.jsp" class="btn btn-outline-secondary btn-lg px-4 py-3 border-color text-primary fw-semibold" style="font-size: 1rem; border: 1px solid var(--border-color); border-radius: var(--radius-sm);">
                                Create Dynamic Account
                            </a>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
            
            <!-- Right hero: interactive panel mockup -->
            <div class="col-lg-6 fade-in" style="animation-delay: 0.15s;">
                <div class="glass-panel p-5 text-center position-relative overflow-hidden shadow-lg border border-color" style="background: radial-gradient(circle at 10% 20%, rgba(99, 102, 241, 0.08) 0%, transparent 60%); border-radius: var(--radius-lg);">
                    <div class="p-2">
                        <div class="badge bg-primary-light text-primary p-3 rounded-circle mb-4 border border-color fs-3">
                            <i class="bi bi-laptop-fill"></i>
                        </div>
                        <h3 class="fw-bold mb-2" style="font-family: var(--font-display);">Standard Java Assessment</h3>
                        <p class="text-secondary small mb-4 mx-auto" style="max-width: 380px; line-height: 1.6;">
                            A premium exam structure covering OOPs, multi-threading, dynamic collections, and memory safety rules.
                        </p>
                        
                        <div class="row g-2 justify-content-center mt-3 bg-primary-light border border-color rounded-md p-3 mx-2" style="border-radius: var(--radius-md);">
                            <div class="col-4 border-end border-color">
                                <span class="d-block fs-4 fw-bold text-primary">10m</span>
                                <span class="text-muted small" style="font-size: 0.75rem;">Duration</span>
                            </div>
                            <div class="col-4 border-end border-color">
                                <span class="d-block fs-4 fw-bold text-primary">5</span>
                                <span class="text-muted small" style="font-size: 0.75rem;">MCQs</span>
                            </div>
                            <div class="col-4">
                                <span class="d-block fs-4 fw-bold text-primary">50%</span>
                                <span class="text-muted small" style="font-size: 0.75rem;">Passing Limit</span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Features Specifications Grid -->
    <div class="container py-5 border-top border-color">
        <div class="text-center mb-5 mt-4">
            <span class="text-primary small fw-bold text-uppercase tracking-wider">PLATFORM HIGHLIGHTS</span>
            <h2 class="display-5 fw-bold mt-2" style="font-family: var(--font-display); font-size: 2.5rem;">Engineered for Supreme Performance</h2>
            <p class="text-secondary fs-6 max-width-600 mx-auto mt-2" style="max-width: 600px;">Professional candidate authentication combined with persistent quiz proctoring.</p>
        </div>
        
        <div class="row g-4 mt-2">
            <div class="col-md-4">
                <div class="card-custom p-4 h-100" style="border-radius: var(--radius-md);">
                    <div class="badge bg-primary-light text-primary p-3 rounded-md mb-4 fs-4 border border-color" style="border-radius: var(--radius-md);">
                        <i class="bi bi-clock-history"></i>
                    </div>
                    <h4 class="fw-bold mb-3" style="font-family: var(--font-display); font-size: 1.25rem;">Live Countdown & Persistence</h4>
                    <p class="text-secondary small mb-0" style="line-height: 1.7; font-size: 0.9rem;">
                        Countdown timers synchronize dynamically with the active database session. If the candidate closes the browser window or reloads, the remaining assessment seconds are restored to prevent time manipulation.
                    </p>
                </div>
            </div>
            
            <div class="col-md-4">
                <div class="card-custom p-4 h-100" style="border-radius: var(--radius-md);">
                    <div class="badge bg-primary-light text-primary p-3 rounded-md mb-4 fs-4 border border-color" style="border-radius: var(--radius-md);">
                        <i class="bi bi-cloud-arrow-up-fill"></i>
                    </div>
                    <h4 class="fw-bold mb-3" style="font-family: var(--font-display); font-size: 1.25rem;">Background Autosave Sync</h4>
                    <p class="text-secondary small mb-0" style="line-height: 1.7; font-size: 0.9rem;">
                        Every MCQ selection immediately dispatches a silent dynamic AJAX payload to the backend server. Your work is persistently stored on check, mitigating connection losses.
                    </p>
                </div>
            </div>
            
            <div class="col-md-4">
                <div class="card-custom p-4 h-100" style="border-radius: var(--radius-md);">
                    <div class="badge bg-primary-light text-primary p-3 rounded-md mb-4 fs-4 border border-color" style="border-radius: var(--radius-md);">
                        <i class="bi bi-file-earmark-bar-graph"></i>
                    </div>
                    <h4 class="fw-bold mb-3" style="font-family: var(--font-display); font-size: 1.25rem;">Granular Scorecard Audit</h4>
                    <p class="text-secondary small mb-0" style="line-height: 1.7; font-size: 0.9rem;">
                        Get immediate results upon final submission. Audit percentages, passing success badges, correct/incorrect choice mappings, and detailed breakdowns of every option selection.
                    </p>
                </div>
            </div>
        </div>
    </div>

    <!-- Bottom CTA banner -->
    <div class="container py-5 mt-4">
        <div class="glass-panel p-5 text-center position-relative overflow-hidden border border-color" style="background: radial-gradient(circle at center, rgba(99, 102, 241, 0.08) 0%, transparent 80%); border-radius: var(--radius-lg);">
            <h2 class="fw-bold mb-3" style="font-family: var(--font-display);">Ready to Demonstrate Your Competency?</h2>
            <p class="text-secondary max-width-600 mx-auto mb-4 small" style="max-width: 600px; line-height: 1.6;">
                Sign up as a new candidate today or log in to access your dashboard, past scorecards, and currently active examination schedules.
            </p>
            <a href="${pageContext.request.contextPath}/register.jsp" class="btn btn-primary-custom px-5 py-3" style="font-size: 1rem;">
                Register Candidate Profile <i class="bi bi-person-plus-fill"></i>
            </a>
        </div>
    </div>

    <!-- Global Footer -->
    <footer class="border-top border-color py-4 mt-5 text-center text-muted small">
        <div class="container">
            <p class="mb-0">© 2026 AuraExam Platform. Designed with Bootstrap 5 and Jakarta EE 10. All rights reserved.</p>
        </div>
    </footer>

    <!-- Bootstrap 5 Bundle with Popper JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <!-- Custom Theme JS -->
    <script src="${pageContext.request.contextPath}/assets/js/theme.js"></script>
</body>
</html>
