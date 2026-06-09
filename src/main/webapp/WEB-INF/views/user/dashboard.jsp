<jsp:include page="../common/header.jsp">
    <jsp:param name="title" value="Candidate Dashboard" />
    <jsp:param name="activePage" value="dashboard" />
</jsp:include>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!-- Calculate User Performance Statistics dynamically -->
<c:set var="totalAttempts" value="${requestScope.results.size()}" />
<c:set var="passAttempts" value="0" />
<c:set var="sumScores" value="0" />
<c:set var="sumPercentage" value="0" />
<c:forEach var="res" items="${requestScope.results}">
    <c:if test="${res.status == 'PASS'}">
        <c:set var="passAttempts" value="${passAttempts + 1}" />
    </c:if>
    <c:set var="sumScores" value="${sumScores + res.score}" />
    <c:set var="sumPercentage" value="${sumPercentage + res.percentage}" />
</c:forEach>

<c:set var="averageScore" value="0" />
<c:set var="averagePercentage" value="0" />
<c:set var="passPercentageVal" value="0" />
<c:if test="${totalAttempts > 0}">
    <c:set var="averageScore" value="${sumScores / totalAttempts}" />
    <c:set var="averagePercentage" value="${sumPercentage / totalAttempts}" />
    <c:set var="passPercentageVal" value="${Math.round((passAttempts / totalAttempts) * 100)}" />
</c:if>

<!-- Welcome Banner Block -->
<div class="row mb-4 fade-in">
    <div class="col-12">
        <div class="glass-panel p-4 d-flex align-items-center justify-content-between flex-wrap gap-3" 
             style="background: radial-gradient(circle at top right, rgba(99, 102, 241, 0.12) 0%, transparent 60%);">
            <div>
                <span class="text-primary small fw-semibold text-uppercase tracking-wider">CANDIDATE PANEL</span>
                <h2 class="fw-bold mb-1 mt-1" style="font-family: var(--font-display);">Welcome back, <span class="text-gradient">${sessionScope.user.name}</span>!</h2>
                <p class="text-secondary mb-0 small">Select an examination room below or audit your past completion scorecards.</p>
            </div>
            <div class="badge badge-verified px-3 py-2 rounded-pill fw-semibold">
                <i class="bi bi-patch-check-fill me-1"></i> Verified Candidate
            </div>
        </div>
    </div>
</div>

<!-- Success/Error Messages -->
<c:if test="${not empty sessionScope.successMessage}">
    <div class="alert alert-success d-flex align-items-center p-3 mb-4 small fade-in" role="alert" style="border-radius: var(--radius-sm);">
        <i class="bi bi-check-circle-fill me-2 fs-5"></i>
        <div>${sessionScope.successMessage}</div>
    </div>
    <c:remove var="successMessage" scope="session" />
</c:if>

<c:if test="${not empty sessionScope.errorMessage}">
    <div class="alert alert-danger d-flex align-items-center p-3 mb-4 small fade-in" role="alert" style="border-radius: var(--radius-sm);">
        <i class="bi bi-exclamation-triangle-fill me-2 fs-5"></i>
        <div>${sessionScope.errorMessage}</div>
    </div>
    <c:remove var="errorMessage" scope="session" />
</c:if>

