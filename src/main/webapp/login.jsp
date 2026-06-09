<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en" data-theme="dark">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Log In | AuraExam</title>
    
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.0/font/bootstrap-icons.css" rel="stylesheet">
    <!-- Google Fonts Poppins/Inter -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <!-- Custom Style CSS -->
    <link href="${pageContext.request.contextPath}/assets/css/style.css" rel="stylesheet">
</head>
<body class="auth-wrapper">

    <div class="auth-card glass-panel fade-in shadow-lg" style="border-radius: var(--radius-lg); background-color: var(--bg-glass);">
        <div class="text-center mb-4">
            <a class="d-inline-flex align-items-center text-decoration-none text-reset mb-3" href="${pageContext.request.contextPath}/index.jsp">
                <i class="bi bi-rocket-takeoff-fill text-primary fs-2 me-2"></i>
                <span class="fs-3 fw-bold" style="font-family: var(--font-display);">AURA<span class="text-primary">EXAM</span></span>
            </a>
            <h3 class="fw-bold" style="font-family: var(--font-display);">Sign In</h3>
            <p class="text-secondary small">Access secure timed examination rooms & stats dashboards.</p>
        </div>

        <!-- Dynamic Success/Error Toast Banners -->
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

        <form action="${pageContext.request.contextPath}/auth/login" method="POST" autocomplete="off">
            <!-- Custom Role Selector Pills -->
            <div class="mb-4">
                <label class="form-label text-secondary small fw-semibold">SELECT YOUR ROLE</label>
                <div class="d-flex p-1 bg-primary-light rounded-md border border-color gap-1" style="border-radius: var(--radius-md);">
                    <input type="radio" name="role" id="role-user" value="user" checked class="btn-check">
                    <label for="role-user" class="btn btn-sm w-50 py-2 border-0 fw-semibold text-center select-role-label" style="border-radius: var(--radius-sm); font-size: 0.85rem;">
                        <i class="bi bi-person-workspace me-1"></i> Student
                    </label>

                    <input type="radio" name="role" id="role-admin" value="admin" class="btn-check">
                    <label for="role-admin" class="btn btn-sm w-50 py-2 border-0 fw-semibold text-center select-role-label" style="border-radius: var(--radius-sm); font-size: 0.85rem;">
                        <i class="bi bi-shield-lock-fill me-1"></i> Admin
                    </label>
                </div>
            </div>

            <!-- Email Or Username input field -->
            <div class="mb-3">
                <label for="emailOrUsername" class="form-label text-secondary small fw-semibold">EMAIL OR USERNAME</label>
                <div class="input-group">
                    <span class="input-group-text input-group-text-custom" style="border-radius: var(--radius-sm) 0 0 var(--radius-sm);"><i class="bi bi-envelope-fill"></i></span>
                    <input type="text" class="form-control form-control-custom" id="emailOrUsername" name="emailOrUsername" placeholder="Enter email or username" required autocomplete="off">
                </div>
            </div>

            <!-- Password input field -->
            <div class="mb-4">
                <label for="password" class="form-label text-secondary small fw-semibold">PASSWORD</label>
                <div class="input-group">
                    <span class="input-group-text input-group-text-custom" style="border-radius: var(--radius-sm) 0 0 var(--radius-sm);"><i class="bi bi-key-fill"></i></span>
                    <input type="password" class="form-control form-control-custom" id="password" name="password" placeholder="••••••••" required autocomplete="off" style="border-radius: 0 !important; border-right: none !important;">
                    <button class="btn btn-outline-secondary border-color bg-primary-light text-secondary" type="button" id="togglePassword" style="border-radius: 0 var(--radius-sm) var(--radius-sm) 0; border-left: none;">
                        <i class="bi bi-eye"></i>
                    </button>
                </div>
            </div>

            <button type="submit" class="btn btn-primary-custom w-100 py-3 mb-4">
                Sign In <i class="bi bi-box-arrow-in-right"></i>
            </button>

            <div class="text-center">
                <p class="text-secondary small mb-0">Don't have an account? 
                    <a href="${pageContext.request.contextPath}/register.jsp" class="text-primary fw-semibold text-decoration-none">Register Dynamically</a>
                </p>
            </div>
        </form>
    </div>

    <!-- Bootstrap 5 Bundle with Popper JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <!-- Custom Theme JS -->
    <script src="${pageContext.request.contextPath}/assets/js/theme.js"></script>
    <script>
        // Password Visibility Toggle
        const togglePassword = document.querySelector("#togglePassword");
        const passwordInput = document.querySelector("#password");

        togglePassword.addEventListener("click", function () {
            const type = passwordInput.getAttribute("type") === "password" ? "text" : "password";
            passwordInput.setAttribute("type", type);
            
            const icon = this.querySelector("i");
            icon.classList.toggle("bi-eye");
            icon.classList.toggle("bi-eye-slash");
        });

        // Add visual styling adjustments to selected role labels
        const userRadio = document.getElementById("role-user");
        const adminRadio = document.getElementById("role-admin");
        
        function updateRoleSelectionUI() {
            const userLabel = document.querySelector('label[for="role-user"]');
            const adminLabel = document.querySelector('label[for="role-admin"]');

            if (userRadio.checked) {
                userLabel.style.backgroundColor = "var(--primary)";
                userLabel.style.color = "#ffffff";
                adminLabel.style.backgroundColor = "transparent";
                adminLabel.style.color = "var(--text-secondary)";
            } else {
                adminLabel.style.backgroundColor = "var(--primary)";
                adminLabel.style.color = "#ffffff";
                userLabel.style.backgroundColor = "transparent";
                userLabel.style.color = "var(--text-secondary)";
            }
        }

        userRadio.addEventListener("change", updateRoleSelectionUI);
        adminRadio.addEventListener("change", updateRoleSelectionUI);
        updateRoleSelectionUI();
    </script>
</body>
</html>
