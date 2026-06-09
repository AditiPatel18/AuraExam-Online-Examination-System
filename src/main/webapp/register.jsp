<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en" data-theme="dark">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create Account | AuraExam</title>
    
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

    <div class="auth-card glass-panel fade-in shadow-lg" style="max-width: 540px; border-radius: var(--radius-lg); background-color: var(--bg-glass);">
        <div class="text-center mb-4">
            <a class="d-inline-flex align-items-center text-decoration-none text-reset mb-2" href="${pageContext.request.contextPath}/index.jsp">
                <i class="bi bi-rocket-takeoff-fill text-primary fs-2 me-2"></i>
                <span class="fs-3 fw-bold" style="font-family: var(--font-display);">AURA<span class="text-primary">EXAM</span></span>
            </a>
            <h3 class="fw-bold" style="font-family: var(--font-display);">Candidate Registration</h3>
            <p class="text-secondary small">Register dynamically to access secure timed examinations.</p>
        </div>

        <!-- Session-based Alert Messages -->
        <c:if test="${not empty sessionScope.errorMessage}">
            <div class="alert alert-danger d-flex align-items-center p-3 mb-4 small" role="alert" style="border-radius: var(--radius-sm);">
                <i class="bi bi-exclamation-triangle-fill me-2 fs-5"></i>
                <div>${sessionScope.errorMessage}</div>
            </div>
            <c:remove var="errorMessage" scope="session" />
        </c:if>

        <!-- Dynamic Live JS Validation Container -->
        <div id="js-alert" class="alert alert-danger d-none align-items-center p-3 mb-4 small" role="alert" style="border-radius: var(--radius-sm);">
            <i class="bi bi-exclamation-triangle-fill me-2 fs-5"></i>
            <div id="js-alert-content"></div>
        </div>

        <form action="${pageContext.request.contextPath}/auth/register" method="POST" id="registerForm" autocomplete="off">
            <!-- Full Name -->
            <div class="mb-3">
                <label for="name" class="form-label text-secondary small fw-semibold">FULL NAME</label>
                <div class="input-group">
                    <span class="input-group-text input-group-text-custom" style="border-radius: var(--radius-sm) 0 0 var(--radius-sm);"><i class="bi bi-person-fill"></i></span>
                    <input type="text" class="form-control form-control-custom" id="name" name="name" placeholder="e.g. John Doe" required autocomplete="off">
                </div>
            </div>

            <!-- Email Address -->
            <div class="mb-3">
                <label for="email" class="form-label text-secondary small fw-semibold">EMAIL ADDRESS</label>
                <div class="input-group">
                    <span class="input-group-text input-group-text-custom" style="border-radius: var(--radius-sm) 0 0 var(--radius-sm);"><i class="bi bi-envelope-fill"></i></span>
                    <input type="email" class="form-control form-control-custom" id="email" name="email" placeholder="e.g. john@example.com" required autocomplete="off">
                </div>
            </div>

            <!-- Phone Number -->
            <div class="mb-3">
                <label for="phone" class="form-label text-secondary small fw-semibold">PHONE NUMBER</label>
                <div class="input-group">
                    <span class="input-group-text input-group-text-custom" style="border-radius: var(--radius-sm) 0 0 var(--radius-sm);"><i class="bi bi-telephone-fill"></i></span>
                    <input type="tel" class="form-control form-control-custom" id="phone" name="phone" placeholder="e.g. 1234567890" required autocomplete="off">
                </div>
            </div>

            <!-- Password Fields -->
            <div class="row">
                <div class="col-md-6 mb-3">
                    <label for="password" class="form-label text-secondary small fw-semibold">PASSWORD</label>
                    <div class="input-group">
                        <input type="password" class="form-control form-control-custom" id="password" name="password" placeholder="••••••••" required autocomplete="off" style="border-radius: var(--radius-sm) 0 0 var(--radius-sm) !important; border-right: none !important;">
                        <button class="btn btn-outline-secondary border-color bg-primary-light text-secondary px-2" type="button" id="togglePassword" style="border-radius: 0 var(--radius-sm) var(--radius-sm) 0; border-left: none;">
                            <i class="bi bi-eye"></i>
                        </button>
                    </div>
                    <!-- Live interactive strength bar -->
                    <div class="strength-bar-container">
                        <div id="strength-bar" class="strength-bar"></div>
                    </div>
                    <div id="strength-label" class="form-text small text-muted mt-1">At least 6 chars (letters + numbers)</div>
                </div>

                <div class="col-md-6 mb-4">
                    <label for="confirmPassword" class="form-label text-secondary small fw-semibold">CONFIRM PASSWORD</label>
                    <div class="input-group">
                        <input type="password" class="form-control form-control-custom" id="confirmPassword" name="confirmPassword" placeholder="••••••••" required autocomplete="off" style="border-radius: var(--radius-sm) 0 0 var(--radius-sm) !important; border-right: none !important;">
                        <button class="btn btn-outline-secondary border-color bg-primary-light text-secondary px-2" type="button" id="toggleConfirmPassword" style="border-radius: 0 var(--radius-sm) var(--radius-sm) 0; border-left: none;">
                            <i class="bi bi-eye"></i>
                        </button>
                    </div>
                </div>
            </div>

            <button type="submit" class="btn btn-primary-custom w-100 py-3 mb-4">
                Register New Candidate <i class="bi bi-person-plus-fill"></i>
            </button>

            <div class="text-center">
                <p class="text-secondary small mb-0">Already have an account? 
                    <a href="${pageContext.request.contextPath}/login.jsp" class="text-primary fw-semibold text-decoration-none">Sign In instead</a>
                </p>
            </div>
        </form>
    </div>

    <!-- Bootstrap 5 Bundle with Popper JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <!-- Custom Theme JS -->
    <script src="${pageContext.request.contextPath}/assets/js/theme.js"></script>
    <script>
        // Password Show/Hide controls
        const togglePassword = document.querySelector("#togglePassword");
        const passwordInput = document.querySelector("#password");
        togglePassword.addEventListener("click", () => {
            const type = passwordInput.getAttribute("type") === "password" ? "text" : "password";
            passwordInput.setAttribute("type", type);
            togglePassword.querySelector("i").classList.toggle("bi-eye");
            togglePassword.querySelector("i").classList.toggle("bi-eye-slash");
        });

        const toggleConfirmPassword = document.querySelector("#toggleConfirmPassword");
        const confirmPasswordInput = document.querySelector("#confirmPassword");
        toggleConfirmPassword.addEventListener("click", () => {
            const type = confirmPasswordInput.getAttribute("type") === "password" ? "text" : "password";
            confirmPasswordInput.setAttribute("type", type);
            toggleConfirmPassword.querySelector("i").classList.toggle("bi-eye");
            toggleConfirmPassword.querySelector("i").classList.toggle("bi-eye-slash");
        });

        // Interactive Live Password Strength Checker
        const bar = document.getElementById("strength-bar");
        const label = document.getElementById("strength-label");
        
        passwordInput.addEventListener("input", () => {
            const val = passwordInput.value;
            bar.className = "strength-bar"; // reset classes
            
            if (val.length === 0) {
                bar.style.width = "0%";
                label.textContent = "At least 6 chars (letters + numbers)";
                label.className = "form-text small text-muted mt-1";
                return;
            }

            const hasLetter = /[a-zA-Z]/.test(val);
            const hasDigit = /[0-9]/.test(val);
            
            if (val.length < 6) {
                bar.classList.add("strength-weak");
                label.textContent = "Too weak (requires min 6 characters)";
                label.className = "form-text small text-danger mt-1 fw-medium";
            } else if (!hasLetter || !hasDigit) {
                bar.classList.add("strength-medium");
                label.textContent = "Medium (must contain both letters and digits)";
                label.className = "form-text small text-warning mt-1 fw-medium";
            } else {
                bar.classList.add("strength-strong");
                label.textContent = "Strong password";
                label.className = "form-text small text-success mt-1 fw-semibold";
            }
        });

        // Form Submit Validation checks
        const form = document.getElementById("registerForm");
        const jsAlert = document.getElementById("js-alert");
        const alertContent = document.getElementById("js-alert-content");

        form.addEventListener("submit", function(event) {
            const password = passwordInput.value;
            const confirmPassword = confirmPasswordInput.value;
            const phone = document.getElementById("phone").value;
            const email = document.getElementById("email").value;

            const hasLetter = /[a-zA-Z]/.test(password);
            const hasDigit = /[0-9]/.test(password);

            let errors = [];

            if (password.length < 6) {
                errors.push("Password must be at least 6 characters long.");
            }
            if (!hasLetter || !hasDigit) {
                errors.push("Password must contain both letters and numbers.");
            }
            if (password !== confirmPassword) {
                errors.push("Passwords do not match.");
            }
            if (!/^\d+$/.test(phone)) {
                errors.push("Phone number must contain digits only.");
            }

            if (errors.length > 0) {
                event.preventDefault();
                alertContent.innerHTML = errors.join("<br>");
                jsAlert.classList.remove("d-none");
                jsAlert.scrollIntoView({ behavior: 'smooth' });
            } else {
                jsAlert.classList.add("d-none");
            }
        });
    </script>
</body>
</html>
