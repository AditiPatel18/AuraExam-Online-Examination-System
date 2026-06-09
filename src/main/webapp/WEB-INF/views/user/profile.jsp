<jsp:include page="../common/header.jsp">
    <jsp:param name="title" value="My Profile" />
    <jsp:param name="activePage" value="profile" />
</jsp:include>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<div class="row g-4 fade-in">
    <!-- Quick Profile Details Summary Card -->
    <div class="col-lg-4">
        <div class="card-custom p-4 text-center h-100 position-relative overflow-hidden" 
             style="background: radial-gradient(circle at bottom left, rgba(99, 102, 241, 0.08) 0%, transparent 60%); border-radius: var(--radius-lg);">
            <div class="py-4">
                <div class="badge bg-primary-light text-primary p-3 rounded-circle mb-3 border border-color fs-2">
                    <i class="bi bi-person-badge-fill"></i>
                </div>
                <h4 class="fw-bold mt-2" style="font-family: var(--font-display);">${sessionScope.user.name}</h4>
                <p class="text-secondary small mb-4">${sessionScope.user.email}</p>
                <div class="badge badge-verified px-3 py-2 rounded-pill fw-semibold mb-2">
                    <i class="bi bi-telephone-fill me-1"></i> ${sessionScope.user.phone}
                </div>
            </div>
            
            <div class="border-top border-color pt-4 mt-2">
                <span class="d-block text-secondary small">Registered Since</span>
                <strong class="text-primary small">${sessionScope.user.createdAt}</strong>
            </div>
        </div>
    </div>

    <!-- Edit Forms Container -->
    <div class="col-lg-8">
        <div class="card-custom p-4 h-100" style="border-radius: var(--radius-lg);">
            
            <!-- Tab Navigation Headers -->
            <ul class="nav nav-pills mb-4 border border-color p-1 bg-primary-light rounded-md" id="profileTabs" role="tablist" style="border-radius: var(--radius-md);">
                <li class="nav-item w-50" role="presentation">
                    <button class="nav-link active w-100 py-3 fw-semibold border-0" id="update-details-tab" data-bs-toggle="tab" data-bs-target="#update-details" type="button" role="tab" aria-controls="update-details" aria-selected="true" style="border-radius: var(--radius-sm);">
                        <i class="bi bi-pencil-square me-2"></i>Edit Information
                    </button>
                </li>
                <li class="nav-item w-50" role="presentation">
                    <button class="nav-link w-100 py-3 fw-semibold border-0" id="change-pass-tab" data-bs-toggle="tab" data-bs-target="#change-pass" type="button" role="tab" aria-controls="change-pass" aria-selected="false" style="border-radius: var(--radius-sm);">
                        <i class="bi bi-key-fill me-2"></i>Change Password
                    </button>
                </li>
            </ul>

            <!-- Messages Alert -->
            <c:if test="${not empty sessionScope.errorMessage}">
                <div class="alert alert-danger d-flex align-items-center p-3 mb-4 small" role="alert" style="border-radius: var(--radius-sm);">
                    <i class="bi bi-exclamation-triangle-fill me-2 fs-5"></i>
                    <div>${sessionScope.errorMessage}</div>
                </div>
                <c:remove var="errorMessage" scope="session" />
            </c:if>

            <c:if test="${not empty sessionScope.successMessage}">
                <div class="alert alert-success d-flex align-items-center p-3 mb-4 small" role="alert" style="border-radius: var(--radius-sm);">
                    <i class="bi bi-check-circle-fill me-2 fs-5"></i>
                    <div>${sessionScope.successMessage}</div>
                </div>
                <c:remove var="successMessage" scope="session" />
            </c:if>

            <!-- Dynamic JS Alert Container -->
            <div id="profile-js-alert" class="alert alert-danger d-none align-items-center p-3 mb-4 small" role="alert" style="border-radius: var(--radius-sm);">
                <i class="bi bi-exclamation-triangle-fill me-2 fs-5"></i>
                <div id="profile-js-alert-content"></div>
            </div>

            <!-- Tab Contents -->
            <div class="tab-content" id="profileTabsContent">
                
                <!-- Tab 1: Edit Details -->
                <div class="tab-pane fade show active" id="update-details" role="tabpanel" aria-labelledby="update-details-tab">
                    <form action="${pageContext.request.contextPath}/user/profile/update" method="POST" id="detailsForm" autocomplete="off">
                        <div class="mb-3">
                            <label for="name" class="form-label text-secondary small fw-semibold">FULL NAME</label>
                            <input type="text" class="form-control form-control-custom" id="name" name="name" value="${sessionScope.user.name}" required autocomplete="off">
                        </div>
                        
                        <div class="mb-3">
                            <label for="email" class="form-label text-secondary small fw-semibold">EMAIL ADDRESS</label>
                            <input type="email" class="form-control form-control-custom" id="email" name="email" value="${sessionScope.user.email}" required autocomplete="off">
                        </div>

                        <div class="mb-4">
                            <label for="phone" class="form-label text-secondary small fw-semibold">PHONE NUMBER</label>
                            <input type="tel" class="form-control form-control-custom" id="phone" name="phone" value="${sessionScope.user.phone}" required autocomplete="off">
                        </div>

                        <button type="submit" class="btn btn-primary-custom w-100 py-3">
                            Save Changes <i class="bi bi-save2"></i>
                        </button>
                    </form>
                </div>

                <!-- Tab 2: Change Password -->
                <div class="tab-pane fade" id="change-pass" role="tabpanel" aria-labelledby="change-pass-tab">
                    <form action="${pageContext.request.contextPath}/user/profile/password" method="POST" id="passwordForm" autocomplete="off">
                        <div class="mb-3">
                            <label for="oldPassword" class="form-label text-secondary small fw-semibold">CURRENT PASSWORD</label>
                            <input type="password" class="form-control form-control-custom" id="oldPassword" name="oldPassword" placeholder="Enter current password" required autocomplete="off">
                        </div>

                        <div class="mb-3">
                            <label for="newPassword" class="form-label text-secondary small fw-semibold">NEW PASSWORD</label>
                            <input type="password" class="form-control form-control-custom" id="newPassword" name="newPassword" placeholder="Enter new password" required autocomplete="off">
                            <!-- Strength Indicator Bar -->
                            <div class="strength-bar-container">
                                <div id="profile-strength-bar" class="strength-bar"></div>
                            </div>
                            <div id="profile-strength-label" class="form-text small text-muted mt-1">At least 6 characters (both letters and numbers).</div>
                        </div>

                        <div class="mb-4">
                            <label for="confirmNewPassword" class="form-label text-secondary small fw-semibold">CONFIRM NEW PASSWORD</label>
                            <input type="password" class="form-control form-control-custom" id="confirmNewPassword" name="confirmNewPassword" placeholder="Confirm new password" required autocomplete="off">
                        </div>

                        <button type="submit" class="btn btn-primary-custom w-100 py-3">
                            Update Secure Password <i class="bi bi-shield-lock-fill"></i>
                        </button>
                    </form>
                </div>

            </div>
        </div>
    </div>
