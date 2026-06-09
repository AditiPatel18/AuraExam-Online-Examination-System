<jsp:include page="../common/header.jsp">
    <jsp:param name="title" value="Examination Scorecard" />
    <jsp:param name="activePage" value="dashboard" />
</jsp:include>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!-- Congratulation/Evaluation Banner Header -->
<div class="row mb-4 fade-in">
    <div class="col-12">
        <c:choose>
            <c:when test="${requestScope.result.status == 'PASS'}">
                <div class="glass-panel p-5 text-center border-success" 
                     style="background: radial-gradient(circle at center, rgba(16, 185, 129, 0.12) 0%, transparent 80%); border-radius: var(--radius-lg);">
                    <div class="badge bg-success-light text-success p-3 rounded-circle mb-3 fs-3 border border-success">
                        <i class="bi bi-award-fill"></i>
                    </div>
                    <h2 class="display-6 fw-bold text-success animate-pulse" style="font-family: var(--font-display);">Congratulations! You Passed!</h2>
                    <p class="text-secondary small max-width-600 mx-auto mt-2" style="line-height: 1.7; max-width: 600px;">
                        You have successfully demonstrated competency in **${requestScope.exam.title}**. Your credentials and scores have been recorded.
                    </p>
                </div>
            </c:when>
            <c:otherwise>
                <div class="glass-panel p-5 text-center border-danger" 
                     style="background: radial-gradient(circle at center, rgba(239, 68, 68, 0.12) 0%, transparent 80%); border-radius: var(--radius-lg);">
                    <div class="badge bg-danger-light text-danger p-3 rounded-circle mb-3 fs-3 border border-danger">
                        <i class="bi bi-journal-x"></i>
                    </div>
                    <h2 class="display-6 fw-bold text-danger" style="font-family: var(--font-display);">Evaluation Result: Fail</h2>
                    <p class="text-secondary small max-width-600 mx-auto mt-2" style="line-height: 1.7; max-width: 600px;">
                        Unfortunately, you did not meet the passing score requirement of **${requestScope.exam.passPercentage}%** for **${requestScope.exam.title}**. Keep studying and try again!
                    </p>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<!-- Key Performance Metrics Grid -->
<div class="row g-4 mb-4 fade-in" style="animation-delay: 0.1s;">
    <!-- Percentage progress ring card -->
    <div class="col-md-3">
        <div class="card-custom p-4 text-center h-100 d-flex flex-column justify-content-between" style="border-radius: var(--radius-md);">
            <div>
                <span class="d-block text-secondary small text-uppercase fw-semibold mb-1">Percentage</span>
                <span class="display-6 fw-bold text-primary" style="font-family: var(--font-display); font-size: 2.2rem;">
                    <fmt:formatNumber value="${requestScope.result.percentage}" maxFractionDigits="1" />%
                </span>
            </div>
            <div class="progress mt-3 bg-primary-light" style="height: 6px; border-radius: var(--radius-pill);">
                <div class="progress-bar bg-primary progress-bar-striped" style="width: ${requestScope.result.percentage}%"></div>
            </div>
        </div>
    </div>
    
    <!-- Marks Obtained Card -->
    <div class="col-md-3">
        <div class="card-custom p-4 text-center h-100" style="border-radius: var(--radius-md);">
            <span class="d-block text-secondary small text-uppercase fw-semibold mb-1">Score Obtained</span>
            <span class="display-6 fw-bold text-primary" style="font-family: var(--font-display); font-size: 2.2rem;">
                ${requestScope.result.score}
            </span>
            <span class="text-secondary small mt-2 d-block border-top border-color pt-2">Points Persisted</span>
        </div>
    </div>

    <!-- Correct Keys Sync Card -->
    <div class="col-md-3">
        <div class="card-custom p-4 text-center h-100" style="border-radius: var(--radius-md);">
            <span class="d-block text-secondary small text-uppercase fw-semibold mb-1">Correct Choices</span>
            <span class="display-6 fw-bold text-success" style="font-family: var(--font-display); font-size: 2.2rem;">
                ${requestScope.result.correctAnswers}
            </span>
            <span class="text-secondary small mt-2 d-block border-top border-color pt-2">out of ${requestScope.result.totalQuestions} Questions</span>
        </div>
    </div>

    <!-- Configured Passing Requirements boundary card -->
    <div class="col-md-3">
        <div class="card-custom p-4 text-center h-100" style="border-radius: var(--radius-md);">
            <span class="d-block text-secondary small text-uppercase fw-semibold mb-1">Required Limit</span>
            <span class="display-6 fw-bold text-warning" style="font-family: var(--font-display); font-size: 2.2rem;">
                ${requestScope.exam.passPercentage}%
            </span>
            <span class="text-secondary small mt-2 d-block border-top border-color pt-2">Boundary Target</span>
        </div>
    </div>
</div>

