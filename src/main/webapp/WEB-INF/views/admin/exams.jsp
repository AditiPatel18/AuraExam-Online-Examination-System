<jsp:include page="./header.jsp">
    <jsp:param name="title" value="Manage Exams" />
    <jsp:param name="activePage" value="exams" />
</jsp:include>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!-- Top Header Row -->
<div class="row mb-4">
    <div class="col-12 d-flex justify-content-between align-items-center flex-wrap gap-3">
        <div>
            <h2 class="fw-bold mb-1 text-primary" style="font-family: var(--font-display);">Exam Course Management</h2>
            <p class="text-secondary mb-0 small">Create mock tests, configure passing boundaries, and add timed question portfolios.</p>
        </div>
        <button class="btn btn-primary-custom px-4" data-bs-toggle="modal" data-bs-target="#addExamModal">
            Create Exam Course <i class="bi bi-plus-circle ms-2"></i>
        </button>
    </div>
</div>

<!-- Alert Banner Boxes -->
<c:if test="${not empty sessionScope.successMessage}">
    <div class="alert alert-success d-flex align-items-center p-3 mb-4 small" role="alert">
        <i class="bi bi-check-circle-fill me-2 fs-5"></i>
        <div>${sessionScope.successMessage}</div>
    </div>
    <c:remove var="successMessage" scope="session" />
</c:if>

<c:if test="${not empty sessionScope.errorMessage}">
    <div class="alert alert-danger d-flex align-items-center p-3 mb-4 small" role="alert">
        <i class="bi bi-exclamation-triangle-fill me-2 fs-5"></i>
        <div>${sessionScope.errorMessage}</div>
    </div>
    <c:remove var="errorMessage" scope="session" />
</c:if>