</div>

<script>
    document.addEventListener("DOMContentLoaded", () => {
        const passForm = document.getElementById("passwordForm");
        const alertBox = document.getElementById("profile-js-alert");
        const alertContent = document.getElementById("profile-js-alert-content");
        const newPassInput = document.getElementById("newPassword");
        const strengthBar = document.getElementById("profile-strength-bar");
        const strengthLabel = document.getElementById("profile-strength-label");

        // Dynamic Strength check for profile password updating
        newPassInput.addEventListener("input", () => {
            const val = newPassInput.value;
            strengthBar.className = "strength-bar"; // reset classes
            
            if (val.length === 0) {
                strengthBar.style.width = "0%";
                strengthLabel.textContent = "At least 6 characters (both letters and numbers).";
                strengthLabel.className = "form-text small text-muted mt-1";
                return;
            }

            const hasLetter = /[a-zA-Z]/.test(val);
            const hasDigit = /[0-9]/.test(val);
            
            if (val.length < 6) {
                strengthBar.classList.add("strength-weak");
                strengthLabel.textContent = "Too weak (requires min 6 characters)";
                strengthLabel.className = "form-text small text-danger mt-1 fw-medium";
            } else if (!hasLetter || !hasDigit) {
                strengthBar.classList.add("strength-medium");
                strengthLabel.textContent = "Medium (must contain both letters and digits)";
                strengthLabel.className = "form-text small text-warning mt-1 fw-medium";
            } else {
                strengthBar.classList.add("strength-strong");
                strengthLabel.textContent = "Strong password";
                strengthLabel.className = "form-text small text-success mt-1 fw-semibold";
            }
        });

        // Form Submit Validation checks
        if (passForm) {
            passForm.addEventListener("submit", function(event) {
                const newPass = newPassInput.value;
                const confirmNewPass = document.getElementById("confirmNewPassword").value;

                const hasLetter = /[a-zA-Z]/.test(newPass);
                const hasDigit = /[0-9]/.test(newPass);

                let errors = [];

                if (newPass.length < 6) {
                    errors.push("New password must be at least 6 characters.");
                }
                if (!hasLetter || !hasDigit) {
                    errors.push("New password must contain both letters and digits.");
                }
                if (newPass !== confirmNewPass) {
                    errors.push("New passwords do not match.");
                }

                if (errors.length > 0) {
                    event.preventDefault();
                    alertContent.innerHTML = errors.join("<br>");
                    alertBox.classList.remove("d-none");
                    alertBox.scrollIntoView({ behavior: 'smooth' });
                } else {
                    alertBox.classList.add("d-none");
                }
            });
        }
    });
</script>

<jsp:include page="../common/footer.jsp" />