<!-- Detailed Question key Audit -->
<div class="row fade-in" style="animation-delay: 0.15s;">
    <div class="col-12">
        <div class="card-custom p-4" style="border-radius: var(--radius-lg);">
            <h4 class="fw-bold mb-4 d-flex align-items-center gap-2" style="font-family: var(--font-display);">
                <i class="bi bi-file-earmark-check text-primary"></i> Question & Option Key Audit
            </h4>
            
            <c:forEach var="q" items="${requestScope.questions}" varStatus="status">
                <c:set var="userSelOptId" value="${requestScope.userAnswers[q.id]}" />
                
                <div class="glass-panel p-4 mb-4" style="background-color: rgba(10, 15, 29, 0.25); border-radius: var(--radius-md); border-color: var(--border-color);">
                    <div class="d-flex justify-content-between align-items-center border-bottom border-color pb-3 mb-3 flex-wrap gap-2">
                        <span class="fw-bold text-secondary">Question ${status.index + 1}</span>
                        <div class="d-flex gap-2">
                            <!-- Selected answer status badge checks -->
                            <c:choose>
                                <c:when test="${empty userSelOptId}">
                                    <span class="badge bg-warning-light text-warning px-3 py-2 rounded-pill fw-semibold border border-warning" style="font-size: 0.75rem;">
                                        <i class="bi bi-slash-circle me-1"></i> No Response Selected
                                    </span>
                                </c:when>
                                <c:otherwise>
                                    <c:set var="isCorrect" value="false" />
                                    <c:forEach var="opt" items="${q.options}">
                                        <c:if test="${opt.id == userSelOptId && opt.isCorrect()}">
                                            <c:set var="isCorrect" value="true" />
                                        </c:if>
                                    </c:forEach>
                                    
                                    <c:choose>
                                        <c:when test="${isCorrect}">
                                            <span class="badge bg-success-light text-success px-3 py-2 rounded-pill fw-semibold border border-success" style="font-size: 0.75rem;">
                                                <i class="bi bi-check-circle me-1"></i> Correct (+${q.marks} Marks)
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-danger-light text-danger px-3 py-2 rounded-pill fw-semibold border border-danger" style="font-size: 0.75rem;">
                                                <i class="bi bi-x-circle me-1"></i> Incorrect (+0 Marks)
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>

                    <h5 class="fw-semibold text-primary mb-4" style="line-height: 1.6; font-size: 1.05rem; font-weight: 500;">${q.questionText}</h5>

                    <div class="row g-3">
                        <c:forEach var="opt" items="${q.options}">
                            <!-- Class allocations based on correct/incorrect choice audits -->
                            <c:choose>
                                <c:when test="${opt.isCorrect()}">
                                    <c:set var="cardClass" value="border-success text-success bg-success-light" />
                                </c:when>
                                <c:when test="${userSelOptId == opt.id && !opt.isCorrect()}">
                                    <c:set var="cardClass" value="border-danger text-danger bg-danger-light" />
                                </c:when>
                                <c:otherwise>
                                    <c:set var="cardClass" value="border-color text-secondary bg-primary-light" />
                                </c:otherwise>
                            </c:choose>

                            <div class="col-12">
                                <div class="p-3 border rounded-md d-flex align-items-center justify-content-between flex-wrap gap-2 ${cardClass}" style="border-radius: var(--radius-sm); border: 1px solid var(--border-color);">
                                    <div class="d-flex align-items-center">
                                        <span class="badge ${opt.isCorrect() ? 'bg-success text-white' : (userSelOptId == opt.id ? 'bg-danger text-white' : 'bg-secondary text-secondary')} rounded-circle me-3 fw-bold" 
                                              style="width: 28px; height: 28px; display: flex; align-items: center; justify-content: center; border: 1px solid var(--border-color); font-family: var(--font-display); font-size: 0.85rem;">
                                            ${opt.optionLetter}
                                        </span>
                                        <span class="fw-medium" style="font-size: 0.95rem;">${opt.optionText}</span>
                                    </div>
                                    
                                    <div class="d-flex gap-2">
                                        <c:if test="${opt.isCorrect()}">
                                            <span class="badge bg-success text-white px-2.5 py-1.5 small rounded fw-semibold" style="font-size: 0.7rem; letter-spacing: 0.05em;">
                                                <i class="bi bi-check-lg me-1"></i> CORRECT KEY
                                            </span>
                                        </c:if>
                                        <c:if test="${userSelOptId == opt.id}">
                                            <span class="badge ${opt.isCorrect() ? 'bg-primary' : 'bg-danger'} text-white px-2.5 py-1.5 small rounded fw-semibold" style="font-size: 0.7rem; letter-spacing: 0.05em;">
                                                <i class="bi bi-person-fill me-1"></i> YOUR CHOICE
                                            </span>
                                        </c:if>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </c:forEach>

            <div class="text-end mt-4">
                <a href="${pageContext.request.contextPath}/user/dashboard" class="btn btn-primary-custom px-4 py-2.5">
                    <i class="bi bi-grid-fill"></i> Back to Dashboard
                </a>
            </div>
        </div>
    </div>
</div>

<jsp:include page="../common/footer.jsp" />
