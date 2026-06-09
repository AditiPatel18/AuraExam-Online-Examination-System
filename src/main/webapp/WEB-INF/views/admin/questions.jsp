<jsp:include page="./header.jsp">
    <jsp:param name="title" value="Manage Questions" />
    <jsp:param name="activePage" value="exams" />
</jsp:include>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!-- Header row with contextual back triggers -->
<div class="row mb-4">
    <div class="col-12 d-flex justify-content-between align-items-center flex-wrap gap-3">
        <div>
            <a href="${pageContext.request.contextPath}/admin/exams" class="btn btn-outline-secondary border-color text-primary btn-sm rounded-pill px-3 mb-2 small fw-semibold">
                <i class="bi bi-arrow-left me-1"></i> Back to Exams
            </a>
            <h2 class="fw-bold mb-1 text-primary" style="font-family: var(--font-display);">Question Bank: ${requestScope.exam.title}</h2>
            <p class="text-secondary mb-0 small">Add questions, establish individual marks, configure options, and map the correct keys.</p>
        </div>
        <div>
            <button class="btn btn-outline-primary px-3 me-2" data-bs-toggle="modal" data-bs-target="#uploadCsvModal">
                Bulk Upload CSV <i class="bi bi-cloud-upload ms-1"></i>
            </button>
            <button class="btn btn-primary-custom px-4" data-bs-toggle="modal" data-bs-target="#addQuestionModal">
                Add New Question <i class="bi bg-primary text-white bi-plus-circle ms-2"></i>
            </button>
        </div>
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

<!-- Questions Loop List -->
<div class="row">
    <div class="col-12">
        <div class="card-custom p-4">
            <c:choose>
                <c:when test="${empty requestScope.questions}">
                    <div class="text-center py-5">
                        <i class="bi bi-inboxes text-muted fs-1 mb-3"></i>
                        <p class="text-secondary">No questions exist in this exam course database yet. Click "Add New Question" to begin!</p>
                    </div>
                </c:when>
                <c:otherwise>
                    <c:forEach var="q" items="${requestScope.questions}" varStatus="status">
                        <!-- Single Question Card row -->
                        <div class="glass-panel p-4 mb-4" style="background-color: var(--bg-primary);">
                            <div class="d-flex justify-content-between align-items-center border-bottom border-color pb-3 mb-3 flex-wrap gap-2">
                                <span class="badge bg-primary-light text-primary px-3 py-2 rounded-pill fw-bold">
                                    Question #${status.index + 1}
                                </span>
                                
                                <div class="d-flex align-items-center gap-3">
                                    <span class="text-secondary small fw-semibold"><i class="bi bi-award-fill me-1 text-primary"></i> ${q.marks} Marks</span>
                                    
                                    <!-- Options mapping to fetch option letters and texts easily in edit trigger -->
                                    <c:set var="opA" value="" />
                                    <c:set var="opB" value="" />
                                    <c:set var="opC" value="" />
                                    <c:set var="opD" value="" />
                                    <c:set var="correctLetter" value="A" />
                                    
                                    <c:forEach var="opt" items="${q.options}">
                                        <c:if test="${opt.optionLetter == 'A'}"><c:set var="opA" value="${opt.optionText}" /></c:if>
                                        <c:if test="${opt.optionLetter == 'B'}"><c:set var="opB" value="${opt.optionText}" /></c:if>
                                        <c:if test="${opt.optionLetter == 'C'}"><c:set var="opC" value="${opt.optionText}" /></c:if>
                                        <c:if test="${opt.optionLetter == 'D'}"><c:set var="opD" value="${opt.optionText}" /></c:if>
                                        <c:if test="${opt.isCorrect()}"><c:set var="correctLetter" value="${opt.optionLetter}" /></c:if>
                                    </c:forEach>

                                    <!-- Edit Trigger Button -->
                                    <button class="btn btn-outline-secondary border-color text-primary btn-sm rounded-pill px-3 edit-q-btn"
                                            data-id="${q.id}"
                                            data-exam-id="${requestScope.exam.id}"
                                            data-text="${q.questionText}"
                                            data-marks="${q.marks}"
                                            data-op-a="${opA}"
                                            data-op-b="${opB}"
                                            data-op-c="${opC}"
                                            data-op-d="${opD}"
                                            data-correct="${correctLetter}"
                                            data-bs-toggle="modal"
                                            data-bs-target="#editQuestionModal">
                                        Edit <i class="bi bi-pencil-square ms-1"></i>
                                    </button>

                                    <!-- Delete Trigger Button -->
                                    <form action="${pageContext.request.contextPath}/admin/questions/delete" method="POST" onsubmit="return confirm('Are you sure you wish to delete this question? This action is permanent.');" class="mb-0">
                                        <input type="hidden" name="examId" value="${requestScope.exam.id}">
                                        <input type="hidden" name="questionId" value="${q.id}">
                                        <button type="submit" class="btn btn-outline-danger btn-sm rounded-pill px-3">
                                            Delete <i class="bi bi-trash3 ms-1"></i>
                                        </button>
                                    </form>
                                </div>
                            </div>

                            <h5 class="fw-semibold text-primary mb-3 lh-base">${q.questionText}</h5>

                            <!-- Display Options list -->
                            <div class="row g-2">
                                <c:forEach var="opt" items="${q.options}">
                                    <div class="col-md-6">
                                        <div class="p-3 border rounded-md d-flex align-items-center justify-content-between ${opt.isCorrect() ? 'border-success text-success bg-success-light' : 'border-color text-secondary bg-secondary'}">
                                            <div class="d-flex align-items-center">
                                                <span class="badge ${opt.isCorrect() ? 'bg-success text-white' : 'bg-primary-light text-secondary'} rounded-circle me-3 fw-bold" style="width: 26px; height: 26px; display: flex; align-items: center; justify-content: center;">
                                                    ${opt.optionLetter}
                                                </span>
                                                <span>${opt.optionText}</span>
                                            </div>
                                            <c:if test="${opt.isCorrect()}">
                                                <span class="badge bg-success text-white px-2 py-1 small rounded"><i class="bi bi-check-lg me-1"></i> Correct Key</span>
                                            </c:if>
                                        </div>
                                    </div>
                                </c:forEach>
                            </div>
                        </div>
                    </c:forEach>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<!-- Modal 1: Add Question -->
