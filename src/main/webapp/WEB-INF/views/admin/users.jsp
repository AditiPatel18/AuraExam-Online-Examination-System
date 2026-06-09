<jsp:include page="./header.jsp">
    <jsp:param name="title" value="Manage Candidates" />
    <jsp:param name="activePage" value="users" />
</jsp:include>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!-- Top Header Row -->
<div class="row mb-4">
    <div class="col-12">
        <h2 class="fw-bold mb-1 text-primary" style="font-family: var(--font-display);">Candidate Account Register</h2>
        <p class="text-secondary mb-0 small">Audit registered student details, manage phone records, and remove candidate accounts.</p>
    </div>
    <div class="col-12 mt-3">
        <input type="text" id="searchInput" class="form-control form-control-custom w-50" placeholder="Search by name, email, or phone...">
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

<!-- Candidates List Card -->
<div class="row">
    <div class="col-12">
        <div class="card-custom p-4">
            <c:choose>
                <c:when test="${empty requestScope.users}">
                    <div class="text-center py-5">
                        <i class="bi bi-people text-muted fs-1 mb-3"></i>
                        <p class="text-secondary mb-0">No candidate accounts have registered in the database yet.</p>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="table-responsive">
                        <table class="table table-hover border-color align-middle">
                            <thead class="bg-primary-light text-secondary small">
                                <tr>
                                    <th scope="col" class="py-3">Candidate ID</th>
                                    <th scope="col">Full Name</th>
                                    <th scope="col">Enrollment No</th>
                                    <th scope="col">Department</th>
                                    <th scope="col">Email Address</th>
                                    <th scope="col">Phone Number</th>
                                    <th scope="col">Status</th>
                                    <th scope="col">Registered On</th>
                                    <th scope="col" class="text-end">Actions</th>
                                </tr>
                            </thead>
                            <tbody class="small">
                                <c:forEach var="user" items="${requestScope.users}">
                                    <tr>
                                        <td class="fw-semibold">#${user.id}</td>
                                        <td class="fw-bold text-primary py-3">
                                            <i class="bi bi-person-circle me-2 text-muted"></i>${user.name}
                                        </td>
                                        <td>${empty user.enrollmentNo ? 'N/A' : user.enrollmentNo}</td>
                                        <td>${empty user.department ? 'N/A' : user.department}</td>
                                        <td>${user.email}</td>
                                        <td>${user.phone}</td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${user.status == 'ACTIVE'}">
                                                    <span class="badge bg-success">ACTIVE</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge bg-danger">INACTIVE</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <fmt:formatDate value="${user.createdAt}" pattern="yyyy-MM-dd HH:mm" />
                                        </td>
                                        <td class="text-end">
                                            <div class="d-inline-flex gap-2 flex-wrap justify-content-end">
                                                <form action="${pageContext.request.contextPath}/admin/users/status" method="POST" class="d-inline">
                                                    <input type="hidden" name="userId" value="${user.id}">
                                                    <c:choose>
                                                        <c:when test="${user.status == 'ACTIVE'}">
                                                            <input type="hidden" name="status" value="INACTIVE">
                                                            <button type="submit" class="btn btn-outline-warning btn-sm rounded-pill px-3 fw-semibold">Deactivate</button>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <input type="hidden" name="status" value="ACTIVE">
                                                            <button type="submit" class="btn btn-outline-success btn-sm rounded-pill px-3 fw-semibold">Activate</button>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </form>

                                                <button type="button" class="btn btn-outline-secondary border-color text-primary btn-sm rounded-pill px-3 edit-user-btn" 
                                                        data-id="${user.id}"
                                                        data-name="${user.name}"
                                                        data-enrollment="${user.enrollmentNo}"
                                                        data-department="${user.department}"
                                                        data-email="${user.email}"
                                                        data-phone="${user.phone}"
                                                        data-bs-toggle="modal" 
                                                        data-bs-target="#editUserModal">
                                                    Edit <i class="bi bi-pencil-square ms-1"></i>
                                                </button>

                                                <form action="${pageContext.request.contextPath}/admin/users/delete" method="POST" onsubmit="return confirm('Are you sure you wish to delete this candidate? All their exam history, attempts, and scores will be permanently deleted!');" class="mb-0">
                                                    <input type="hidden" name="userId" value="${user.id}">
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

<!-- Modal: Edit User -->
<div class="modal fade" id="editUserModal" tabindex="-1" aria-labelledby="editUserModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content glass-panel" style="background-color: var(--bg-secondary); border-color: var(--border-color);">
            <form action="${pageContext.request.contextPath}/admin/users/edit" method="POST">
                <input type="hidden" name="userId" id="edit-id">
                
                <div class="modal-header border-bottom border-color p-4">
                    <h5 class="modal-title fw-bold" id="editUserModalLabel">Edit Candidate Details</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close" style="filter: invert(var(--theme-invert, 0));"></button>
                </div>
                <div class="modal-body p-4 text-secondary small">
                    <div class="mb-3">
                        <label for="edit-name" class="form-label fw-semibold">FULL NAME</label>
                        <input type="text" class="form-control form-control-custom" id="edit-name" name="fullName" required>
                    </div>
                    <div class="row">
                        <div class="col-6 mb-3">
                            <label for="edit-enrollment" class="form-label fw-semibold">ENROLLMENT NO</label>
                            <input type="text" class="form-control form-control-custom" id="edit-enrollment" name="enrollmentNo">
                        </div>
                        <div class="col-6 mb-3">
                            <label for="edit-department" class="form-label fw-semibold">DEPARTMENT</label>
                            <input type="text" class="form-control form-control-custom" id="edit-department" name="department">
                        </div>
                    </div>
                    <div class="mb-3">
                        <label for="edit-email" class="form-label fw-semibold">EMAIL ADDRESS</label>
                        <input type="email" class="form-control form-control-custom" id="edit-email" name="email" required>
                    </div>
                    <div class="mb-3">
                        <label for="edit-phone" class="form-label fw-semibold">PHONE NUMBER</label>
                        <input type="text" class="form-control form-control-custom" id="edit-phone" name="phone" required>
                    </div>
                    <hr class="border-color">
                    <div class="mb-3">
                        <label for="edit-password" class="form-label fw-semibold text-danger">RESET PASSWORD (Leave blank to keep unchanged)</label>
                        <input type="password" class="form-control form-control-custom" id="edit-password" name="password" placeholder="New Password">
                    </div>
                </div>
                <div class="modal-footer border-top border-color p-3">
                    <button type="button" class="btn btn-outline-secondary border-color text-primary px-3 rounded-pill" data-bs-dismiss="modal">Close</button>
                    <button type="submit" class="btn btn-primary-custom px-4 rounded-pill">Save Details</button>
                </div>
            </form>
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

        // Edit User Modal population
        const editButtons = document.querySelectorAll(".edit-user-btn");
        editButtons.forEach(btn => {
            btn.addEventListener("click", function() {
                document.getElementById("edit-id").value = this.dataset.id;
                document.getElementById("edit-name").value = this.dataset.name;
                if(document.getElementById("edit-enrollment")) document.getElementById("edit-enrollment").value = this.dataset.enrollment;
                if(document.getElementById("edit-department")) document.getElementById("edit-department").value = this.dataset.department;
                document.getElementById("edit-email").value = this.dataset.email;
                document.getElementById("edit-phone").value = this.dataset.phone;
                if(document.getElementById("edit-password")) document.getElementById("edit-password").value = ''; // Reset the password field
            });
        });
    });
</script>

<jsp:include page="./footer.jsp" />
