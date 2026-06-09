<jsp:include page="../common/header.jsp">
    <jsp:param name="title" value="Exam Instructions" />
    <jsp:param name="activePage" value="dashboard" />
</jsp:include>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<div class="row justify-content-center fade-in">
    <div class="col-lg-10">
        <!-- Instructions Panel Wrapper -->
        <div class="card-custom p-5" style="border-radius: var(--radius-lg); background-color: var(--bg-secondary);">
            <div class="d-flex align-items-center justify-content-between border-bottom border-color pb-4 mb-4 flex-wrap gap-3">
                <div>
                    <span class="text-primary small fw-semibold text-uppercase tracking-wider">ASSESSMENT PORTAL</span>
                    <h2 class="fw-bold mb-0 mt-1" style="font-family: var(--font-display);">${requestScope.exam.title}</h2>
                </div>
                <div class="d-flex gap-3">
                    <div class="text-center bg-primary-light border border-color rounded-md px-4 py-2" style="border-radius: var(--radius-md);">
                        <span class="d-block text-muted small" style="font-size: 0.8rem; font-weight: 500;">Duration</span>
                        <strong class="text-primary fs-5">${requestScope.exam.durationMinutes} Mins</strong>
                    </div>
                    <div class="text-center bg-primary-light border border-color rounded-md px-4 py-2" style="border-radius: var(--radius-md);">
                        <span class="d-block text-muted small" style="font-size: 0.8rem; font-weight: 500;">Passing Threshold</span>
                        <strong class="text-primary fs-5">${requestScope.exam.passPercentage}%</strong>
                    </div>
                </div>
            </div>

            <!-- Guidelines -->
            <h4 class="fw-bold mb-3" style="font-family: var(--font-display);">Please Read the Instructions Carefully</h4>
            <p class="text-secondary small mb-4" style="line-height: 1.7;">
                Before commencing the examination, review the proctored testing configuration parameters and environmental security rules outlined below:
            </p>

            <div class="glass-panel p-4 mb-4" style="background-color: rgba(10, 15, 29, 0.4); border-radius: var(--radius-md); border-color: var(--border-color);">
                <ul class="d-flex flex-column gap-3 mb-0 text-secondary small" style="list-style-type: square; padding-left: 20px; line-height: 1.8;">
                    <li><strong>Continuous Timer Sync</strong>: The official countdown timer begins the instant you click the 'Start Assessment' button. The timer runs continuously and will persist through reloads or browser restarts.</li>
                    <li><strong>AJAX Autosave Sync</strong>: Choosing an MCQ option dispatches a silent dynamic save payload instantly to the database. You can close or refresh without losing any progress.</li>
                    <li><strong>Navigation Palette Map</strong>: Use the right-hand palette buttons to jump between questions. Palette cells show color codes based on active response status (Green: Answered, Purple: Review, Orange: Visited, Gray: Unvisited).</li>
                    <li><strong>Visibility Proctoring</strong>: AuraExam proctored exams strictly check visibility. **Tab switching, window resizing, or leaving fullscreen mode** triggers warning counts. Reaching 3 violations automatically submits the exam paper immediately.</li>
                    <li><strong>Single Manual Finalization</strong>: You can manually submit the test at any point using the sidebar check button. Once submitted, you cannot re-enter this assessment room.</li>
                </ul>
            </div>

            <div class="d-flex gap-3 justify-content-end mt-4 flex-wrap">
                <a href="${pageContext.request.contextPath}/user/dashboard" class="btn btn-outline-secondary px-4 border-color text-primary fw-semibold" style="border-radius: var(--radius-sm); border: 1px solid var(--border-color); padding: 12px 24px;">
                    Cancel & Back
                </a>
                
                <c:choose>
                    <c:when test="${not empty requestScope.activeAttempt}">
                        <a href="${pageContext.request.contextPath}/user/exam/start?examId=${requestScope.exam.id}" class="btn btn-warning px-4 fw-semibold text-white d-inline-flex align-items-center gap-2" style="border-radius: var(--radius-sm); box-shadow: 0 4px 12px rgba(245, 158, 11, 0.2); padding: 12px 24px;">
                            Resume Active Attempt <i class="bi bi-play-circle-fill fs-5"></i>
                        </a>
                    </c:when>
                    <c:otherwise>
                        <button type="button" class="btn btn-primary-custom px-5 py-2.5" data-bs-toggle="modal" data-bs-target="#confirmStartModal" style="padding: 12px 28px;">
                            Start Assessment <i class="bi bi-play-fill"></i>
                        </button>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</div>

<!-- Start Confirmation Modal -->
<div class="modal fade" id="confirmStartModal" tabindex="-1" aria-labelledby="confirmStartModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content glass-panel" style="background-color: var(--bg-secondary); border-color: var(--border-color); overflow: hidden;">
            <div class="modal-header border-bottom border-color p-4">
                <h5 class="modal-title fw-bold" id="confirmStartModalLabel">Confirm Exam Activation</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close" style="filter: invert(var(--theme-invert, 0));"></button>
            </div>
            <div class="modal-body p-4 text-secondary small" style="line-height: 1.7;">
                Are you fully prepared to start the **${requestScope.exam.title}**? <br><br>
                Once clicked, your official countdown timer of **${requestScope.exam.durationMinutes} minutes** will start immediately and visibility checks will become active.
            </div>
            <div class="modal-footer border-top border-color p-3 bg-primary-light">
                <button type="button" class="btn btn-outline-secondary border-color text-primary px-3 rounded-pill" data-bs-dismiss="modal" style="border: 1px solid var(--border-color); padding: 8px 16px;">Close</button>
                <a href="${pageContext.request.contextPath}/user/exam/start?examId=${requestScope.exam.id}" id="btn-confirm-start" class="btn btn-primary-custom px-4 rounded-pill">
                    Confirm & Start <i class="bi bi-rocket-takeoff-fill"></i>
                </a>
            </div>
        </div>
    </div>
</div>

<script>
document.addEventListener("DOMContentLoaded", () => {
    console.log("[AuraExam Log] Instructions page loaded.");

    // Fix: Move modal to body to avoid z-index stacking context issues caused by .fade-in transform
    const confirmModalEl = document.getElementById("confirmStartModal");
    if (confirmModalEl) {
        document.body.appendChild(confirmModalEl);
        // Explicitly force z-index to be above everything else just in case
        confirmModalEl.style.zIndex = "9999";
        
        confirmModalEl.addEventListener("shown.bs.modal", () => {
            console.log("[AuraExam Log] Confirm Exam Activation modal opened.");
        });
    }

    // Add temporary diagnostics requested
    document.addEventListener("mousedown", function(e) {
        const topmostElement = document.elementFromPoint(e.clientX, e.clientY);
        if (topmostElement) {
            console.log("[Diagnostics] Topmost element under mouse:", topmostElement.tagName, topmostElement.id, topmostElement.className);
        }
    });

    // Handle and log when Confirm & Start is clicked
    const confirmStartBtn = document.getElementById("btn-confirm-start");
    if (confirmStartBtn) {
        confirmStartBtn.addEventListener("click", function(e) {
            console.log("[Diagnostics] Confirm & Start button clicked naturally. Disabled state:", this.disabled);
            console.log("[AuraExam Log] Confirm & Start button clicked. Target URL: " + this.href);
            // We NO LONGER preventDefault() here. 
            // Letting the native <a> tag perform the GET request guarantees navigation bypasses any JS quirk!
        });
    }
});
</script>

<jsp:include page="../common/footer.jsp" />
