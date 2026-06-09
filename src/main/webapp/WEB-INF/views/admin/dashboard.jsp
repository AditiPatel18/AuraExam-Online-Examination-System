<jsp:include page="./header.jsp">
    <jsp:param name="title" value="Administrator Dashboard" />
    <jsp:param name="activePage" value="dashboard" />
</jsp:include>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<!-- Welcome Banner -->
<div class="row mb-4">
    <div class="col-12">
        <div class="glass-panel p-4 d-flex align-items-center justify-content-between flex-wrap gap-3" style="background: radial-gradient(circle at top right, rgba(99, 102, 241, 0.08) 0%, transparent 60%);">
            <div>
                <h2 class="fw-bold mb-1" style="font-family: var(--font-display);">AuraExam Administration Control Panel</h2>
                <p class="text-secondary mb-0 small">Overview system audits, dynamic registration logs, examinee scores, and set timers.</p>
            </div>
            <div class="d-flex align-items-center gap-2">
                <a href="${pageContext.request.contextPath}/admin/results/export" class="btn btn-outline-primary bg-white rounded-pill px-3 py-2 fw-semibold shadow-sm">
                    <i class="bi bi-file-earmark-spreadsheet me-1"></i> Export Results CSV
                </a>
                <div class="badge bg-primary text-white px-3 py-2 rounded-pill fw-semibold">
                    <i class="bi bi-shield-check me-1"></i> System Secure
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Alert Messages -->
<c:if test="${not empty sessionScope.successMessage}">
    <div class="alert alert-success d-flex align-items-center p-3 mb-4 small" role="alert">
        <i class="bi bi-check-circle-fill me-2" style="font-size: 1.25rem;"></i>
        <div>${sessionScope.successMessage}</div>
    </div>
    <c:remove var="successMessage" scope="session" />
</c:if>

<!-- Metrics Stats Cards Grid -->
<div class="row g-4 mb-4">
    <div class="col-md-4">
        <div class="card-custom h-100 p-4 d-flex align-items-center justify-content-between">
            <div>
                <span class="d-block text-muted small text-uppercase fw-semibold mb-1">Total Candidates</span>
                <span class="display-6 fw-bold text-primary" style="font-family: var(--font-display);">${requestScope.totalUsers}</span>
            </div>
            <div class="badge bg-primary-light text-primary p-3 rounded-md fs-3">
                <i class="bi bi-people-fill"></i>
            </div>
        </div>
    </div>

    <div class="col-md-4">
        <div class="card-custom h-100 p-4 d-flex align-items-center justify-content-between">
            <div>
                <span class="d-block text-muted small text-uppercase fw-semibold mb-1">Total Exams</span>
                <span class="display-6 fw-bold text-primary" style="font-family: var(--font-display);">${requestScope.totalExams}</span>
            </div>
            <div class="badge bg-primary-light text-primary p-3 rounded-md fs-3">
                <i class="bi bi-journal-text"></i>
            </div>
        </div>
    </div>

    <div class="col-md-4">
        <div class="card-custom h-100 p-4 d-flex align-items-center justify-content-between">
            <div>
                <span class="d-block text-muted small text-uppercase fw-semibold mb-1">Total Attempts</span>
                <span class="display-6 fw-bold text-primary" style="font-family: var(--font-display);">${requestScope.totalAttempts}</span>
            </div>
            <div class="badge bg-primary-light text-primary p-3 rounded-md fs-3">
                <i class="bi bi-clipboard-data-fill"></i>
            </div>
        </div>
    </div>

    <div class="col-md-4">
        <div class="card-custom h-100 p-4 d-flex align-items-center justify-content-between">
            <div>
                <span class="d-block text-muted small text-uppercase fw-semibold mb-1">Active Exams</span>
                <span class="display-6 fw-bold text-success" style="font-family: var(--font-display);">${requestScope.activeExams}</span>
            </div>
            <div class="badge bg-success-light text-success p-3 rounded-md fs-3">
                <i class="bi bi-play-circle-fill"></i>
            </div>
        </div>
    </div>

    <div class="col-md-4">
        <div class="card-custom h-100 p-4 d-flex align-items-center justify-content-between">
            <div>
                <span class="d-block text-muted small text-uppercase fw-semibold mb-1">Completed Exams</span>
                <span class="display-6 fw-bold text-secondary" style="font-family: var(--font-display);">${requestScope.completedExams}</span>
            </div>
            <div class="badge bg-light text-secondary p-3 rounded-md fs-3">
                <i class="bi bi-check-circle-fill"></i>
            </div>
        </div>
    </div>

    <div class="col-md-4">
        <div class="card-custom h-100 p-4 d-flex align-items-center justify-content-between">
            <div>
                <span class="d-block text-muted small text-uppercase fw-semibold mb-1">Pending Evals</span>
                <span class="display-6 fw-bold text-danger" style="font-family: var(--font-display);">${requestScope.pendingEvaluations}</span>
            </div>
            <div class="badge bg-danger-light text-danger p-3 rounded-md fs-3">
                <i class="bi bi-hourglass-split"></i>
            </div>
        </div>
    </div>

    <div class="col-md-4">
        <div class="card-custom h-100 p-4 d-flex align-items-center justify-content-between">
            <div>
                <span class="d-block text-muted small text-uppercase fw-semibold mb-1">Global Pass Rate</span>
                <span class="display-6 fw-bold text-success" style="font-family: var(--font-display);">
                    <fmt:formatNumber value="${requestScope.passRate}" maxFractionDigits="1" />%
                </span>
            </div>
            <div class="badge bg-success-light text-success p-3 rounded-md fs-3">
                <i class="bi bi-award-fill"></i>
            </div>
        </div>
    </div>

    <div class="col-md-4">
        <div class="card-custom h-100 p-4 d-flex align-items-center justify-content-between">
            <div>
                <span class="d-block text-muted small text-uppercase fw-semibold mb-1">Average Score</span>
                <span class="display-6 fw-bold text-info" style="font-family: var(--font-display);">
                    <fmt:formatNumber value="${requestScope.averageScore}" maxFractionDigits="1" />
                </span>
            </div>
            <div class="badge bg-info text-white p-3 rounded-md fs-3">
                <i class="bi bi-bar-chart-fill"></i>
            </div>
        </div>
    </div>

    <div class="col-md-4">
        <div class="card-custom h-100 p-4 d-flex align-items-center justify-content-between">
            <div>
                <span class="d-block text-muted small text-uppercase fw-semibold mb-1">Top Performer</span>
                <span class="fs-4 fw-bold text-warning text-truncate" style="font-family: var(--font-display); max-width: 150px; display: inline-block;" title="${requestScope.topPerformer}">
                    ${requestScope.topPerformer}
                </span>
            </div>
            <div class="badge bg-warning text-white p-3 rounded-md fs-3">
                <i class="bi bi-star-fill"></i>
            </div>
        </div>
    </div>
