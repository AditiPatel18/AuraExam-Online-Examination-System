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
        // Sidebar Toggle script for mobile with backdrop support
        const sidebarToggle = document.getElementById('sidebarToggle');
        const sidebar = document.getElementById('dashboardSidebar');
        
        if (sidebarToggle && sidebar) {
            sidebarToggle.addEventListener('click', function(e) {
                e.stopPropagation();
                sidebar.classList.toggle('show');
                
                let backdrop = document.getElementById('sidebar-backdrop');
                if (sidebar.classList.contains('show')) {
                    if (!backdrop) {
                        backdrop = document.createElement('div');
                        backdrop.id = 'sidebar-backdrop';
                        backdrop.style.position = 'fixed';
                        backdrop.style.top = '0';
                        backdrop.style.left = '0';
                        backdrop.style.width = '100vw';
                        backdrop.style.height = '100vh';
                        backdrop.style.backgroundColor = 'rgba(10, 15, 29, 0.6)';
                        backdrop.style.backdropFilter = 'blur(4px)';
                        backdrop.style.zIndex = '1030';
                        backdrop.style.transition = 'opacity 0.25s ease';
                        document.body.appendChild(backdrop);
                        
                        backdrop.addEventListener('click', function() {
                            sidebar.classList.remove('show');
                            backdrop.remove();
                        });
                    }
                } else if (backdrop) {
                    backdrop.remove();
                }
            });
        }
    </script>
</body>
</html>