<!-- Exams Table Card -->
<div class="row">
    <div class="col-12">
        <div class="card-custom p-4">
            <c:choose>
                <c:when test="${empty requestScope.exams}">
                    <div class="text-center py-5">
                        <i class="bi bi-clipboard-x text-muted fs-1 mb-3"></i>
                        <p class="text-secondary">No exam modules exist yet. Click "Create Exam Course" to add one!</p>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="table-responsive">
                        <table class="table table-hover border-color align-middle">
                            <thead class="bg-primary-light text-secondary small">
                                <tr>
                                    <th scope="col" class="py-3">Exam ID</th>
                                    <th scope="col">Exam Title</th>
                                    <th scope="col">Schedule Window</th>
                                    <th scope="col">Duration</th>
                                    <th scope="col">Passing Score</th>
                                    <th scope="col">Status</th>
                                    <th scope="col" class="text-end">Actions</th>
                                </tr>
                            </thead>
                            <tbody class="small">
                                <c:forEach var="exam" items="${requestScope.exams}">
                                    <tr>
                                        <td class="fw-semibold">#${exam.id}</td>
                                        <td class="fw-bold text-primary">${exam.title}</td>
                                        <td class="text-muted small">
                                            <c:if test="${not empty exam.startTime}">
                                                From: <fmt:formatDate value="${exam.startTime}" pattern="MMM dd, yyyy HH:mm"/><br/>
                                            </c:if>
                                            <c:if test="${not empty exam.endTime}">
                                                To: <fmt:formatDate value="${exam.endTime}" pattern="MMM dd, yyyy HH:mm"/>
                                            </c:if>
                                            <c:if test="${empty exam.startTime and empty exam.endTime}">
                                                Always Open
                                            </c:if>
                                        </td>
                                        <td>
                                            <span class="badge bg-primary-light text-primary px-3 py-2 rounded-pill fw-semibold">
                                                <i class="bi bi-clock me-1"></i> ${exam.durationMinutes} Minutes
                                            </span>
                                        </td>
                                        <td class="fw-bold">${exam.passPercentage}%</td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${exam.status == 'ACTIVE'}">
                                                    <span class="badge bg-success">ACTIVE</span>
                                                </c:when>
                                                <c:when test="${exam.status == 'UPCOMING'}">
                                                    <span class="badge bg-info text-white">UPCOMING</span>
                                                </c:when>
                                                <c:when test="${exam.status == 'COMPLETED'}">
                                                    <span class="badge bg-secondary">COMPLETED</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge bg-danger">DISABLED</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="text-end">
                                            <div class="d-inline-flex gap-2 flex-wrap justify-content-end">
                                                <!-- Status Toggle -->
                                                <form action="${pageContext.request.contextPath}/admin/exams/status" method="POST" class="d-inline">
                                                    <input type="hidden" name="examId" value="${exam.id}">
                                                    <c:choose>
                                                        <c:when test="${exam.status == 'DISABLED'}">
                                                            <input type="hidden" name="status" value="ACTIVE">
                                                            <button type="submit" class="btn btn-outline-success btn-sm rounded-pill px-3 fw-semibold">Enable</button>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <input type="hidden" name="status" value="DISABLED">
                                                            <button type="submit" class="btn btn-outline-danger btn-sm rounded-pill px-3 fw-semibold">Disable</button>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </form>
                                                <!-- Clone Exam -->
                                                <form action="${pageContext.request.contextPath}/admin/exams/clone" method="POST" class="d-inline">
                                                    <input type="hidden" name="examId" value="${exam.id}">
                                                    <button type="submit" class="btn btn-outline-info btn-sm rounded-pill px-3 fw-semibold">Clone</button>
                                                </form>
                                                
                                                <!-- Manage MCQ button -->
                                                <a href="${pageContext.request.contextPath}/admin/questions?examId=${exam.id}" class="btn btn-outline-primary btn-sm rounded-pill px-3 fw-semibold">
                                                    Manage MCQs <i class="bi bi-question-circle ms-1"></i>
                                                </a>
                                                
                                                <!-- Edit Exam trigger button -->
                                                <fmt:formatDate value="${exam.startTime}" pattern="yyyy-MM-dd'T'HH:mm" var="fmtStart" />
                                                <fmt:formatDate value="${exam.endTime}" pattern="yyyy-MM-dd'T'HH:mm" var="fmtEnd" />
                                                <button type="button" class="btn btn-outline-secondary border-color text-primary btn-sm rounded-pill px-3 edit-exam-btn" 
                                                        data-id="${exam.id}"
                                                        data-title="${exam.title}"
                                                        data-description="${exam.description}"
                                                        data-duration="${exam.durationMinutes}"
                                                        data-pass="${exam.passPercentage}"
                                                        data-subject="${exam.subject}"
                                                        data-total="${exam.totalMarks}"
                                                        data-passing="${exam.passingMarks}"
                                                        data-instructions="${exam.instructions}"
                                                        data-start="${fmtStart}"
                                                        data-end="${fmtEnd}"
                                                        data-bs-toggle="modal" 
                                                        data-bs-target="#editExamModal">
                                                    Edit <i class="bi bi-pencil-square ms-1"></i>
                                                </button>

                                                <!-- Delete button -->
                                                <form action="${pageContext.request.contextPath}/admin/exams/delete" method="POST" onsubmit="return confirm('Are you sure you wish to delete this exam module? All associated questions, attempts, and results will be permanently removed!');">
                                                    <input type="hidden" name="examId" value="${exam.id}">
                                                    <button type="submit" class="btn btn-outline-danger btn-sm rounded-pill px-3">
                                                        Delete <i class="bi bi-trash3 ms-1"></i>
                                                    </button>
                                                </form>
                                            </div>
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