<!-- High Level Performance Analytics Cards -->
<div class="row g-4 mb-4 fade-in" style="animation-delay: 0.08s;">
    <!-- Average Score Metric Card -->
    <div class="col-sm-6 col-lg-3">
        <div class="card-custom p-4 d-flex align-items-center justify-content-between">
            <div>
                <span class="text-muted small fw-semibold text-uppercase d-block mb-1">Average Score</span>
                <h3 class="fw-bold mb-0 text-primary">
                    <fmt:formatNumber value="${averageScore}" maxFractionDigits="1" />
                </h3>
            </div>
            <div class="badge bg-primary-light text-primary p-3 rounded-circle">
                <i class="bi bi-award fs-4"></i>
            </div>
        </div>
    </div>
    
    <!-- Average Percentage Metric Card -->
    <div class="col-sm-6 col-lg-3">
        <div class="card-custom p-4 d-flex align-items-center justify-content-between">
            <div>
                <span class="text-muted small fw-semibold text-uppercase d-block mb-1">Average Accuracy</span>
                <h3 class="fw-bold mb-0 text-success">
                    <fmt:formatNumber value="${averagePercentage}" maxFractionDigits="1" />%
                </h3>
            </div>
            <div class="badge bg-success-light text-success p-3 rounded-circle">
                <i class="bi bi-percent fs-4"></i>
            </div>
        </div>
    </div>

    <!-- Pass Rate Success Metric Card -->
    <div class="col-sm-6 col-lg-3">
        <div class="card-custom p-4 d-flex align-items-center justify-content-between">
            <div>
                <span class="text-muted small fw-semibold text-uppercase d-block mb-1">Pass Success Rate</span>
                <h3 class="fw-bold mb-0 text-warning">${passPercentageVal}%</h3>
            </div>
            <div class="badge bg-warning-light text-warning p-3 rounded-circle">
                <i class="bi bi-shield-check fs-4"></i>
            </div>
        </div>
    </div>

    <!-- Total Attempts Metric Card -->
    <div class="col-sm-6 col-lg-3">
        <div class="card-custom p-4 d-flex align-items-center justify-content-between">
            <div>
                <span class="text-muted small fw-semibold text-uppercase d-block mb-1">Total Assessments</span>
                <h3 class="fw-bold mb-0 text-info">${totalAttempts} attempts</h3>
            </div>
            <div class="badge bg-primary-light text-primary p-3 rounded-circle" style="background-color: rgba(0, 180, 216, 0.08) !important;">
                <i class="bi bi-file-earmark-text fs-4 text-info"></i>
            </div>
        </div>
    </div>
</div>