<div class="modal fade" id="addQuestionModal" tabindex="-1" aria-labelledby="addQuestionModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-lg">
        <div class="modal-content glass-panel" style="background-color: var(--bg-secondary); border-color: var(--border-color);">
            <form action="${pageContext.request.contextPath}/admin/questions/add" method="POST">
                <input type="hidden" name="examId" value="${requestScope.exam.id}">
                
                <div class="modal-header border-bottom border-color p-4">
                    <h5 class="modal-title fw-bold" id="addQuestionModalLabel">Add New Question</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close" style="filter: invert(var(--theme-invert, 0));"></button>
                </div>
                <div class="modal-body p-4 text-secondary small">
                    <div class="mb-3">
                        <label for="add-qtext" class="form-label fw-semibold">QUESTION TEXT</label>
                        <textarea class="form-control form-control-custom" id="add-qtext" name="questionText" rows="3" placeholder="Enter question description..." required></textarea>
                    </div>

                    <div class="mb-4" style="max-width: 240px;">
                        <label for="add-marks" class="form-label fw-semibold">MARKS FOR QUESTION</label>
                        <input type="number" class="form-control form-control-custom" id="add-marks" name="marks" min="1" max="100" value="2" required>
                    </div>

                    <h6 class="fw-bold text-primary mb-3">MULTIPLE-CHOICE OPTIONS (MCQ)</h6>
                    
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label for="add-opa" class="form-label fw-semibold">OPTION A</label>
                            <input type="text" class="form-control form-control-custom" id="add-opa" name="optionA" placeholder="Enter option text..." required>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label for="add-opb" class="form-label fw-semibold">OPTION B</label>
                            <input type="text" class="form-control form-control-custom" id="add-opb" name="optionB" placeholder="Enter option text..." required>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label for="add-opc" class="form-label fw-semibold">OPTION C</label>
                            <input type="text" class="form-control form-control-custom" id="add-opc" name="optionC" placeholder="Enter option text..." required>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label for="add-opd" class="form-label fw-semibold">OPTION D</label>
                            <input type="text" class="form-control form-control-custom" id="add-opd" name="optionD" placeholder="Enter option text..." required>
                        </div>
                    </div>

                    <div class="mb-3 mt-2" style="max-width: 280px;">
                        <label for="add-correct" class="form-label fw-semibold text-success">SPECIFY CORRECT ANSWER KEY</label>
                        <select class="form-select form-control-custom" id="add-correct" name="correctOption" required>
                            <option value="A">Option A</option>
                            <option value="B">Option B</option>
                            <option value="C">Option C</option>
                            <option value="D">Option D</option>
                        </select>
                    </div>
                </div>
                <div class="modal-footer border-top border-color p-3">
                    <button type="button" class="btn btn-outline-secondary border-color text-primary px-3 rounded-pill" data-bs-dismiss="modal">Close</button>
                    <button type="submit" class="btn btn-primary-custom px-4 rounded-pill">Create MCQ Question</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Modal 2: Edit Question -->