<!-- Modal 1: Add Exam -->
<div class="modal fade" id="addExamModal" tabindex="-1" aria-labelledby="addExamModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content glass-panel" style="background-color: var(--bg-secondary); border-color: var(--border-color);">
            <form action="${pageContext.request.contextPath}/admin/exams/add" method="POST">
                <div class="modal-header border-bottom border-color p-4">
                    <h5 class="modal-title fw-bold" id="addExamModalLabel">Create Exam Course</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close" style="filter: invert(var(--theme-invert, 0));"></button>
                </div>
                <div class="modal-body p-4 text-secondary small">
                    <div class="mb-3">
                        <label for="add-title" class="form-label fw-semibold">EXAM TITLE</label>
                        <input type="text" class="form-control form-control-custom" id="add-title" name="title" placeholder="e.g. Java Fundamentals Quiz" required>
                    </div>
                    <div class="mb-3">
                        <label for="add-description" class="form-label fw-semibold">DESCRIPTION</label>
                        <textarea class="form-control form-control-custom" id="add-description" name="description" rows="3" placeholder="Enter details about this exam..."></textarea>
                    </div>
                    <div class="mb-3">
                        <label for="add-subject" class="form-label fw-semibold">SUBJECT / CATEGORY</label>
                        <input type="text" class="form-control form-control-custom" id="add-subject" name="subject" placeholder="e.g. Computer Science">
                    </div>
                    <div class="row">
                        <div class="col-4 mb-3">
                            <label for="add-duration" class="form-label fw-semibold">DURATION (MINUTES)</label>
                            <input type="number" class="form-control form-control-custom" id="add-duration" name="durationMinutes" min="1" max="600" placeholder="e.g. 30" required>
                        </div>
                        <div class="col-4 mb-3">
                            <label for="add-total" class="form-label fw-semibold">TOTAL MARKS</label>
                            <input type="number" class="form-control form-control-custom" id="add-total" name="totalMarks" min="1" placeholder="100">
                        </div>
                        <div class="col-4 mb-3">
                            <label for="add-passing" class="form-label fw-semibold">PASSING MARKS</label>
                            <input type="number" class="form-control form-control-custom" id="add-passing" name="passingMarks" min="1" placeholder="40">
                        </div>
                    </div>
                    <div class="mb-3">
                        <label for="add-pass" class="form-label fw-semibold">PASS PERCENTAGE (%)</label>
                        <input type="number" class="form-control form-control-custom" id="add-pass" name="passPercentage" min="1" max="100" placeholder="e.g. 50" required>
                    </div>
                    <div class="mb-3">
                        <label for="add-instructions" class="form-label fw-semibold">EXAM INSTRUCTIONS</label>
                        <textarea class="form-control form-control-custom" id="add-instructions" name="instructions" rows="2" placeholder="Instructions for students..."></textarea>
                    </div>
                    <div class="row">
                        <div class="col-6 mb-3">
                            <label for="add-start" class="form-label fw-semibold">START TIME (Optional)</label>
                            <input type="datetime-local" class="form-control form-control-custom" id="add-start" name="startTime">
                        </div>
                        <div class="col-6 mb-3">
                            <label for="add-end" class="form-label fw-semibold">END TIME (Optional)</label>
                            <input type="datetime-local" class="form-control form-control-custom" id="add-end" name="endTime">
                        </div>
                    </div>
                </div>
                <div class="modal-footer border-top border-color p-3">
                    <button type="button" class="btn btn-outline-secondary border-color text-primary px-3 rounded-pill" data-bs-dismiss="modal">Close</button>
                    <button type="submit" class="btn btn-primary-custom px-4 rounded-pill">Create Assessment</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Modal 2: Edit Exam -->