<!-- Main Workspace Layout Grid -->
<div class="row g-4 fade-in" style="animation-delay: 0.15s;">
    <!-- Left Column: Available Exams & Recent Scorecards -->
    <div class="col-lg-8">
        <!-- Available Exams Card -->
        <div class="card-custom p-4 mb-4">
            <h4 class="fw-bold mb-4 d-flex align-items-center gap-2" style="font-family: var(--font-display);">
                <i class="bi bi-journal-check text-primary"></i> Available Examinations
            </h4>
            
            <c:choose>
                <c:when test="${empty requestScope.exams}">
                    <div class="text-center py-5">
                        <i class="bi bi-inboxes text-muted fs-1 mb-3 d-block"></i>
                        <p class="text-secondary small">No exam papers are currently scheduled by administrators.</p>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="row g-3">
                        <c:forEach var="exam" items="${requestScope.exams}">
                            <div class="col-md-6">
                                <div class="glass-panel p-4 h-100 d-flex flex-column justify-content-between" style="border-radius: var(--radius-md); background: rgba(20, 27, 47, 0.45);">
                                    <div>
                                        <div class="d-flex align-items-center justify-content-between mb-3">
                                            <span class="badge bg-primary-light text-primary px-2.5 py-1 small rounded border border-color">MCQ Test</span>
                                            <span class="text-muted small fw-semibold"><i class="bi bi-shield-check text-success"></i> Secure</span>
                                        </div>
                                        <h5 class="fw-bold text-primary mb-2">${exam.title}</h5>
                                        <p class="text-secondary small mb-4 text-truncate-3" style="min-height: 60px; line-height: 1.6;">
                                            ${exam.description}
                                        </p>
                                    </div>
                                    <div>
                                        <div class="d-flex align-items-center gap-3 mb-4 text-muted small border-top border-color pt-3">
                                            <span class="d-flex align-items-center gap-1"><i class="bi bi-clock-history text-primary"></i> ${exam.durationMinutes} Min</span>
                                            <span class="d-flex align-items-center gap-1"><i class="bi bi-award-fill text-primary"></i> ${exam.passPercentage}% Passing</span>
                                        </div>
                                        <a href="${pageContext.request.contextPath}/user/exam/instructions?examId=${exam.id}" class="btn btn-primary-custom w-100 py-2.5">
                                            Start Assessment <i class="bi bi-play-fill"></i>
                                        </a>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <!-- Past Scorecards Card -->
        <div class="card-custom p-4">
            <h4 class="fw-bold mb-4 d-flex align-items-center gap-2" style="font-family: var(--font-display);">
                <i class="bi bi-file-earmark-bar-graph text-primary"></i> Examination Records & Scorecards
            </h4>
            
            <c:choose>
                <c:when test="${empty requestScope.results}">
                    <div class="text-center py-5">
                        <i class="bi bi-clipboard-x text-muted fs-1 mb-3 d-block"></i>
                        <p class="text-secondary small mb-0">You haven't completed any examination assessments yet.</p>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="table-responsive">
                        <table class="table table-hover align-middle">
                            <thead class="bg-primary-light text-secondary small">
                                <tr>
                                    <th scope="col" class="py-3">Exam Name</th>
                                    <th scope="col">Date Completed</th>
                                    <th scope="col">Correct Keys</th>
                                    <th scope="col">Score</th>
                                    <th scope="col">Percentage</th>
                                    <th scope="col">Status</th>
                                    <th scope="col" class="text-end">Action</th>
                                </tr>
                            </thead>
                            <tbody class="small text-secondary">
                                <c:forEach var="res" items="${requestScope.results}">
                                    <tr>
                                        <td class="fw-semibold text-primary py-3.5">${res.examTitle}</td>
                                        <td>
                                            <fmt:formatDate value="${res.createdAt}" pattern="yyyy-MM-dd HH:mm" />
                                        </td>
                                        <td>${res.correctAnswers} / ${res.totalQuestions}</td>
                                        <td class="fw-medium">${res.score} Marks</td>
                                        <td class="fw-semibold text-primary">
                                            <fmt:formatNumber value="${res.percentage}" maxFractionDigits="1" />%
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${res.status == 'PASS'}">
                                                    <span class="badge bg-success-light text-success px-3 py-1.5 rounded-pill fw-semibold border border-success" style="font-size: 0.75rem;">
                                                        <i class="bi bi-check-circle me-1"></i> PASS
                                                    </span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge bg-danger-light text-danger px-3 py-1.5 rounded-pill fw-semibold border border-danger" style="font-size: 0.75rem;">
                                                        <i class="bi bi-x-circle me-1"></i> FAIL
                                                    </span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="text-end">
                                            <a href="${pageContext.request.contextPath}/user/exam/result?attemptId=${res.attemptId}" class="btn btn-outline-secondary btn-sm border-color text-primary px-3 rounded-pill fw-semibold">
                                                View Scorecard <i class="bi bi-eye ms-1"></i>
                                            </a>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <!-- Right Column: Stats, Leaderboard & Upcoming -->
    <div class="col-lg-4">
        <!-- Assessment Progress / Circular Gauge -->
        <div class="card-custom p-4 mb-4">
            <h5 class="fw-bold mb-4 d-flex align-items-center gap-2" style="font-family: var(--font-display);">
                <i class="bi bi-graph-up-arrow text-primary"></i> Passing Success Rate
            </h5>
            
            <div class="text-center py-4 mb-4 bg-primary-light border border-color rounded-md">
                <div class="circular-progress-mock" style="--progress-val: ${passPercentageVal};" data-label="${passPercentageVal}%"></div>
                <span class="d-block text-secondary small text-uppercase fw-semibold mt-3">Accuracy Threshold</span>
            </div>

            <div class="d-flex flex-column gap-1">
                <div class="d-flex justify-content-between align-items-center border-bottom border-color py-3">
                    <span class="text-secondary small fw-medium d-flex align-items-center gap-2"><i class="bi bi-journals text-primary"></i> Total Attempts</span>
                    <span class="fw-bold text-primary">${totalAttempts}</span>
                </div>
                <div class="d-flex justify-content-between align-items-center border-bottom border-color py-3">
                    <span class="text-secondary small fw-medium d-flex align-items-center gap-2"><i class="bi bi-check-circle-fill text-success"></i> Passed Modules</span>
                    <span class="fw-bold text-success">${passAttempts}</span>
                </div>
                <div class="d-flex justify-content-between align-items-center py-3">
                    <span class="text-secondary small fw-medium d-flex align-items-center gap-2"><i class="bi bi-x-circle-fill text-danger"></i> Failed Retakes</span>
                    <span class="fw-bold text-danger">${totalAttempts - passAttempts}</span>
                </div>
            </div>
        </div>

        <!-- Leaderboard Mini Panel -->
        <div class="card-custom p-4 mb-4">
            <h5 class="fw-bold mb-3 d-flex align-items-center gap-2" style="font-family: var(--font-display);">
                <i class="bi bi-trophy text-primary"></i> Student Leaderboard
            </h5>
            <p class="text-secondary small mb-3">Active mock rank statistics for standard exams.</p>
            
            <div class="leaderboard-list">
                <c:choose>
                    <c:when test="${empty requestScope.leaderboard}">
                        <div class="text-center py-4">
                            <p class="text-secondary small mb-0">No active students on leaderboard yet.</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="entry" items="${requestScope.leaderboard}" varStatus="status">
                            <div class="leaderboard-item">
                                <div class="d-flex align-items-center gap-2">
                                    <c:choose>
                                        <c:when test="${status.index == 0}">
                                            <span class="badge bg-warning text-dark rounded-circle px-2">1</span>
                                        </c:when>
                                        <c:when test="${status.index == 1}">
                                            <span class="badge bg-secondary text-white rounded-circle px-2">2</span>
                                        </c:when>
                                        <c:when test="${status.index == 2}">
                                            <span class="badge bg-danger-light text-danger rounded-circle px-2">3</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-light text-secondary rounded-circle px-2">${status.count}</span>
                                        </c:otherwise>
                                    </c:choose>
                                    <span class="text-primary small fw-semibold">
                                        ${entry.userName} ${entry.userName == sessionScope.user.name ? '(You)' : ''}
                                    </span>
                                </div>
                                <span class="text-success small fw-bold">
                                    <fmt:formatNumber value="${entry.percentage}" maxFractionDigits="1" />%
                                </span>
                            </div>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <!-- Upcoming Examination Schedule -->
        <div class="card-custom p-4">
            <h5 class="fw-bold mb-3 d-flex align-items-center gap-2" style="font-family: var(--font-display);">
                <i class="bi bi-calendar-event text-primary"></i> Upcoming Assessments
            </h5>
            
            <div class="d-flex flex-column gap-3 mt-3">
                <c:choose>
                    <c:when test="${empty requestScope.upcomingExams}">
                        <div class="text-center py-4">
                            <p class="text-secondary small mb-0">No upcoming exams scheduled.</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="upcoming" items="${requestScope.upcomingExams}">
                            <div class="d-flex align-items-start gap-3 bg-primary-light p-3 rounded-md border border-color">
                                <div class="badge bg-primary text-white p-2.5 rounded"><i class="bi bi-calendar"></i></div>
                                <div>
                                    <h6 class="fw-bold text-primary mb-1" style="font-size: 0.9rem;">${upcoming.title}</h6>
                                    <span class="d-block text-secondary small" style="font-size: 0.8rem;"><i class="bi bi-clock me-1"></i> 
                                        <fmt:formatDate value="${upcoming.startTime}" pattern="MMM dd, HH:mm z" />
                                    </span>
                                </div>
                            </div>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</div>

<jsp:include page="../common/footer.jsp" />