</div>

<!-- Recent Submissions Log Table -->
<div class="row">
    <div class="col-12">
        <div class="card-custom p-4">
            <h4 class="fw-bold mb-4 d-flex align-items-center gap-2" style="font-family: var(--font-display);">
                <i class="bi bi-clock-history text-primary"></i> Recent Candidate Submissions
            </h4>
            
            <c:choose>
                <c:when test="${empty requestScope.recentResults}">
                    <div class="text-center py-5">
                        <i class="bi bi-inboxes text-muted fs-1 mb-3"></i>
                        <p class="text-secondary mb-0">No exam attempts have been completed yet.</p>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="table-responsive">
                        <table class="table table-hover border-color align-middle">
                            <thead class="bg-primary-light text-secondary small">
                                <tr>
                                    <th scope="col" class="py-3">Candidate Name</th>
                                    <th scope="col">Exam Title</th>
                                    <th scope="col">Date Attempted</th>
                                    <th scope="col">Correct Answers</th>
                                    <th scope="col">Score</th>
                                    <th scope="col">Percentage</th>
                                    <th scope="col">Status</th>
                                </tr>
                            </thead>
                            <tbody class="small">
                                <c:forEach var="res" items="${requestScope.recentResults}">
                                    <tr>
                                        <td class="fw-semibold text-primary py-3">
                                            <i class="bi bi-person-fill text-muted me-1"></i> ${res.userName}
                                        </td>
                                        <td>${res.examTitle}</td>
                                        <td>
                                            <fmt:formatDate value="${res.createdAt}" pattern="yyyy-MM-dd HH:mm" />
                                        </td>
                                        <td>${res.correctAnswers} / ${res.totalQuestions}</td>
                                        <td>${res.score} Marks</td>
                                        <td class="fw-bold">
                                            <fmt:formatNumber value="${res.percentage}" maxFractionDigits="1" />%
                                        </td>
                                        <td>
                                            <span class="badge ${res.status == 'PASS' ? 'bg-success-light text-success' : 'bg-danger-light text-danger'} px-3 py-2 rounded-pill fw-semibold">
                                                <i class="bi ${res.status == 'PASS' ? 'bi-check-circle' : 'bi-x-circle'} me-1"></i> ${res.status}
                                            </span>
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
</div>

<!-- Analytics and Logs Grid -->
<div class="row mt-4">
    <div class="col-lg-6 mb-4">
        <div class="card-custom p-4 h-100">
            <h4 class="fw-bold mb-4 d-flex align-items-center gap-2" style="font-family: var(--font-display);">
                <i class="bi bi-pie-chart-fill text-primary"></i> Exam Performance Analytics
            </h4>
            <div style="position: relative; height:300px; width:100%">
                <canvas id="performanceChart"></canvas>
            </div>
            <script>
                const ctx = document.getElementById('performanceChart').getContext('2d');
                const performanceChart = new Chart(ctx, {
                    type: 'doughnut',
                    data: {
                        labels: ['Passed', 'Failed'],
                        datasets: [{
                            data: [${requestScope.passRate}, ${100 - requestScope.passRate}],
                            backgroundColor: ['#10b981', '#ef4444'],
                            borderWidth: 0,
                            hoverOffset: 4
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: {
                            legend: {
                                position: 'bottom',
                                labels: { color: '#9ca3af' }
                            }
                        }
                    }
                });
            </script>
        </div>
    </div>
    
    <div class="col-lg-6 mb-4">
        <div class="card-custom p-4 h-100 overflow-auto" style="max-height: 400px;">
            <h4 class="fw-bold mb-4 d-flex align-items-center gap-2" style="font-family: var(--font-display);">
                <i class="bi bi-activity text-info"></i> Activity Feed
            </h4>
            
            <c:choose>
                <c:when test="${empty requestScope.activityLogs}">
                    <div class="text-center py-4">
                        <p class="text-secondary mb-0">No recent activity.</p>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="timeline position-relative">
                        <c:forEach var="log" items="${requestScope.activityLogs}">
                            <div class="d-flex mb-3">
                                <div class="me-3 mt-1">
                                    <div class="bg-primary rounded-circle" style="width: 10px; height: 10px;"></div>
                                </div>
                                <div>
                                    <h6 class="mb-1 text-white fw-semibold">${log.action} <span class="text-muted small ms-2"><fmt:formatDate value="${log.timestamp}" pattern="MMM dd, HH:mm" /></span></h6>
                                    <p class="text-secondary small mb-0">${log.details}</p>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<jsp:include page="./footer.jsp" />
