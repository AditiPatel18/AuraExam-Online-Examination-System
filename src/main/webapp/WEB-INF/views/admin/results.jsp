<jsp:include page="./header.jsp">
    <jsp:param name="title" value="Candidate Results Log" />
    <jsp:param name="activePage" value="results" />
</jsp:include>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!-- Top Header Row -->
<div class="row mb-4">
    <div class="col-12">
        <h2 class="fw-bold mb-1 text-primary" style="font-family: var(--font-display);">Candidate Assessment Records</h2>
        <p class="text-secondary mb-0 small">Audit candidate grades, track completion dates, and view comprehensive test score evaluations.</p>
    </div>
    <div class="col-12 mt-3 d-flex justify-content-between align-items-center">
        <input type="text" id="searchInput" class="form-control form-control-custom w-50" placeholder="Search by name, exam title...">
        <div class="dropdown">
            <button class="btn btn-outline-primary bg-white rounded-pill px-3 py-2 fw-semibold shadow-sm dropdown-toggle" type="button" id="exportDropdown" data-bs-toggle="dropdown" aria-expanded="false">
                <i class="bi bi-file-earmark-spreadsheet me-1"></i> Export Results
            </button>
            <ul class="dropdown-menu dropdown-menu-end shadow-sm" aria-labelledby="exportDropdown">
                <li><a class="dropdown-item" href="${pageContext.request.contextPath}/admin/results/export?format=csv"><i class="bi bi-filetype-csv me-2 text-primary"></i> CSV Format</a></li>
                <li><a class="dropdown-item" href="${pageContext.request.contextPath}/admin/results/export?format=excel"><i class="bi bi-filetype-xlsx me-2 text-success"></i> Excel Format</a></li>
                <li><a class="dropdown-item" href="${pageContext.request.contextPath}/admin/results/export?format=pdf"><i class="bi bi-filetype-pdf me-2 text-danger"></i> PDF Format</a></li>
            </ul>
        </div>
    </div>
</div>

<!-- Results Table Card -->
<div class="row">
    <div class="col-12">
        <div class="card-custom p-4">
            <c:choose>
                <c:when test="${empty requestScope.results}">
                    <div class="text-center py-5">
                        <i class="bi bi-clipboard-x text-muted fs-1 mb-3"></i>
                        <p class="text-secondary mb-0">No exam attempts have been submitted by candidates yet.</p>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="table-responsive">
                        <table class="table table-hover border-color align-middle">
                            <thead class="bg-primary-light text-secondary small">
                                <tr>
                                    <th scope="col" class="py-3">Candidate</th>
                                    <th scope="col">Exam Title</th>
                                    <th scope="col">Date Attempted</th>
                                    <th scope="col">Correct Answers</th>
                                    <th scope="col">Score</th>
                                    <th scope="col">Percentage</th>
                                    <th scope="col">Status</th>
                                    <th scope="col" class="text-end">Actions</th>
                                </tr>
                            </thead>
                            <tbody class="small">
                                <c:forEach var="res" items="${requestScope.results}">
                                    <tr>
                                        <td class="py-3">
                                            <strong class="text-primary d-block">${res.userName}</strong>
                                        </td>
                                        <td class="fw-semibold">${res.examTitle}</td>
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
                                        <td class="text-end">
                                            <form action="${pageContext.request.contextPath}/admin/results/recalculate" method="POST" class="d-inline">
                                                <input type="hidden" name="attemptId" value="${res.attemptId}">
                                                <button type="submit" class="btn btn-outline-secondary btn-sm rounded-pill px-3 fw-semibold">
                                                    <i class="bi bi-arrow-clockwise me-1"></i> Recalculate
                                                </button>
                                            </form>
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

<script>
    document.addEventListener("DOMContentLoaded", () => {
        // Search functionality
        const searchInput = document.getElementById("searchInput");
        if(searchInput) {
            searchInput.addEventListener("keyup", function() {
                const filter = this.value.toLowerCase();
                const rows = document.querySelectorAll("tbody tr");
                
                rows.forEach(row => {
                    const text = row.innerText.toLowerCase();
                    row.style.display = text.includes(filter) ? "" : "none";
                });
            });
        }
    });
</script>

<jsp:include page="./footer.jsp" />
