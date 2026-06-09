            <footer class="border-top border-color py-4 mt-5 text-center text-muted small w-100">
                <p class="mb-0">© 2026 AuraExam Platform. Designed with Bootstrap 5 and Jakarta EE 10.</p>
            </footer>
        </div> <!-- end dashboard-content-body -->
    </div> <!-- end dashboard-main-content -->
</div> <!-- end dashboard-layout -->

    <!-- Bootstrap 5 Bundle with Popper JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <!-- Custom Theme JS -->
    <script src="${pageContext.request.contextPath}/assets/js/theme.js"></script>
    <script>
        // Sidebar Toggle script for mobile
        document.getElementById('sidebarToggle')?.addEventListener('click', function() {
            document.getElementById('dashboardSidebar')?.classList.toggle('show');
        });
    </script>
</body>
</html>