<div class="modal fade" id="editQuestionModal" tabindex="-1" aria-labelledby="editQuestionModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-lg">
        <div class="modal-content glass-panel" style="background-color: var(--bg-secondary); border-color: var(--border-color);">
            <form action="${pageContext.request.contextPath}/admin/questions/edit" method="POST">
                <input type="hidden" name="examId" value="${requestScope.exam.id}">
                <input type="hidden" name="questionId" id="edit-qid">
                
                <div class="modal-header border-bottom border-color p-4">
                    <h5 class="modal-title fw-bold" id="editQuestionModalLabel">Edit Question Configuration</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close" style="filter: invert(var(--theme-invert, 0));"></button>
                </div>
                <div class="modal-body p-4 text-secondary small">
                    <div class="mb-3">
                        <label for="edit-qtext" class="form-label fw-semibold">QUESTION TEXT</label>
                        <textarea class="form-control form-control-custom" id="edit-qtext" name="questionText" rows="3" required></textarea>
                    </div>

                    <div class="mb-4" style="max-width: 240px;">
                        <label for="edit-marks" class="form-label fw-semibold">MARKS FOR QUESTION</label>
                        <input type="number" class="form-control form-control-custom" id="edit-marks" name="marks" min="1" max="100" required>
                    </div>

                    <h6 class="fw-bold text-primary mb-3">MULTIPLE-CHOICE OPTIONS (MCQ)</h6>
                    
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label for="edit-opa" class="form-label fw-semibold">OPTION A</label>
                            <input type="text" class="form-control form-control-custom" id="edit-opa" name="optionA" required>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label for="edit-opb" class="form-label fw-semibold">OPTION B</label>
                            <input type="text" class="form-control form-control-custom" id="edit-opb" name="optionB" required>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label for="edit-opc" class="form-label fw-semibold">OPTION C</label>
                            <input type="text" class="form-control form-control-custom" id="edit-opc" name="optionC" required>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label for="edit-opd" class="form-label fw-semibold">OPTION D</label>
                            <input type="text" class="form-control form-control-custom" id="edit-opd" name="optionD" required>
                        </div>
                    </div>

                    <div class="mb-3 mt-2" style="max-width: 280px;">
                        <label for="edit-correct" class="form-label fw-semibold text-success">SPECIFY CORRECT ANSWER KEY</label>
                        <select class="form-select form-control-custom" id="edit-correct" name="correctOption" required>
                            <option value="A">Option A</option>
                            <option value="B">Option B</option>
                            <option value="C">Option C</option>
                            <option value="D">Option D</option>
                        </select>
                    </div>
                </div>
                <div class="modal-footer border-top border-color p-3">
                    <button type="button" class="btn btn-outline-secondary border-color text-primary px-3 rounded-pill" data-bs-dismiss="modal">Close</button>
                    <button type="submit" class="btn btn-primary-custom px-4 rounded-pill">Save MCQ Question</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Modal 3: Upload CSV -->
<div class="modal fade" id="uploadCsvModal" tabindex="-1" aria-labelledby="uploadCsvModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content glass-panel" style="background-color: var(--bg-secondary); border-color: var(--border-color);">
            <form action="${pageContext.request.contextPath}/admin/questions/upload" method="POST" enctype="multipart/form-data">
                <input type="hidden" name="examId" value="${requestScope.exam.id}">
                
                <div class="modal-header border-bottom border-color p-4">
                    <h5 class="modal-title fw-bold" id="uploadCsvModalLabel">Bulk Upload Questions</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close" style="filter: invert(var(--theme-invert, 0));"></button>
                </div>
                <div class="modal-body p-4 text-secondary small">
                    <div class="mb-3">
                        <label for="csvFile" class="form-label fw-semibold">Select CSV File</label>
                        <input class="form-control form-control-custom" type="file" id="csvFile" name="csvFile" accept=".csv" required>
                        <div class="form-text mt-2">Format: QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption (A/B/C/D), Marks</div>
                    </div>
                </div>
                <div class="modal-footer border-top border-color p-3">
                    <button type="button" class="btn btn-outline-secondary border-color text-primary px-3 rounded-pill" data-bs-dismiss="modal">Close</button>
                    <button type="submit" class="btn btn-primary-custom px-4 rounded-pill">Upload</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    // Edit Question dynamic attributes extraction
    document.addEventListener("DOMContentLoaded", () => {
        const editButtons = document.querySelectorAll(".edit-q-btn");
        
        editButtons.forEach(btn => {
            btn.addEventListener("click", function() {
                const qid = this.dataset.id;
                const text = this.dataset.text;
                const marks = this.dataset.marks;
                const opa = this.dataset.opA;
                const opb = this.dataset.opB;
                const opc = this.dataset.opC;
                const opd = this.dataset.opD;
                const correct = this.dataset.correct;

                document.getElementById("edit-qid").value = qid;
                document.getElementById("edit-qtext").value = text;
                document.getElementById("edit-marks").value = marks;
                document.getElementById("edit-opa").value = opa;
                document.getElementById("edit-opb").value = opb;
                document.getElementById("edit-opc").value = opc;
                document.getElementById("edit-opd").value = opd;
                
                const selectElement = document.getElementById("edit-correct");
                selectElement.value = correct;
            });
        });
    });
</script>

<jsp:include page="./footer.jsp" />