<div class="modal fade" id="editExamModal" tabindex="-1" aria-labelledby="editExamModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content glass-panel" style="background-color: var(--bg-secondary); border-color: var(--border-color);">
            <form action="${pageContext.request.contextPath}/admin/exams/edit" method="POST">
                <input type="hidden" name="examId" id="edit-id">
                
                <div class="modal-header border-bottom border-color p-4">
                    <h5 class="modal-title fw-bold" id="editExamModalLabel">Edit Exam Configuration</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close" style="filter: invert(var(--theme-invert, 0));"></button>
                </div>
                <div class="modal-body p-4 text-secondary small">
                    <div class="mb-3">
                        <label for="edit-title" class="form-label fw-semibold">EXAM TITLE</label>
                        <input type="text" class="form-control form-control-custom" id="edit-title" name="title" required>
                    </div>
                    <div class="mb-3">
                        <label for="edit-description" class="form-label fw-semibold">DESCRIPTION</label>
                        <textarea class="form-control form-control-custom" id="edit-description" name="description" rows="3"></textarea>
                    </div>
                    <div class="mb-3">
                        <label for="edit-subject" class="form-label fw-semibold">SUBJECT / CATEGORY</label>
                        <input type="text" class="form-control form-control-custom" id="edit-subject" name="subject">
                    </div>
                    <div class="row">
                        <div class="col-4 mb-3">
                            <label for="edit-duration" class="form-label fw-semibold">DURATION (MINUTES)</label>
                            <input type="number" class="form-control form-control-custom" id="edit-duration" name="durationMinutes" min="1" max="600" required>
                        </div>
                        <div class="col-4 mb-3">
                            <label for="edit-total" class="form-label fw-semibold">TOTAL MARKS</label>
                            <input type="number" class="form-control form-control-custom" id="edit-total" name="totalMarks" min="1">
                        </div>
                        <div class="col-4 mb-3">
                            <label for="edit-passing" class="form-label fw-semibold">PASSING MARKS</label>
                            <input type="number" class="form-control form-control-custom" id="edit-passing" name="passingMarks" min="1">
                        </div>
                    </div>
                    <div class="mb-3">
                        <label for="edit-pass" class="form-label fw-semibold">PASS PERCENTAGE (%)</label>
                        <input type="number" class="form-control form-control-custom" id="edit-pass" name="passPercentage" min="1" max="100" required>
                    </div>
                    <div class="mb-3">
                        <label for="edit-instructions" class="form-label fw-semibold">EXAM INSTRUCTIONS</label>
                        <textarea class="form-control form-control-custom" id="edit-instructions" name="instructions" rows="2"></textarea>
                    </div>
                    <div class="row">
                        <div class="col-6 mb-3">
                            <label for="edit-start" class="form-label fw-semibold">START TIME (Optional)</label>
                            <input type="datetime-local" class="form-control form-control-custom" id="edit-start" name="startTime">
                        </div>
                        <div class="col-6 mb-3">
                            <label for="edit-end" class="form-label fw-semibold">END TIME (Optional)</label>
                            <input type="datetime-local" class="form-control form-control-custom" id="edit-end" name="endTime">
                        </div>
                    </div>
                </div>
                <div class="modal-footer border-top border-color p-3">
                    <button type="button" class="btn btn-outline-secondary border-color text-primary px-3 rounded-pill" data-bs-dismiss="modal">Close</button>
                    <button type="submit" class="btn btn-primary-custom px-4 rounded-pill">Save Configurations</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    // Edit Exam dynamic bindings
    document.addEventListener("DOMContentLoaded", () => {
        const editButtons = document.querySelectorAll(".edit-exam-btn");
        
        editButtons.forEach(btn => {
            btn.addEventListener("click", function() {
                const id = this.dataset.id;
                const title = this.dataset.title;
                const desc = this.dataset.description;
                const subject = this.dataset.subject;
                const duration = this.dataset.duration;
                const total = this.dataset.total;
                const passing = this.dataset.passing;
                const pass = this.dataset.pass;
                const instructions = this.dataset.instructions;
                const start = this.dataset.start;
                const end = this.dataset.end;

                document.getElementById("edit-id").value = id;
                document.getElementById("edit-title").value = title;
                document.getElementById("edit-description").value = desc;
                if(document.getElementById("edit-subject")) document.getElementById("edit-subject").value = subject;
                document.getElementById("edit-duration").value = duration;
                if(document.getElementById("edit-total")) document.getElementById("edit-total").value = total;
                if(document.getElementById("edit-passing")) document.getElementById("edit-passing").value = passing;
                document.getElementById("edit-pass").value = parseFloat(pass);
                if(document.getElementById("edit-instructions")) document.getElementById("edit-instructions").value = instructions;
                document.getElementById("edit-start").value = start;
                document.getElementById("edit-end").value = end;
            });
        });
    });
</script>

<jsp:include page="./footer.jsp" />
